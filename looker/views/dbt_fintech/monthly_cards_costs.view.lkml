view: monthly_cards_costs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.monthly_cards_costs
    -- if prod -- analytics.dbt_deel_cards.monthly_cards_costs
    ;;

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
    description: "Link to dim_contractor."
  }

  dimension_group: month {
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
    sql: ${TABLE}."MONTH" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_amout_usd {
    type: sum
    sql: ${amount_usd} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [contractor_id]
  }

}
