view: fact_treasury_reconciliations {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_RECONCILIATIONS"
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

  dimension: explanation {
    type: string
    sql: ${TABLE}."EXPLANATION" ;;
  }

  dimension: external_financial_account_id {
    type: number
    sql: ${TABLE}."EXTERNAL_FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: is_reconciled {
    type: yesno
    sql: ${TABLE}."IS_RECONCILED" ;;
  }

  dimension: receiver_id {
    type: number
    sql: ${TABLE}."RECEIVER_ID" ;;
  }

  dimension: reconciled_by {
    type: string
    sql: ${TABLE}.reconciled_by ;;
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}."RECONCILIATION_ID" ;;
    primary_key: yes
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

 dimension: deel_platform_id {
   type: number
   sql: ${TABLE}."DEEL_PLATFORM_ID" ;;
 }

 dimension: deel_platform_type {
   type: string
   sql: ${TABLE}."DEEL_PLATFORM_TYPE" ;;
 }

  dimension: attachment_counter_party_amount {
    type: number
    sql: ${TABLE}."ATTACHMENT_COUNTER_PARTY_AMOUNT" ;;
  }

  dimension: attachment_counter_party_currency {
    type: string
    sql: ${TABLE}."ATTACHMENT_COUNTER_PARTY_CURRENCY" ;;
  }

  dimension: attachment_currency {
    type: string
    sql: ${TABLE}."ATTACHMENT_CURRENCY" ;;
  }

  dimension: attachment_fx_rate {
    type: number
    sql: ${TABLE}."ATTACHMENT_FX_RATE" ;;
  }

  dimension: attachment_amount {
    type: number
    sql: ${TABLE}."ATTACHMENT_AMOUNT" ;;
  }

  dimension: netsuite_journal_entry_id {
    type: number
    sql: ${TABLE}."NETSUITE_JOURNAL_ENTRY_ID" ;;
  }

  ##############
  #---DETAIL---#
  ##############

  set: detail {
    fields: [reconciliation_id, created_time, type, explanation, is_reconciled]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_reconciled {
    type: sum
    sql: case when ${is_reconciled} = true then 1 else 0 end ;;
    drill_fields: [detail*]
  }
}
