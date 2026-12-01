<template>
  <div class="app-container">
    <el-form :model="queryParam" ref="queryForm" :inline="true">
      <el-form-item label="学科：">
        <el-select v-model="queryParam.subjectId" clearable>
          <el-option v-for="item in subjects" :key="item.id" :value="item.id" :label="item.name"></el-option>
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="submitForm">查询</el-button>
      </el-form-item>
    </el-form>

    <el-table v-loading="listLoading" :data="tableData" border fit highlight-current-row style="width: 100%">
      <el-table-column prop="id" label="Id" width="100" />
      <el-table-column prop="paperName" label="试卷名称" />
      <el-table-column prop="userName" label="用户名称" />
      <el-table-column label="得分" width="100px">
        <template slot-scope="{row}">
          {{ row.userScore }} / {{ row.paperScore }}
        </template>
      </el-table-column>
      <el-table-column label="题目对错" width="80px">
        <template slot-scope="{row}">
          {{ row.questionCorrect }} / {{ row.questionCount }}
        </template>
      </el-table-column>
      <el-table-column prop="doTime" label="耗时" width="100px" />
      <el-table-column prop="createTime" label="提交时间" width="160px" />
      <el-table-column label="操作" width="140px" align="center">
        <template slot-scope="{row}">
          <el-button type="primary" size="mini" @click="openAiDialog(row)">AI 智能批改</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination
      v-show="total > 0"
      :total="total"
      :page.sync="queryParam.pageIndex"
      :limit.sync="queryParam.pageSize"
      @pagination="search"
    />

    <!-- 主观题 AI 智能辅助批改弹窗 -->
    <el-dialog
      :title="`主观题 AI 智能辅助批改（答卷 ID: ${currentAnswerId || ''}）`"
      :visible.sync="aiDialogVisible"
      width="920px"
      @close="stopPolling"
    >
      <div style="margin-bottom: 15px;">
        <el-button type="primary" size="small" :loading="aiTriggerLoading" @click="handleTriggerAi(false)">
          发起 AI 预批改
        </el-button>
        <el-button type="warning" size="small" :loading="aiTriggerLoading" @click="handleTriggerAi(true)">
          强制重新批改
        </el-button>
        <el-button size="small" @click="loadAiResult">刷新结果</el-button>
        <span v-if="aiPollingTimer" style="margin-left: 12px; color: #E6A23C; font-size: 13px;">
          <i class="el-icon-loading"></i> 后台异步批改中，正在自动刷新...
        </span>
      </div>

      <el-table v-loading="aiLoading" :data="aiRecords" border style="width: 100%" empty-text="暂无 AI 批改记录，请点击上方【发起 AI 预批改】">
        <el-table-column prop="questionId" label="题目 ID" width="85" align="center" />
        <el-table-column label="状态" width="95" align="center">
          <template slot-scope="{row}">
            <el-tag v-if="row.status === 1" type="warning" size="small">批改中</el-tag>
            <el-tag v-else-if="row.status === 2" type="success" size="small">已完成</el-tag>
            <el-tag v-else type="danger" size="small">失败</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="AI 建议分" width="95" align="center">
          <template slot-scope="{row}">
            <span style="font-weight: bold; color: #409EFF;">{{ row.aiScore !== null ? row.aiScore : '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="AI 批改评语 / 异常信息" min-width="240">
          <template slot-scope="{row}">
            <span v-if="row.status === 3" style="color: #F56C6C;">{{ row.errorMsg || '调用失败' }}</span>
            <span v-else>{{ row.aiComment || '-' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="耗时(ms)" width="85" align="center">
          <template slot-scope="{row}">
            {{ row.costTimeMs !== null ? row.costTimeMs : '-' }}
          </template>
        </el-table-column>
        <el-table-column label="教师打分 / 处理" width="240" align="center">
          <template slot-scope="{row}">
            <template v-if="row.status === 2">
              <div style="display: flex; align-items: center; justify-content: center; gap: 6px;">
                <el-input-number
                  v-model="row.teacherScore"
                  :precision="1"
                  :step="0.5"
                  :min="0"
                  size="mini"
                  controls-position="right"
                  style="width: 85px;"
                />
                <el-button type="success" size="mini" @click="handleAdopt(row, 1)">采纳</el-button>
                <el-button type="primary" size="mini" @click="handleAdopt(row, 2)">打分</el-button>
              </div>
              <div v-if="row.isAdopted === 1" style="margin-top: 4px;">
                <el-tag type="success" size="mini">已采纳 AI 评分</el-tag>
              </div>
              <div v-else-if="row.isAdopted === 2" style="margin-top: 4px;">
                <el-tag type="info" size="mini">已人工打分</el-tag>
              </div>
            </template>
            <span v-else>-</span>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>
  </div>
</template>

<script>
import { mapGetters, mapState, mapActions } from 'vuex'
import Pagination from '@/components/Pagination'
import examPaperAnswerApi from '@/api/examPaperAnwser'
import aiGradingApi from '@/api/aiGrading'

export default {
  components: { Pagination },
  data () {
    return {
      queryParam: {
        subjectId: null,
        pageIndex: 1,
        pageSize: 10
      },
      listLoading: false,
      tableData: [],
      total: 0,
      aiDialogVisible: false,
      currentAnswerId: null,
      aiLoading: false,
      aiTriggerLoading: false,
      aiRecords: [],
      aiPollingTimer: null
    }
  },
  created () {
    this.initSubject()
    this.search()
  },
  beforeDestroy () {
    this.stopPolling()
  },
  methods: {
    search () {
      this.listLoading = true
      examPaperAnswerApi.page(this.queryParam).then(data => {
        const re = data.response
        this.tableData = re.list
        this.total = re.total
        this.queryParam.pageIndex = re.pageNum
        this.listLoading = false
      })
    },
    submitForm () {
      this.queryParam.pageIndex = 1
      this.search()
    },
    openAiDialog (row) {
      this.currentAnswerId = row.id
      this.aiDialogVisible = true
      this.aiRecords = []
      this.loadAiResult()
    },
    handleTriggerAi (forceRetry) {
      this.aiTriggerLoading = true
      aiGradingApi.triggerGrading(this.currentAnswerId, forceRetry).then(res => {
        this.aiTriggerLoading = false
        if (res.code === 1) {
          const data = res.response
          if (data.submittedCount > 0) {
            this.$message.success(`已提交 ${data.submittedCount} 道主观题至 AI 后台批改`)
            this.loadAiResult()
            this.startPolling()
          } else {
            this.$message.info('当前答卷没有需要新批改的主观题（或已全部完成）')
            this.loadAiResult()
          }
        } else {
          this.$message.error(res.message || '触发失败')
        }
      }).catch(() => {
        this.aiTriggerLoading = false
      })
    },
    loadAiResult () {
      this.aiLoading = true
      aiGradingApi.getGradingResult(this.currentAnswerId).then(res => {
        this.aiLoading = false
        if (res.code === 1 && res.response) {
          const list = res.response.records || []
          this.aiRecords = list.map(item => ({
            ...item,
            teacherScore: item.aiScore !== null ? Number(item.aiScore) : 0
          }))
          if (res.response.allFinished) {
            this.stopPolling()
          }
        }
      }).catch(() => {
        this.aiLoading = false
      })
    },
    startPolling () {
      this.stopPolling()
      this.aiPollingTimer = setInterval(() => {
        this.loadAiResult()
      }, 2000)
    },
    stopPolling () {
      if (this.aiPollingTimer) {
        clearInterval(this.aiPollingTimer)
        this.aiPollingTimer = null
      }
    },
    handleAdopt (row, isAdopted) {
      aiGradingApi.adopt({
        customerAnswerId: row.customerAnswerId,
        isAdopted: isAdopted,
        customScore: isAdopted === 2 ? row.teacherScore : null
      }).then(res => {
        if (res.code === 1) {
          this.$message.success(isAdopted === 1 ? '已采纳 AI 评分并同步总分' : `已保存教师打分（${row.teacherScore} 分）`)
          this.loadAiResult()
          this.search()
        } else {
          this.$message.error(res.message || '操作失败')
        }
      })
    },
    ...mapActions('exam', { initSubject: 'initSubject' })
  },
  computed: {
    ...mapGetters('enumItem', ['enumFormat']),
    ...mapGetters('exam', ['subjectEnumFormat']),
    ...mapState('exam', { subjects: state => state.subjects })
  }
}
</script>
