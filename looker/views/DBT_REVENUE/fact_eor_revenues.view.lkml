view: fact_eor_revenues {
  sql_table_name: "DBT_REVENUE"."FACT_EOR_REVENUES"
    ;;

  dimension: invoice_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."INVOICE_ISSUED_AT" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: eor_country {
    type: string
    sql: ${TABLE}."EOR_COUNTRY" ;;
  }

  dimension: eor_management_commission {
    type: number
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
  }

  measure: sum_management_fee_usd {
    type: sum
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  measure: sum_adjustments_usd {
    type: sum
    sql: ${TABLE}."ADJUSTMENTS_USD" ;;
  }

  measure: sum_eor_revenue {
    type: sum
    sql: ${TABLE}."AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [eor_country, eor_type, sum_eor_revenue, sum_management_fee_usd, eor_management_commission, sum_adjustments_usd]
  }

  measure: count_eor_contracts {
    type:  count_distinct
    sql: ${contract_id} ;;
  }

  measure: avg_eor_revenue {
    type:  number
    value_format_name:  usd_0
    sql: ${sum_eor_revenue} / ${count_eor_contracts} ;;
    group_label: "AVG metrics"
  }

  measure: avg_management_fee {
    type:  average
    value_format_name:  usd_0
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
    group_label: "AVG metrics"
  }

  measure: avg_management_commission {
    type:  average
    value_format_name: percent_0
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
    group_label: "AVG metrics"
  }

  measure: avg_adjustment {
    type:  average
    value_format: ".00$"
    sql: ${TABLE}."ADJUSTMENTS_USD" ;;
    group_label: "AVG metrics"
  }


}
