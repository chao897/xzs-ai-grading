package com.mindskip.xzs.service.ai;

import com.mindskip.xzs.domain.AiGradingRecord;
import com.mindskip.xzs.repository.AiGradingRecordMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

@Component
public class AiGradingAsyncTask {

    private static final Logger logger = LoggerFactory.getLogger(AiGradingAsyncTask.class);

    @Autowired
    private LlmClient llmClient;

    @Autowired
    private AiGradingRecordMapper aiGradingRecordMapper;

    /**
     * 后台异步执行单道主观题的 AI 批改
     *
     * @param record          已初始化的批改记录
     * @param questionTitle   题目题干
     * @param referenceAnswer 标准参考答案
     * @param studentAnswer   学生作答内容
     * @param questionScore   题目满分（原系统10倍整数，如10分传100）
     */
    @Async("aiGradingExecutor")
    public void executeGrading(AiGradingRecord record,
                               String questionTitle,
                               String referenceAnswer,
                               String studentAnswer,
                               Integer questionScore) {
        AiGradingRecord updateRecord = new AiGradingRecord();
        updateRecord.setId(record.getId());

        try {
            double maxScore = (questionScore == null || questionScore <= 0) ? 10.0 : questionScore / 10.0;
            LlmClient.LlmGradingResult result = llmClient.grade(questionTitle, referenceAnswer, studentAnswer, maxScore);

            // 将建议得分转回学之思原有的 10 倍整数分制（如 8.5 -> 85）
            int scoreInt = (int) Math.round(result.getSuggestedScore() * 10);

            updateRecord.setStatus(2); // 2-已完成
            updateRecord.setAiScore(scoreInt);
            updateRecord.setAiComment(result.getComment());
            updateRecord.setModelName(result.getModelName());
            updateRecord.setCostTimeMs(result.getCostTimeMs());
            updateRecord.setErrorMsg("");

            aiGradingRecordMapper.updateByPrimaryKeySelective(updateRecord);
            logger.info("AI 批改完成: customerAnswerId={}, score={}", record.getCustomerAnswerId(), result.getSuggestedScore());

        } catch (Exception e) {
            logger.error("AI 批改失败: customerAnswerId=" + record.getCustomerAnswerId(), e);
            String msg = e.getMessage();
            if (msg == null || msg.trim().isEmpty()) {
                msg = e.getClass().getSimpleName();
            }
            if (msg.length() > 450) {
                msg = msg.substring(0, 450);
            }

            updateRecord.setStatus(3); // 3-失败
            updateRecord.setErrorMsg(msg);
            aiGradingRecordMapper.updateByPrimaryKeySelective(updateRecord);
        }
    }
}