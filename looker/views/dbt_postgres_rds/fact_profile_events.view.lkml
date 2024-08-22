view: fact_profile_events {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_profile_events
    -- if prod -- analytics.dbt_postgres_rds.fact_profile_events
    ;;

  dimension: actor_id {
    type: number
    sql: ${TABLE}."ACTOR_ID" ;;
  }

  dimension: actor_type {
    type: string
    sql: ${TABLE}."ACTOR_TYPE" ;;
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

  dimension: new_event_value {
    type: string
    sql: ${TABLE}."NEW_EVENT_VALUE" ;;
  }

  dimension: payload {
    type: string
    sql: ${TABLE}."PAYLOAD" ;;
  }

  dimension: payment_transaction_id {
    type: string
    description: "References payments.transaction.id"
    sql: ${TABLE}."PAYMENT_TRANSACTION_ID" ;;
  }

  dimension: transaction_id {
    type: string
    description: "References public.transaction.id"
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: withdrawal_id {
    type: string
    description: "References public.withdrawal.id"
    sql: ${TABLE}."WITHDRAWAL_ID" ;;
  }


  dimension: previous_event_value {
    type: string
    sql: ${TABLE}."PREVIOUS_EVENT_VALUE" ;;
  }

  dimension: profile_event_id {
    type: number
    sql: ${TABLE}."PROFILE_EVENT_ID" ;;
    primary_key: yes
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: deletion_type {
    type: string
    description: "the way the contractor account was deleted, by the user or by admin"
    sql: ${TABLE}."DELETION_TYPE" ;;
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

  measure: count {
    type: count
    drill_fields: []
  }
}
