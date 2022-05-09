view: fact_eor_terminations {
  sql_table_name: "DBT_EOR"."FACT_EOR_TERMINATIONS"
    ;;

  dimension_group: client_desired_end {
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
    sql: CAST(${TABLE}."CLIENT_DESIRED_END_DATE" AS TIMESTAMP_NTZ) ;;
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

  dimension_group: end_date {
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

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: ex_assignee_id {
    type: number
    sql: ${TABLE}."EX_ASSIGNEE_ID" ;;
  }

  dimension: final_invoice_type {
    type: string
    sql: ${TABLE}."FINAL_INVOICE_TYPE" ;;
  }

  dimension: legal_fee_amount {
    type: number
    sql: ${TABLE}."LEGAL_FEE_AMOUNT" ;;
  }

  dimension: legal_fee_state {
    type: string
    sql: ${TABLE}."LEGAL_FEE_STATE" ;;
  }

  dimension: pto_amount {
    type: number
    sql: ${TABLE}."PTO_AMOUNT" ;;
  }

  dimension: pto_state {
    type: string
    sql: ${TABLE}."PTO_STATE" ;;
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}."REQUESTER_ID" ;;
  }

  dimension: severance_amount {
    type: number
    sql: ${TABLE}."SEVERANCE_AMOUNT" ;;
  }

  dimension: severance_state {
    type: string
    sql: ${TABLE}."SEVERANCE_STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: termination_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."TERMINATION_ID" ;;
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}."TERMINATION_TYPE" ;;
  }

  dimension: ex_assignee_email {
    type: string
    sql: ${TABLE}."EX_ASSIGNEE_EMAIL" ;;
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

  dimension: days_since_last_termination_update {
    type: number
    sql: datediff(hour, ${updated_time}, current_timestamp()) / 24 ;;
    description: "Days since the last termination update."
  }

############
#---SETS---#
############

  set: detail {
    fields: [
      eor_contract_id,
      status,
      days_since_last_termination_update,
      updated_time,
      fact_contracts.admin_dash_link
    ]
  }

################
#---MEASURES---#
################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: avg_days_since_last_termination_update {
    type: average
    label: "Avg days since the last termination update"
    value_format: "0.00"
    sql: ${days_since_last_termination_update} ;;
    drill_fields: [detail*]
  }
}
