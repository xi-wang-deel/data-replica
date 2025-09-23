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
## Updated date: 27/06/25;;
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
  dimension: has_contract_onboarded_dl_automation{
    type: yesno
    sql: ${TABLE}."HAS_CONTRACT_ONBOARDED_DL_AUTOMATION" ;;
  }
  dimension: has_data_update_dl_automation {
    type: yesno
    sql: ${TABLE}."HAS_DATA_UPDATE_DL_AUTOMATION" ;;
  }
  dimension: has_payslip_retrieval_dl {
    type: yesno
    sql: ${TABLE}."HAS_PAYSLIP_RETRIEVAL_DL_AUTOMATION" ;;
  }
  dimension: has_rtp_sync_dl {
    type: yesno
    sql: ${TABLE}."HAS_RTP_SYNC_DL_AUTOMATION" ;;
  }
  dimension: has_g2n_retrieval_dl_automation {
    type: yesno
    sql: ${TABLE}."HAS_G2N_RETRIEVAL_DL_AUTOMATION" ;;
  }
  dimension: has_employee_sync_integration_automation {
    type: yesno
    sql: ${TABLE}."HAS_EMPLOYEE_SYNC_INTEGRATION_AUTOMATION" ;;
  }
  dimension: is_cycle_active{
    type: yesno
    sql: ${TABLE}.is_cycle_active ;;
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
  dimension: vendor {
    type: string
    sql: ${TABLE}."VENDOR" ;;
  }
  dimension: count_total_contracts_onboarded {
    sql: ${TABLE}.cnt_total_contracts_onboarded ;;
  }
  dimension: count_dl_contracts_onboarded {
    sql: ${TABLE}.cnt_dl_contracts_onboarded ;;
  }
  dimension: count_total_data_logs {
    sql: ${TABLE}.cnt_total_data_logs ;;
  }
  dimension: count_dl_data_logs {
    sql: ${TABLE}.cnt_dl_data_logs ;;
  }
  dimension: count_success_dl_g2n_retrieved {
    sql: ${TABLE}.cnt_success_dl_g2n_retrieved ;;
  }
  dimension: count_dl_g2n_retrieved {
    sql: ${TABLE}.cnt_dl_g2n_retrieved ;;
  }
  dimension: count_total_rtp_sync {
    sql: ${TABLE}.cnt_total_rtp_sync ;;
  }
  dimension: count_success_rtp_sync {
    sql: ${TABLE}.cnt_success_rtp_sync ;;
  }
  dimension: count_total_employee_sync {
    sql: ${TABLE}.cnt_total_employee_sync ;;
  }
  dimension: count_dl_employee_sync {
    sql: ${TABLE}.cnt_dl_employee_sync ;;
  }
  dimension: count_dl_payslips {
    sql: ${TABLE}.cnt_dl_payslips ;;
  }
  measure: count {
    type: count
  }
  measure: cnt_total_contracts_onboarded {
    type: sum
    sql: ${TABLE}.cnt_total_contracts_onboarded ;;
  }
  measure: cnt_dl_contracts_onboarded {
    type: sum
    sql: ${TABLE}.cnt_dl_contracts_onboarded ;;
  }
  measure: cnt_total_data_logs {
    type: sum
    sql: ${TABLE}.cnt_total_data_logs ;;
  }
  measure: cnt_dl_data_logs {
    type: sum
    sql: ${TABLE}.cnt_dl_data_logs ;;
  }
  measure: cnt_success_dl_g2n_retrieved {
    type: sum
    sql: ${TABLE}.cnt_success_dl_g2n_retrieved ;;
  }
  measure: cnt_dl_g2n_retrieved {
    type: sum
    sql: ${TABLE}.cnt_dl_g2n_retrieved ;;
  }
  measure: cnt_total_rtp_sync {
    type: sum
    sql: ${TABLE}.cnt_total_rtp_sync ;;
  }
  measure: cnt_success_rtp_sync {
    type: sum
    sql: ${TABLE}.cnt_success_rtp_sync ;;
  }
  measure: cnt_total_employee_sync {
    type: sum
    sql: ${TABLE}.cnt_total_employee_sync ;;
  }
  measure: cnt_dl_employee_sync {
    type: sum
    sql: ${TABLE}.cnt_dl_employee_sync ;;
  }

  measure: cnt_dl_payslips {
    type: sum
    sql: ${TABLE}.cnt_dl_payslips ;;
  }
}
