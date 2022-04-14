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

    }
