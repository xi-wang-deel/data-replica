view: treasury_forecast_facts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.treasury_forecast_facts
    -- if prod -- analytics.dbt_treasury.treasury_forecast_facts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/25/24;;
## Updated date:01/25/24;;
## Description:'Table with Historical TMS Forecasts';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [forecast_fact_id, financial_account_id, forecast_type, forecast_date_date, amount
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: forecast_fact_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.forecast_fact_id ;;
    group_label: " IDs"
    description: "Unique identifier of each TMS Forecast"
  }

  dimension: financial_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: forecast_category_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.forecast_category_id ;;
    description: "Unique identifier of each TMS Forecast Category"
  }

  dimension: forecast_type {
    type: string
    sql: ${TABLE}.forecast_type ;;
    description: "Describes the forecast type:
            1.EOR-Employer-Costs
            2.EOR-Gross-Salary
            3.EOR-Invoices
            4.IC-Invoices
            5.IC-Withdrawal
            6.IC-Withdrawal-Platform
            7.TMS-Account"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    value_format_name: decimal_2
    description: "Shows the forecast amount for an account"
  }

  dimension_group: forecast_date {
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
    sql: ${TABLE}.forecast_date ;;
    description: "Shows the forecast date"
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for financial account creation"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
