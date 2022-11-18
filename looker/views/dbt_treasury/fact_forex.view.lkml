view: fact_forex {
  sql_table_name: "DBT_TREASURY"."FACT_FOREX"
  ;;


  dimension_group: conversion_date {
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
    sql: ${TABLE}."CONVERSION_DATE" ;;
  }


  dimension: from_currency {
    type: string
    sql: ${TABLE}."FROM_CURRENCY" ;;
  }

  dimension: to_currency {
    type: string
    sql: ${TABLE}."TO_CURRENCY" ;;
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: pk_row_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: concat(${conversion_date_date}, ${from_currency}, ${to_currency}) ;;
  }



  ########## MEASURES ###############

  measure: count {
    type: count
  }

  measure: avg_fx_rate {
    type: average
    value_format: "0.0000"
    sql: ${fx_rate} ;;
  }

  measure: min_fx_rate {
    type: min
    value_format: "0.0000"
    sql: ${fx_rate} ;;
    drill_fields: []
  }

  measure: max_fx_rate {
    type: max
    value_format: "0.0000"
    sql: ${fx_rate} ;;
    drill_fields: []
  }


    }
