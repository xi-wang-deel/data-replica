view: treasury_forecasts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.treasury_forecasts
    -- if prod -- analytics.dbt_treasury.treasury_forecasts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/25/24;;
## Updated date:01/25/24;;
## Description:'Table with TMS current Forecast';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [forecast_id, financial_account_id, forecast_type, forecast_date_date, amount]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: forecast_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.forecast_id ;;
    group_label: " IDs"
    description: "Unique identifier of TMS Forecast"
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}.financial_account_id ;;
    group_label: " IDs"
    description: "Unique identifier of each TMS financial account"
  }

  dimension: forecast_category_id {
    type: string
    sql: ${TABLE}.forecast_category_id ;;
    group_label: " IDs"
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

  dimension: currency_code {
    type: string
    sql: ${TABLE}.currency_code ;;
    description: ""
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    value_format_name: decimal_2
    description: "Shows the forecast amount for an account"
  }

  dimension: amount_usd {
    type: string
    sql: ${TABLE}.amount_usd ;;
    value_format_name: decimal_2
    description: ""
  }

  dimension: fx_rate {
    type: string
    sql: ${TABLE}.fx_rate ;;
    value_format_name: decimal_3
    description: ""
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
