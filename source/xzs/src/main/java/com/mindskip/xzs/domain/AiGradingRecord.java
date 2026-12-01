package com.mindskip.xzs.domain;

import java.io.Serializable;
import java.util.Date;

public class AiGradingRecord implements Serializable {
    private static final long serialVersionUID = 1L;

    private Long id;
    private Integer examPaperAnswerId;
    private Integer customerAnswerId;
    private Integer questionId;
    /** 1-批改中 2-已完成 3-失败 */
    private Integer status;
    /** AI建议得分(10倍整数存储，如8.5分存为85) */
    private Integer aiScore;
    private String aiComment;
    private String modelName;
    /** 0-未处理 1-一键采纳 2-人工修改 */
    private Integer isAdopted;
    private String errorMsg;
    private Integer costTimeMs;
    private Date createTime;
    private Date updateTime;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Integer getExamPaperAnswerId() { return examPaperAnswerId; }
    public void setExamPaperAnswerId(Integer examPaperAnswerId) { this.examPaperAnswerId = examPaperAnswerId; }
    public Integer getCustomerAnswerId() { return customerAnswerId; }
    public void setCustomerAnswerId(Integer customerAnswerId) { this.customerAnswerId = customerAnswerId; }
    public Integer getQuestionId() { return questionId; }
    public void setQuestionId(Integer questionId) { this.questionId = questionId; }
    public Integer getStatus() { return status; }
    public void setStatus(Integer status) { this.status = status; }
    public Integer getAiScore() { return aiScore; }
    public void setAiScore(Integer aiScore) { this.aiScore = aiScore; }
    public String getAiComment() { return aiComment; }
    public void setAiComment(String aiComment) { this.aiComment = aiComment; }
    public String getModelName() { return modelName; }
    public void setModelName(String modelName) { this.modelName = modelName; }
    public Integer getIsAdopted() { return isAdopted; }
    public void setIsAdopted(Integer isAdopted) { this.isAdopted = isAdopted; }
    public String getErrorMsg() { return errorMsg; }
    public void setErrorMsg(String errorMsg) { this.errorMsg = errorMsg; }
    public Integer getCostTimeMs() { return costTimeMs; }
    public void setCostTimeMs(Integer costTimeMs) { this.costTimeMs = costTimeMs; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }
}