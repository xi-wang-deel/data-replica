view: fact_payment_transactions {
    sql_table_name:
        -- if dev -- dev_analytics.payments.fact_payment_transactions
        -- if prod -- analytics.payments.fact_payment_transactions
    ;;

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

  dimension: amount_usd {
    type: number
    sql: DIV0(${amount},${fx_rate}) ;;
    description: "Payment transaction amount in USD, using the converion rate from int_forex."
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

  dimension: is_manually_reviewed {
    type: yesno
    sql: ${TABLE}."IS_MANUALLY_REVIEWED" ;;
    description: "True if transaction was reconciled with invoice manually. Logic provided by payments dev team —> it looks at two points:
    a) legacy approach used mostly before September 2024 —> 0 profile events because transaction was linked via reconciliation tool
    b) new approach where on/after September 2024 —> transaction was fully manually reconciled with invoice(s)"
  }

  dimension: is_partially_manually_reviewed {
    type: yesno
    sql: ${TABLE}."IS_PARTIALLY_MANUALLY_REVIEWED" ;;
    description: "True if transaction was reconciled with invoice partially manually. This happens with one invoice transaction was reconciled by auto rules with some invoices, but remaining amount was reconciled manually by agent."
  }

  dimension: is_org_to_be_allocated_since_2024 {
    type: yesno
    sql: ${TABLE}.is_org_to_be_allocated_since_2024 ;;
    description: "True if the org hast at least 1 payment transaction such that: payment_type = client_payment, allocation_status in
('UNALLOCATED', 'PARTIALLY_ALLOCATED') and payment transaction created after 2024."
  }



}
