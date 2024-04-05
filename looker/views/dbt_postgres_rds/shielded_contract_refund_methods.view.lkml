view: shielded_contract_refund_methods {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.shielded_contract_refund_methods
    -- if prod -- analytics.dbt_deel_shield.shielded_contract_refund_methods
    ;;

  dimension: shielded_contract_refund_method_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."SHIELDED_CONTRACT_REFUND_METHOD_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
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

  dimension: refund_client_method_id {
    type: number
    sql: ${TABLE}."REFUND_CLIENT_METHOD_ID" ;;
  }

  dimension: selected_by_profile_id {
    type: number
    sql: ${TABLE}."SELECTED_BY_PROFILE_ID" ;;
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

}
