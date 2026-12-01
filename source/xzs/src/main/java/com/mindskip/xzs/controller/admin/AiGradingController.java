package com.mindskip.xzs.controller.admin;

import com.mindskip.xzs.base.BaseApiController;
import com.mindskip.xzs.base.RestResponse;
import com.mindskip.xzs.service.ai.AiGradingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController("AdminAiGradingController")
@RequestMapping(value = "/api/admin/exam/paper/answer/ai")
public class AiGradingController extends BaseApiController {

    @Autowired
    private AiGradingService aiGradingService;

    /**
     * 1. 触发答卷 AI 预批改
     */
    @PostMapping("/grade/{examPaperAnswerId}")
    public RestResponse<Object> triggerGrading(
            @PathVariable Integer examPaperAnswerId,
            @RequestParam(value = "forceRetry", required = false, defaultValue = "false") boolean forceRetry) {
        Map<String, Object> result = aiGradingService.triggerGrading(examPaperAnswerId, forceRetry);
        return RestResponse.ok(result);
    }

    /**
     * 2. 查询答卷 AI 批改状态与结果
     */
    @GetMapping("/result/{examPaperAnswerId}")
    public RestResponse<Object> getGradingResult(@PathVariable Integer examPaperAnswerId) {
        Map<String, Object> result = aiGradingService.getGradingResult(examPaperAnswerId);
        return RestResponse.ok(result);
    }

    /**
     * 3. 标记教师采纳或人工打分
     */
    @PostMapping("/adopt")
    public RestResponse<Object> adopt(@RequestBody Map<String, Object> body) {
        if (body.get("customerAnswerId") == null || body.get("isAdopted") == null) {
            return RestResponse.fail(2, "参数 customerAnswerId 和 isAdopted 不能为空");
        }
        Integer customerAnswerId = Integer.valueOf(body.get("customerAnswerId").toString());
        Integer isAdopted = Integer.valueOf(body.get("isAdopted").toString());
        Double customScore = body.get("customScore") != null
                ? Double.valueOf(body.get("customScore").toString())
                : null;
        aiGradingService.updateAdoptStatus(customerAnswerId, isAdopted, customScore);
        return RestResponse.ok();
    }
}