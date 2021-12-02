view: bod_revenues {
  sql_table_name: "DBT_REVENUE"."BOD_REVENUE"
    ;;

  dimension_group: revenue_d {
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MONTH" ;;
  }

  measure: payments_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."PAYMENTS" ;;
  }

  measure: fx_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."FX" ;;
  }

  measure: saas_contractor_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."SAAS_CONTRACTOR" ;;
  }

  measure: saas_eor_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."SAAS_EOR"  ;;
  }

  measure: card_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CARD" ;;
  }

  measure: advance_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."ADVANCE" ;;
  }

  measure: zeitgold_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."ZEITGOLD" ;;
  }

  measure: total_rev {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."TOTAL" ;;
  }

}
