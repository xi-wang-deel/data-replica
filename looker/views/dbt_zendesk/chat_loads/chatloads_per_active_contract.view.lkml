view: chatloads_per_active_contract {
  derived_table: {
    sql: select * from dbt_zendesk_support.zd_chatloads_per_active_contract
      ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: month {
    type: date
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
  }

  dimension: chat_load_over_active_contracts {
    type: number
    sql: ${TABLE}."CHAT_LOAD_OVER_ACTIVE_CONTRACTS" ;;
  }

  set: detail {
    fields: [month, team_name, chat_load_over_active_contracts]
  }
}
