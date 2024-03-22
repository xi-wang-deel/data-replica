view: fact_cards_balances {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.fact_cards_balances
    -- if prod -- analytics.dbt_deel_cards.fact_cards_balances
    ;;

  dimension: balance {
    type: number
    sql: ${TABLE}."BALANCE" ;;
    description: "Balance amount."
  }

  dimension: card_balance_id {
    type: number
    sql: ${TABLE}."CARD_BALANCE_ID" ;;
    primary_key: yes
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
    description: "Link to dim_contractor."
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

  dimension: holder {
    type: string
    sql: ${TABLE}."HOLDER" ;;
    description: "All cards are provided by Nium."
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_balance {
    type: sum
    sql: ${balance} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [contractor_id]
  }
}
