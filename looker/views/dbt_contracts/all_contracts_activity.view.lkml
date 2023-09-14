view: all_contracts_activity {
  sql_table_name: "DBT_CONTRACTS"."ALL_CONTRACTS_ACTIVITY"
  ;;

  set: details {
    fields: [
      contract_id,
      contract_oid,
      contract_type_main,
      contract_type_group
    ]
  }

  dimension: unique_key {
    primary_key: yes
    type: string
    hidden:  yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: number
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: client_profile_id {
    type: string
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: client_legal_entity_id {
    type: string
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: is_shielded {
    type: yesno
    sql: ${TABLE}."IS_SHIELDED" ;;
  }

  dimension: is_internal {
    type: yesno
    sql: ${TABLE}."IS_INTERNAL" ;;
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension_group: date {
    label: "Calendar"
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
    sql: ${TABLE}."DATE" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  measure: count {
    type: count
  }

  measure: count_distinct_contracts {
    label: "Count Distinct Contracts"
    type: count_distinct
    sql: ${contract_oid} ;;
    drill_fields: [details*]
  }
}
