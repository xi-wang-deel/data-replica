view: rpt_treasury_liquidity {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_treasury.rpt_treasury_liquidity
   -- if prod -- analytics.rpt_treasury.rpt_treasury_liquidity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:02/05/25;;
## Updated date:02/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: surrogate_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.surrogate_key ;;
    description: "Primary key of the model. Surrogate of unique_key and report_type."
  }

  dimension: entity_name {
    type: string
    sql: ${TABLE}.entity_name ;;
    description: "Entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Boolean indicating if the date is the last day of month or the last date we have for this month."
  }

  dimension: is_assets {
    type: yesno
    sql: ${TABLE}.is_assets ;;
    description: "Boolean indicating if the entity_name is an asset."
  }

  dimension: is_liabilities {
    type: yesno
    sql: ${TABLE}.is_liabilities ;;
    description: "Boolean indicating if the entity_name is a liability."
  }

  dimension: is_liquidity_equation {
    type: yesno
    sql: ${TABLE}.is_liquidity_equation ;;
    description: "true if the entity_name is assets or liabilities."
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Amount for this given entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
  }

  dimension: amount_with_sign_usd {
    type: number
    sql: ${TABLE}.amount_with_sign_usd ;;
    description: "Amount for this given entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
  }

  dimension: amount_eod_fx_usd {
    type: number
    sql: ${TABLE}.amount_eod_fx_usd ;;
    description: "Amount for this given entity name using eod fx. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
  }

  dimension: amount_eod_fx_with_sign_usd {
    type: number
    sql: ${TABLE}.amount_eod_fx_with_sign_usd ;;
    description: "Amount for this given entity with fx sign using eod fx. More details about each entity can be found in the documentation of rpt_treasury_liquidity."
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.report_type ;;
    group_label: "Snapshot"
    description: "Indicates if the data is coming from snapshot or live."
  }

  dimension: month {
    type: string
    sql: date_trunc('month', ${TABLE}.date) ;;
    description: "Month of the reporting. Format YYYY-MM-DD."
  }

  dimension_group: date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: "Date of the reporting"
  }

  dimension_group: saved {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.saved_at ;;
    group_label: "Snapshot"
    description: "Date of the reporting"
  }

#}

}
