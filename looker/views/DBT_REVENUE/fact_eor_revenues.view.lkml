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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: eor_country {
    type: string
    sql: ${TABLE}."EOR_COUNTRY" ;;
  }

  measure: management_fee_usd {
    type: sum
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  measure: eor_management_commission {
    type: sum
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
  }

  measure: adjustments_usd {
    type: sum
    sql: ${TABLE}."ADJUSTMENTS_USD" ;;
  }

  measure: eor_revenue {
    type: sum
    sql: ${TABLE}."AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [eor_country, eor_type, eor_revenue, management_fee_usd, eor_management_commission, adjustments_usd]
  }

  measure: eor_contracts {
    type:  count
  }

  measure: avg_eor_revenue {
    type:  number
    value_format_name:  usd_0
    sql: ${eor_revenue} / ${eor_contracts} ;;
  }

  measure: avg_management_fee {
    type:  average
    value_format_name:  usd_0
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  measure: avg_management_commission {
    type:  average
    value_format_name: percent_0
    sql: ${TABLE}."EOR_MANAGEMENT_COMMISSION" ;;
  }

  measure: avg_adjustment {
    type:  average
    value_format: ".00$"
    sql: ${TABLE}."ADJUSTMENTS_USD" ;;
  }


}
