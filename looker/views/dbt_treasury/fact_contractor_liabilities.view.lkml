
view: fact_contractor_liabilities {
  sql_table_name: "DBT_TREASURY"."FACT_CONTRACTOR_LIABILITIES"
    ;;


  dimension: currency {
    type: string
    primary_key: yes
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: amount_in_local_currency {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  ########## MEASURES ##################

  measure: count {
    type: count
    drill_fields: []
  }

  measure: sum_amount_in_local_currency {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."AMOUNT" ;;
  }

}
