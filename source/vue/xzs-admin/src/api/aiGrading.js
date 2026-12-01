import { post, get } from '@/utils/request'

export default {
  // 1. 触发答卷 AI 预批改
  triggerGrading: (examPaperAnswerId, forceRetry = false) =>
    post(`/api/admin/exam/paper/answer/ai/grade/${examPaperAnswerId}?forceRetry=${forceRetry}`),

  // 2. 查询答卷 AI 批改状态与结果
  getGradingResult: (examPaperAnswerId) =>
    get(`/api/admin/exam/paper/answer/ai/result/${examPaperAnswerId}`),

  // 3. 标记教师采纳或修改 AI 评分
  adopt: (data) =>
    post('/api/admin/exam/paper/answer/ai/adopt', data)
}
