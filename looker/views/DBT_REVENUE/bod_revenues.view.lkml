view: bod_revenues {
  sql_table_name: "DBT_REVENUE"."BOD_REVENUE"
    ;;

  dimension: revenue_month {
    primary_key: yes
    hidden: no
    sql: ${TABLE}."MONTH" ;;
  }

  measure: payments {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${payments} ;;
  }

  measure: saas_contractor {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${saas_contractor} ;;
  }

  measure: saas_eor {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${saas_eor} ;;
  }

  measure: card {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${card} ;;
  }

  measure: advance {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${advance} ;;
  }

  measure: zeitgold {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${zeitgold} ;;
  }

  measure: total {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${total} ;;
  }

}
