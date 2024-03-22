view: deel_abandoned_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_contracts.deel_abandoned_contracts
    -- if prod -- analytics.dbt_contracts.deel_abandoned_contracts
    ;;

  set: details {
    fields: [
      contract_id,
      created_at_raw,
      did_client_opt_out,
      terminated_at_raw,
      is_postgres_deleted
    ]
  }

  dimension_group: _fivetran_synced {
    hidden: yes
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
    sql: CAST(${TABLE}."_FIVETRAN_SYNCED" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created_at {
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

  dimension: did_client_opt_out {
    type: yesno
    sql: ${TABLE}."DID_CLIENT_OPT_OUT" ;;
  }

  dimension_group: email_sent_at {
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
    sql: CAST(${TABLE}."EMAIL_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_postgres_deleted {
    type: yesno
    sql: ${TABLE}."IS_POSTGRES_DELETED" ;;
  }

  dimension_group: terminated_at {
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
    sql: CAST(${TABLE}."TERMINATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: terminated_date {
    type: date
    sql: DATE(${TABLE}."TERMINATED_AT") ;;
  }

  dimension_group: updated_at {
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

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    drill_fields: [details*]
  }

  measure: count_distinct_terminated_contracts {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    filters: [terminated_date: "-NULL"]
    drill_fields: [details*]
  }

  measure: count_distinct_contracts_not_terminated_opted_out {
    description: "# of contracts that were eligible to be terminated but were not because the client opted out"
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    filters: [terminated_date: "NULL", did_client_opt_out: "Yes"]
    drill_fields: [details*]
  }

  measure: count_distinct_contracts_awaiting_action_from_client{
    description: "# of contracts that have not passed the 7-day deadline"
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    filters: [terminated_date: "NULL", did_client_opt_out: "No"]
    drill_fields: [details*]
  }

  measure: count_distinct_contracts_not_terminated_for_other_reason{
    description: "# of contracts that were eligible to be terminated but were not because the client paid the invoices or added WeWork/Hofy/Premium. Note that the client did not necessarily opt out"
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    filters: [is_postgres_deleted: "Yes"]
    drill_fields: [details*]
  }
}
