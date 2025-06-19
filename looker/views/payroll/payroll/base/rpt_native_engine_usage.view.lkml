view: rpt_native_engine_usage {
  sql_table_name:
  -- if dev -- dev_analytics.rpt_payroll.rpt_native_engine_usage
  -- if prod -- analytics.rpt_payroll.rpt_native_engine_usage
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksandra Plentsova ;;
## Created date: 19/06/25;;
## Updated date: 19/06/25;;
## Description: Reporting model to present OKR for Deel Local ;;

#}

  dimension_group: cycle_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_END_DATE" ;;
  }
  dimension_group: cycle_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_START_DATE" ;;
  }
  dimension_group: date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }
  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }
  dimension: has_contract_onboarded_dl {
    type: yesno
    sql: ${TABLE}."HAS_CONTRACT_ONBOARDED_DL" ;;
  }
  dimension: has_data_update_dl {
    type: yesno
    sql: ${TABLE}."HAS_DATA_UPDATE_DL" ;;
  }
  dimension: has_payslip_retrieval_dl {
    type: yesno
    sql: ${TABLE}."HAS_PAYSLIP_RETRIEVAL_DL" ;;
  }
  dimension: has_rtp_successful_sync_dl {
    type: yesno
    sql: ${TABLE}."HAS_RTP_SUCCESSFUL_SYNC_DL" ;;
  }
  dimension: has_rtp_sync_dl {
    type: yesno
    sql: ${TABLE}."HAS_RTP_SYNC_DL" ;;
  }
  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }
  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_TYPE" ;;
  }
  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }
  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  measure: count {
    type: count
  }
}
