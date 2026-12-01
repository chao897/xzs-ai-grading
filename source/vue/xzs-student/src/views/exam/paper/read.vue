<template>
  <div>
    <el-row class="do-exam-title" style="background-color: #F5F5DC">
      <el-col :span="24">
      <span :key="item.itemOrder" v-for="item in answer.answerItems">
        <el-tag :type="questionDoRightTag(item.doRight)" class="do-exam-title-tag" @click="goAnchor('#question-'+item.itemOrder)">{{ item.itemOrder }}</el-tag>
      </span>
      </el-col>
    </el-row>
    <el-row class="do-exam-title-hidden">
      <el-col :span="24">
      <span :key="item.itemOrder" v-for="item in answer.answerItems">
        <el-tag class="do-exam-title-tag">{{ item.itemOrder }}</el-tag>
      </span>
      </el-col>
    </el-row>
    <el-container class="app-item-contain">
      <el-header class="align-center">
        <h1>{{ form.name }}</h1>
        <div>
          <span class="question-title-padding">试卷得分：{{ answer.score }}</span>
          <span class="question-title-padding">试卷耗时：{{ formatSeconds(answer.doTime) }}</span>
        </div>
      </el-header>
      <el-main>
        <el-form :model="form" ref="form" v-loading="formLoading" label-width="100px">
          <el-row :key="index" v-for="(titleItem,index) in form.titleItems">
            <h3>{{ titleItem.name }}</h3>
            <el-card class="exampaper-item-box" v-if="titleItem.questionItems.length!==0">
              <el-form-item
                :key="questionItem.itemOrder"
                :label="questionItem.itemOrder+'.'"
                v-for="questionItem in titleItem.questionItems"
                class="exam-question-item"
                label-width="50px"
                :id="'question-'+ questionItem.itemOrder"
              >
                <QuestionAnswerShow
                  :qType="questionItem.questionType"
                  :question="questionItem"
                  :answer="answer.answerItems[questionItem.itemOrder-1]"
                />
                <!-- AI 批改实得分与批注评语展示区 -->
                <div
                  v-if="aiResultMap[questionItem.id] && aiResultMap[questionItem.id].status === 2"
                  class="ai-comment-box"
                >
                  <div class="ai-comment-header">
                  <span class="ai-score-text">
                    本题实得分：{{ aiResultMap[questionItem.id].aiScore }} 分
                  </span>
                    <el-tag v-if="aiResultMap[questionItem.id].isAdopted === 2" type="info" size="mini">
                      教师已人工核定
                    </el-tag>
                    <el-tag v-else type="success" size="mini">
                      AI 智能辅助批改
                    </el-tag>
                  </div>
                  <div class="ai-comment-content">
                    <strong>批注评语：</strong>{{ aiResultMap[questionItem.id].aiComment || '暂无评语' }}
                  </div>
                </div>
              </el-form-item>
            </el-card>
          </el-row>
        </el-form>
      </el-main>
    </el-container>
  </div>
</template>

<script>
import { mapState, mapGetters } from 'vuex'
import { formatSeconds } from '@/utils'
import { get } from '@/utils/request'
import QuestionAnswerShow from '../components/QuestionAnswerShow'
import examPaperAnswerApi from '@/api/examPaperAnswer'

export default {
  components: { QuestionAnswerShow },
  data () {
    return {
      form: {},
      formLoading: false,
      answer: {
        id: null,
        score: 0,
        doTime: 0,
        answerItems: [],
        doRight: false
      },
      aiResultMap: {}
    }
  },
  created () {
    let id = this.$route.query.id
    let _this = this
    if (id && parseInt(id) !== 0) {
      _this.formLoading = true
      examPaperAnswerApi.read(id).then(re => {
        _this.form = re.response.paper
        _this.answer = re.response.answer
        _this.formLoading = false
      })
      // 同步拉取该答卷的 AI 批改实得分与评语
      get(`/api/student/exam/paper/answer/ai/result/${id}`).then(res => {
        if (res && res.code === 1 && res.response && res.response.records) {
          const map = {}
          res.response.records.forEach(r => {
            map[r.questionId] = r
          })
          _this.aiResultMap = map
        }
      }).catch(() => {
      })
    }
  },
  methods: {
    formatSeconds (theTime) {
      return formatSeconds(theTime)
    },
    questionDoRightTag (status) {
      return this.enumFormat(this.doRightTag, status)
    },
    goAnchor (selector) {
      this.$el.querySelector(selector).scrollIntoView({ behavior: 'instant', block: 'center', inline: 'nearest' })
    }
  },
  computed: {
    ...mapGetters('enumItem', ['enumFormat']),
    ...mapState('enumItem', {
      doRightTag: state => state.exam.question.answer.doRightTag
    })
  }
}
</script>

<style lang="scss" scoped>
.align-center {
  text-align: center
}

.exam-question-item {
  padding: 10px;

  .el-form-item__label {
    font-size: 15px !important;
  }
}

.question-title-padding {
  padding-left: 25px;
  padding-right: 25px;
}

.ai-comment-box {
  margin-top: 12px;
  padding: 10px 14px;
  background-color: #f0f9eb;
  border-left: 4px solid #67c23a;
  border-radius: 4px;
  line-height: 1.6;
}

.ai-comment-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 6px;
}

.ai-score-text {
  font-weight: bold;
  color: #409eff;
  font-size: 14px;
}

.ai-comment-content {
  color: #303133;
  font-size: 13px;
}
</style>
