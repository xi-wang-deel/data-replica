view: fact_pro_rata_payments {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.fact_pro_rata_payments
        -- if prod -- analytics.dbt_payments.fact_pro_rata_payments
    ;;

  dimension: payment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."PAYMENT_ID" ;;
  }

  dimension: calculation_type {
    type: string
    description: "Type of calculation, working/calendar days or custom amount."
    sql: ${TABLE}."CALCULATION_TYPE" ;;
  }

  dimension_group: created_at {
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
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension: custom_amount {
    type: number
    sql: ${TABLE}."CUSTOM_AMOUNT" ;;
  }

  dimension_group: cycle_end {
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
    sql: ${TABLE}."CYCLE_END" ;;
  }

  dimension_group: cycle_start {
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
    sql: ${TABLE}."CYCLE_START";;
  }

  dimension: cycle_work_days {
    type: number
    sql: ${TABLE}."CYCLE_WORK_DAYS" ;;
  }

  dimension: daily_rate {
    type: number
    sql: ${TABLE}."DAILY_RATE" ;;
  }

  dimension: filename {
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension_group: original_cycle_start {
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
    sql: ${TABLE}."ORIGINAL_CYCLE_START";;
  }


  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: remaining_days {
    type: number
    sql: ${TABLE}."REMAINING_DAYS" ;;
  }

  dimension: total {
    type: number
    sql: ${TABLE}."TOTAL" ;;
  }

  dimension: type {
    type: string
    description: "Type of payment, first or final payment."
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}."UPDATED_AT";;
  }

  dimension: work_week_end {
    type: number
    sql: ${TABLE}."WORK_WEEK_END" ;;
  }

  dimension: work_week_start {
    type: number
    sql: ${TABLE}."WORK_WEEK_START" ;;
  }


  measure: count_distinct {
    type: count_distinct
    sql:  ${payment_id} ;;
    drill_fields: [payment_id]
  }
}
