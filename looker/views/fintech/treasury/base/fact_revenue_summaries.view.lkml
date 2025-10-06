view: fact_revenue_summaries {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.fact_revenue_summaries
   -- if prod -- analytics.treasury.fact_revenue_summaries
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'VISHAL_GANDHI' ;;
## Created date:07/23/25;;
## Updated date:07/23/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: revenue_summary_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.revenue_summary_id ;;
    description: "Revnue Summary ID"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "external invoice provider"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the Pool or Account"
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
    description: "Pool ID or Account Number"
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: "Name of the Pool or Account"
  }

  dimension: participant_interest_daily {
    type: number
    sql: ${TABLE}.participant_interest_daily ;;
    description: "participants daily interest"
  }

  dimension: interest_daily {
    type: number
    sql: ${TABLE}.interest_daily ;;
    description: "Interest earned by the pool for the day"
  }

  dimension: benefit_period_to_date {
    type: number
    sql: ${TABLE}.benefit_period_to_date ;;
    description: "Cumulative net benefit of the pool"
  }

  dimension: participant_interest_period_to_date {
    type: number
    sql: ${TABLE}.participant_interest_period_to_date ;;
    description: "Cumulative participant interest to date"
  }

  dimension: interest_period_to_date {
    type: number
    sql: ${TABLE}.interest_period_to_date ;;
    description: "Cumulative interest earned by the pool"
  }

  dimension: adjusted_balance {
    type: number
    sql: ${TABLE}.adjusted_balance ;;
    description: "Adjusted pool balance"
  }

  dimension: benefit_daily {
    type: number
    sql: ${TABLE}.benefit_daily ;;
    description: "Pool’s net benefit for the day"
  }

  dimension: balance {
    type: number
    sql: ${TABLE}.balance ;;
    description: "Current pool balance"
  }

  dimension_group: revenue {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      day_of_month
    ]
    sql: ${TABLE}.revenue_date ;;
    description: "Date for the revenue summary"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    description: "record created_at"
  }

  dimension_group: updated {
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
    sql: ${TABLE}.updated_at ;;
    description: "record updated at"
  }

  dimension: revenue_day {
    type: number
    group_label: "Custom Dimensions"
    description: "EXTRACT(day FROM ${revenue_date})"
    sql: EXTRACT(day FROM ${revenue_date});;
  }

#}

}
