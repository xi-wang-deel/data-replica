view: fact_payment_transactions {
  sql_table_name: "DBT_PAYMENTS"."FACT_PAYMENT_TRANSACTIONS" ;;

  #######################
  # DIMENSIONS
  #######################


  dimension: payment_transaction_id {
    primary_key: yes
    type: number
    #hidden:  yes
    sql: ${TABLE}."PAYMENT_TRANSACTION_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: account {
    type: number
    sql: ${TABLE}."ACCOUNT" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: data {
    type: string
    sql: ${TABLE}."DATA" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FIXERIO_RATE" ;;
  }

  dimension: payment_type {
    type: string
    sql: ${TABLE}."PAYMENT_TYPE" ;;
  }

  dimension: review_status {
    type: string
    sql: ${TABLE}."REVIEW_STATUS" ;;
  }

  dimension: is_first_status_change_duration_sla_breached {
    type: string
    sql: ${TABLE}."IS_FIRST_STATUS_CHANGE_DURATION_SLA_BREACHED" ;;
  }

  dimension: is_completed_duration_sla_breached {
    type: string
    sql: ${TABLE}."IS_COMPLETED_DURATION_SLA_BREACHED" ;;
  }

  dimension: hours_to_first_status_change_by_agent {
    type: number
    sql: ${TABLE}."HOURS_TO_FIRST_STATUS_CHANGE_BY_AGENT" ;;
  }

  dimension: hours_to_completed_by_agent {
    type: number
    sql: ${TABLE}."HOURS_TO_COMPLETED_BY_AGENT" ;;
  }

  dimension_group: first_status_change_by_agent {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_STATUS_CHANGE_BY_AGENT_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: status_changed_by_agent_to_completed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STATUS_CHANGED_BY_AGENT_TO_COMPLETED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: status_changed_by_agent_to_in_progress {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STATUS_CHANGED_BY_AGENT_TO_IN_PROGRESS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: status_changed_by_agent_to_skipped {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STATUS_CHANGED_BY_AGENT_TO_SKIPPED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: status_changed_by_agent_to_pending {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STATUS_CHANGED_BY_AGENT_TO_PENDING_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  #######################
  #  CUSTOM DIMENSIONS  #
  #######################

  #######################
  #      MEASURES       #
  #######################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_transactions_amount {
    type: sum
    precision: 2
    sql: ${amount};;
    drill_fields: [detail*]
  }

  measure: count_distinct_accounts {
    type: count_distinct
    sql:  ${account} ;;
  }

  measure: count_distinct_currency {
    type: count_distinct
    sql:  ${currency} ;;
  }

  measure: count_completed_by_agent {
    type: count
    filters: [hours_to_completed_by_agent: ">=0"]
    drill_fields: [detail*]
  }

  measure: count_completed_by_agent_sla_breached {
    type: count
    filters: [is_completed_duration_sla_breached: "true"]
    drill_fields: [detail*]
  }

  measure: pct_completed_by_agent_sla_breached {
    type: number
    sql: ${count_completed_by_agent_sla_breached} / nullif(${count_completed_by_agent}, 0) ;;
    value_format: "0.00%"
    drill_fields: [detail*]
  }

  measure: avg_hours_to_completed_by_agent {
    type: average
    sql: ${hours_to_completed_by_agent} ;;
    filters: [hours_to_completed_by_agent: ">=0"]
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: avg_hours_to_first_status_change_by_agent {
    type: average
    sql: ${hours_to_first_status_change_by_agent} ;;
    filters: [hours_to_first_status_change_by_agent: ">=0"]
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: median_hours_to_completed_by_agent {
    type: number
    sql: median(${hours_to_completed_by_agent}) ;;
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: median_hours_to_first_status_change_by_agent {
    type: number
    sql: median(${hours_to_first_status_change_by_agent}) ;;
    value_format: "0.0"
    drill_fields: [detail*]
  }

################
#     SETS     #
################

  set: detail {
    fields: [
      payment_transaction_id,
      provider,
      type,
      payment_type,
      amount,
      currency,
      fx_rate,
      review_status,
      created_time,
      first_status_change_by_agent_time,
      status_changed_by_agent_to_completed_time,
      hours_to_first_status_change_by_agent,
      hours_to_completed_by_agent
    ]
  }

}
