package com.mindskip.xzs.repository;

import com.mindskip.xzs.domain.AiGradingRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface AiGradingRecordMapper {

    int insert(AiGradingRecord record);

    int updateByPrimaryKeySelective(AiGradingRecord record);

    AiGradingRecord selectByCustomerAnswerId(@Param("customerAnswerId") Integer customerAnswerId);

    List<AiGradingRecord> selectByExamPaperAnswerId(@Param("examPaperAnswerId") Integer examPaperAnswerId);

    int updateAdoptStatus(@Param("customerAnswerId") Integer customerAnswerId, @Param("isAdopted") Integer isAdopted);
}