view: fact_eor_sow {
  sql_table_name: "DBT_EOR"."FACT_EOR_SOW"
    ;;

  dimension: amended_items {
    type: string
    sql: ${TABLE}."AMENDED_ITEMS" ;;
  }

  dimension: amendments_order {
    type: number
    sql: ${TABLE}."AMENDMENTS_ORDER" ;;
  }

  dimension: client_signature {
    type: string
    sql: ${TABLE}."CLIENT_SIGNATURE" ;;
  }

  dimension_group: client_signed {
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
    sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: client_template_id {
    type: number
    sql: ${TABLE}."CLIENT_TEMPLATE_ID" ;;
  }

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

  dimension_group: effective {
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
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_address {
    type: string
    sql: ${TABLE}."EMPLOYEE_ADDRESS" ;;
  }

  dimension: employee_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_EMAIL" ;;
  }

  dimension: employee_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LEGAL_NAME" ;;
  }

  dimension: employee_nationality {
    type: string
    sql: ${TABLE}."EMPLOYEE_NATIONALITY" ;;
  }

  dimension: employee_personal_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_PERSONAL_ID" ;;
  }

  dimension: employee_qualification {
    type: string
    sql: ${TABLE}."EMPLOYEE_QUALIFICATION" ;;
  }

  dimension: employee_signature {
    type: string
    sql: ${TABLE}."EMPLOYEE_SIGNATURE" ;;
  }

  dimension_group: employee_signed {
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
    sql: CAST(${TABLE}."EMPLOYEE_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: employee_template_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_TEMPLATE_ID" ;;
  }

  dimension: employer_cost {
    type: number
    sql: ${TABLE}."EMPLOYER_COST" ;;
  }

  dimension: employment_type {
    type: string
    sql: ${TABLE}."EMPLOYMENT_TYPE" ;;
  }

  dimension_group: end {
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
    sql: CAST(${TABLE}."END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_client_signature {
    type: string
    sql: ${TABLE}."EOR_CLIENT_SIGNATURE" ;;
  }

  dimension_group: eor_client_signed {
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
    sql: CAST(${TABLE}."EOR_CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: eor_employee_signature {
    type: string
    sql: ${TABLE}."EOR_EMPLOYEE_SIGNATURE" ;;
  }

  dimension_group: eor_employee_signed {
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
    sql: CAST(${TABLE}."EOR_EMPLOYEE_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_sow_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EOR_SOW_ID" ;;
  }

  dimension: health_benefit {
    type: number
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: holidays_type {
    type: string
    sql: ${TABLE}."HOLIDAYS_TYPE" ;;
  }

  dimension: is_initial {
    type: yesno
    sql: ${TABLE}."IS_INITIAL" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension_group: late_start {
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
    sql: CAST(${TABLE}."LATE_START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: management_fee {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
  }

  dimension: management_fee_usd {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  dimension: organization_type {
    type: string
    sql: ${TABLE}."ORGANIZATION_TYPE" ;;
  }

  dimension: probation_period_type {
    type: string
    sql: ${TABLE}."PROBATION_PERIOD_TYPE" ;;
  }

  dimension: salary {
    type: number
    sql: ${TABLE}."SALARY" ;;
  }

  dimension: scope {
    type: string
    sql: ${TABLE}."SCOPE" ;;
  }

  dimension_group: sent_to_client {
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
    sql: CAST(${TABLE}."SENT_TO_CLIENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sent_to_employee {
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
    sql: CAST(${TABLE}."SENT_TO_EMPLOYEE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: start {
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
    sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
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

  dimension: variable {
    type: string
    sql: ${TABLE}."VARIABLE" ;;
  }

  measure: count {
    type: count
    drill_fields: [employee_legal_name]
  }

# EOR EX DASHBOARD: TIME FROM AMENDMENT REQUESTED TO AMENDMENT RESPONDED [MINUTES]
  measure: quote_responded_time_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: quote_responded_time_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: quote_responded_time_median {
    type: median
    label: "p50 (median)"
    group_label: "Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: quote_responded_time_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: quote_responded_time_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }

  measure: quote_responded_time_AVG {
    type: average
    label: "AVG"
    group_label: "Time to amendment review [minutes]"
    sql: case when datediff(millisecond, ${created_time}, ${sent_to_client_time}) > 0 then
                   datediff(minute, ${created_time}, ${sent_to_client_time})
              end;;
  }
}
