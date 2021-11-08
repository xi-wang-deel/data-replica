view: chatloads_home_team_percontract {
  derived_table: {
    sql: select * from dbt_zendesk_support.zd_home_chatloads_per_contract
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

  dimension: chat_load_over_active_contracts {
    type: number
    sql: ${TABLE}."CHAT_LOAD_OVER_ACTIVE_CONTRACTS" ;;
  }

  set: detail {
    fields: [month, chat_load_over_active_contracts]
  }
}
