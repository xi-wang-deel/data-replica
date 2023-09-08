view: fact_payslips {
  sql_table_name: "DBT_CORE_PAYROLL"."FACT_PAYSLIPS"
    ;;

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_END" ;;
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_START" ;;
  }

  dimension_group: deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_oid {
    type: number
    description: "Contract OID"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: filename {
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension: is_most_recent {
    type: yesno
    sql: ${TABLE}."IS_MOST_RECENT" ;;
  }

  dimension: payslip_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."PAYSLIP_ID" ;;
  }

  dimension: payroll_package_id {
    type: number
    sql: ${TABLE}."PAYROLL_PACKAGE_ID" ;;
  }

  dimension_group: rejected {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: rejected_by_user_id {
    type: number
    sql: ${TABLE}."REJECTED_BY_USER_ID" ;;
  }

  dimension: rejected_reason {
    type: string
    sql: ${TABLE}."REJECTED_REASON" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: uploaded {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."UPLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: uploader_user_id {
    type: number
    sql: ${TABLE}."UPLOADER_USER_ID" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: payslip_type {
    type: string
    sql: ${TABLE}."PAYSLIP_TYPE" ;;
  }

  dimension: published_by {
    type: number
    sql: ${TABLE}."PUBLISHED_BY" ;;
  }

  dimension: global_payroll_details_id {
    type: number
    sql: ${TABLE}."GLOBAL_PAYROLL_DETAILS_ID" ;;
  }

  dimension: global_payroll_contract_id {
    type: number
    sql: ${TABLE}."GLOBAL_PAYROLL_CONTRACT_ID" ;;
  }

  dimension_group: last_published_payslip_uploaded_date {
    type: time
    timeframes: [
      date
    ]
    sql: CAST(${TABLE}."LAST_PUBLISHED_PAYSLIP_UPLOADED_DATE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: published {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."PUBLISHED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_uploaded_5_days_before_cycle_end {
    type: yesno
    sql: datediff(days, ${uploaded_time}, ${cycle_end_date}) >= 5 ;;
  }

  dimension: is_api_integration {
    type: yesno
    description: "Identifies whether the integration of payslips between payroll platforms was done via API"
    sql: ${TABLE}."IS_API_INTEGRATION" ;;
  }

  #####################
  #       MEASURES    #
  #####################

  measure: count {
    label: "Count of Payslips"
    type: count
    drill_fields: [contract.admin_payslip_link, payslip_id, created_date, cycle_start_date, cycle_end_date, status]
  }


  measure: count_uploaded_5_days_before_cycle_end {
    type: count
    filters: [is_uploaded_5_days_before_cycle_end: "yes"]
    drill_fields: [contract.admin_payslip_link, payslip_id, created_date, cycle_start_date, cycle_end_date, status]
  }

  measure: pct_uploaded_5_days_before_cycle_end {
    type: number
    sql: ${count_uploaded_5_days_before_cycle_end} /  ${count};;
    value_format_name: percent_1
    drill_fields: [contract.admin_payslip_link, payslip_id, created_date, cycle_start_date, cycle_end_date, status]
  }

  measure: max_updated_date {
    type: date
    sql: max(${updated_date});;
    drill_fields: [contract.admin_payslip_link, payslip_id, created_date, cycle_start_date, cycle_end_date, status]
  }
}
