package com.mindskip.xzs.service.ai;

import com.mindskip.xzs.domain.AiGradingRecord;
import com.mindskip.xzs.domain.ExamPaperQuestionCustomerAnswer;
import com.mindskip.xzs.domain.Question;
import com.mindskip.xzs.domain.TextContent;
import com.mindskip.xzs.domain.question.QuestionObject;
import com.mindskip.xzs.repository.AiGradingRecordMapper;
import com.mindskip.xzs.service.ExamPaperQuestionCustomerAnswerService;
import com.mindskip.xzs.service.QuestionService;
import com.mindskip.xzs.service.TextContentService;
import com.mindskip.xzs.utility.ExamUtil;
import com.mindskip.xzs.utility.JsonUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.mindskip.xzs.domain.ExamPaperAnswer;
import com.mindskip.xzs.service.ExamPaperAnswerService;

import java.util.*;

@Service
public class AiGradingService {

    /** 学之思题型编码：5 代表简答题（主观题） */
    private static final int SHORT_ANSWER_TYPE = 5;

    @Autowired
    private ExamPaperQuestionCustomerAnswerService customerAnswerService;

    @Autowired
    private QuestionService questionService;

    @Autowired
    private TextContentService textContentService;

    @Autowired
    private AiGradingRecordMapper aiGradingRecordMapper;

    @Autowired
    private AiGradingAsyncTask aiGradingAsyncTask;
    @Autowired
    private ExamPaperAnswerService examPaperAnswerService;
    /**
     * 1. 触发答卷内所有主观题的 AI 预批改
     */
    public Map<String, Object> triggerGrading(Integer examPaperAnswerId, boolean forceRetry) {
        List<ExamPaperQuestionCustomerAnswer> answers = customerAnswerService.selectListByPaperAnswerId(examPaperAnswerId);
        int submittedCount = 0;
        int skippedCount = 0;

        if (answers != null) {
            for (ExamPaperQuestionCustomerAnswer ca : answers) {
                // 处理填空题(4)和简答题(5)
                if (ca.getQuestionType() == null || (ca.getQuestionType() != 4 && ca.getQuestionType() != 5)) {
                    continue;
                }

                AiGradingRecord existing = aiGradingRecordMapper.selectByCustomerAnswerId(ca.getId());
                AiGradingRecord recordToRun;

                if (existing != null) {
                    // 正在批改中 -> 幂等跳过，防止重复提交扣费
                    if (Integer.valueOf(1).equals(existing.getStatus())) {
                        skippedCount++;
                        continue;
                    }
                    // 已完成且非强制重试 -> 跳过
                    if (Integer.valueOf(2).equals(existing.getStatus()) && !forceRetry) {
                        skippedCount++;
                        continue;
                    }
                    // 失败重试或强制重试 -> 重置状态为 1-批改中
                    existing.setStatus(1);
                    existing.setErrorMsg("");
                    aiGradingRecordMapper.updateByPrimaryKeySelective(existing);
                    recordToRun = existing;
                } else {
                    // 首次批改 -> 插入初始记录
                    AiGradingRecord newRecord = new AiGradingRecord();
                    newRecord.setExamPaperAnswerId(examPaperAnswerId);
                    newRecord.setCustomerAnswerId(ca.getId());
                    newRecord.setQuestionId(ca.getQuestionId());
                    newRecord.setStatus(1);
                    newRecord.setIsAdopted(0);
                    aiGradingRecordMapper.insert(newRecord);
                    recordToRun = newRecord;
                }

                // 读取题干、标准答案与学生作答
                String questionTitle = "";
                String referenceAnswer = "";
                Question question = questionService.selectById(ca.getQuestionId());
                if (question != null) {
                    referenceAnswer = question.getCorrect() != null ? question.getCorrect() : "";
                    if (question.getInfoTextContentId() != null) {
                        TextContent qText = textContentService.selectById(question.getInfoTextContentId());
                        if (qText != null && qText.getContent() != null) {
                            QuestionObject qObj = JsonUtil.toJsonObject(qText.getContent(), QuestionObject.class);
                            if (qObj != null) {
                                questionTitle = qObj.getTitleContent() != null ? qObj.getTitleContent() : "";
                                if (referenceAnswer.isEmpty() && qObj.getCorrect() != null) {
                                    referenceAnswer = qObj.getCorrect();
                                }
                            }
                        }
                    }
                }

                String studentAnswer = ca.getAnswer() != null ? ca.getAnswer() : "";
                if (ca.getTextContentId() != null) {
                    TextContent ansText = textContentService.selectById(ca.getTextContentId());
                    if (ansText != null && ansText.getContent() != null) {
                        studentAnswer = ansText.getContent();
                    }
                }

                // 派发给后台异步线程池执行
                aiGradingAsyncTask.executeGrading(
                        recordToRun,
                        stripHtml(questionTitle),
                        stripHtml(referenceAnswer),
                        stripHtml(studentAnswer),
                        ca.getQuestionScore()
                );
                submittedCount++;
            }
        }

        Map<String, Object> result = new HashMap<>();
        result.put("examPaperAnswerId", examPaperAnswerId);
        result.put("submittedCount", submittedCount);
        result.put("skippedCount", skippedCount);
        return result;
    }

    /**
     * 2. 查询答卷的 AI 批改状态与结果
     */
    public Map<String, Object> getGradingResult(Integer examPaperAnswerId) {
        List<AiGradingRecord> list = aiGradingRecordMapper.selectByExamPaperAnswerId(examPaperAnswerId);
        boolean allFinished = true;
        List<Object> records = new ArrayList<>();

        if (list != null) {
            for (AiGradingRecord r : list) {
                if (Integer.valueOf(1).equals(r.getStatus())) {
                    allFinished = false;
                }
                Map<String, Object> item = new HashMap<>();
                item.put("customerAnswerId", r.getCustomerAnswerId());
                item.put("questionId", r.getQuestionId());
                item.put("status", r.getStatus());
                item.put("aiScore", r.getAiScore() != null ? ExamUtil.scoreToVM(r.getAiScore()) : null);
                item.put("aiComment", r.getAiComment());
                item.put("modelName", r.getModelName());
                item.put("isAdopted", r.getIsAdopted());
                item.put("errorMsg", r.getErrorMsg());
                item.put("costTimeMs", r.getCostTimeMs());
                records.add(item);
            }
        }

        Map<String, Object> result = new HashMap<>();
        result.put("examPaperAnswerId", examPaperAnswerId);
        result.put("allFinished", allFinished);
        result.put("records", records);
        return result;
    }

    /**
     * 3. 更新教师采纳或人工打分状态，并将最终得分同步回写至原答卷表
     */
    public void updateAdoptStatus(Integer customerAnswerId, Integer isAdopted, Double customScore) {
        aiGradingRecordMapper.updateAdoptStatus(customerAnswerId, isAdopted);

        AiGradingRecord record = aiGradingRecordMapper.selectByCustomerAnswerId(customerAnswerId);
        if (record == null) {
            return;
        }

        // 确定最终写入的分数（10倍整数制）
        Integer finalScoreInt = null;
        if (Integer.valueOf(1).equals(isAdopted)) {
            finalScoreInt = record.getAiScore();
        } else if (Integer.valueOf(2).equals(isAdopted) && customScore != null) {
            finalScoreInt = (int) Math.round(customScore * 10);
            // 同步更新 AI 记录表里的得分，方便后续展示
            AiGradingRecord updateScore = new AiGradingRecord();
            updateScore.setId(record.getId());
            updateScore.setAiScore(finalScoreInt);
            aiGradingRecordMapper.updateByPrimaryKeySelective(updateScore);
        }

        if (finalScoreInt == null) {
            return;
        }

        // (1) 更新单题得分
        ExamPaperQuestionCustomerAnswer ca = customerAnswerService.selectById(customerAnswerId);
        if (ca != null) {
            ca.setCustomerScore(finalScoreInt);
            boolean isPass = ca.getQuestionScore() != null && ca.getQuestionScore() > 0
                    ? (finalScoreInt * 10 >= ca.getQuestionScore() * 6)
                    : (finalScoreInt > 0);
            ca.setDoRight(isPass);
            customerAnswerService.updateByIdFilter(ca);
        }

        // (2) 重新汇总整张试卷总分与答对题数
        List<ExamPaperQuestionCustomerAnswer> allAnswers = customerAnswerService.selectListByPaperAnswerId(record.getExamPaperAnswerId());
        int totalScore = 0;
        int correctCount = 0;
        boolean allGraded = true;

        if (allAnswers != null) {
            for (ExamPaperQuestionCustomerAnswer item : allAnswers) {
                if (item.getCustomerScore() != null) {
                    totalScore += item.getCustomerScore();
                } else {
                    allGraded = false;
                }
                if (Boolean.TRUE.equals(item.getDoRight())) {
                    correctCount++;
                }
            }
        }

        // (3) 更新答卷总表
        ExamPaperAnswer paperAnswer = examPaperAnswerService.selectById(record.getExamPaperAnswerId());
        if (paperAnswer != null) {
            paperAnswer.setUserScore(totalScore);
            paperAnswer.setQuestionCorrect(correctCount);
            if (allGraded) {
                paperAnswer.setStatus(2);
            }
            examPaperAnswerService.updateByIdFilter(paperAnswer);
        }
    }
    /**
     * 简单清理富文本中的 HTML 标签，减少多余 Token 消耗
     */
    private String stripHtml(String html) {
        if (html == null) {
            return "";
        }
        return html.replaceAll("<[^>]+>", " ").replaceAll("\\s+", " ").trim();
    }
}