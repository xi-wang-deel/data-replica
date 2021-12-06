view: fact_eor_payslips {
  sql_table_name: "DBT_EOR"."FACT_EOR_PAYSLIPS"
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

  #####################
  #       MEASURES    #
  #####################

  measure: count {
    type: count
    drill_fields: [contract.admin_dash_link, payslip_id, created_date, cycle_start_date, cycle_end_date, status]
  }
}
