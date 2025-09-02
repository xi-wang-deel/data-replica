view: adjustments_ocr_results {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.adjustments_ocr_results
    -- if prod -- analytics.payroll.adjustments_ocr_results
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Isabel Rojas
## Created date: 11/08/25
## Updated date: 11/08/25
## Description: Table surfacing OCRs results related to expenses

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: adjustment_ocr_result_id {
    label: "Adjustment OCR Result ID"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ADJUSTMENT_OCR_RESULT_ID" ;;
  }
  dimension: attachment_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ATTACHMENT_ID" ;;
  }
  dimension_group: created {
    group_label: "Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: ocr_result {
    label: "OCR Result"
    group_label: "Results"
    type: string
    sql: ${TABLE}."OCR_RESULT" ;;
  }
  dimension: ocr_result_key {
    label: "OCR Result Key"
    group_label: "Results"
    type: string
    sql: ${TABLE}."OCR_RESULT_KEY" ;;
  }
  dimension_group: updated {
    group_label: "Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count OCR Results"
    description: "Count of number of OCR Results"
    type: count
  }

#}

}
