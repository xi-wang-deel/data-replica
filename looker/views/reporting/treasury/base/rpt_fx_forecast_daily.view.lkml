view: rpt_fx_forecast_daily {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_treasury.rpt_fx_forecast_daily
   -- if prod -- analytics.rpt_treasury.rpt_fx_forecast_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK. Surrogate of date and currency."
  }

  dimension_group: forecast {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.date ;;
    description: "Date of the forecast."
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency connecting forecast and different data present in this table."
  }

  dimension: cash_pooling_list_financial_account_id {
    type: string
    sql: ${TABLE}.cash_pooling_list_financial_account_id ;;
    description: "List of cash pooling financial account id for this currency."
  }

  dimension: cash_pooling_list_account_name {
    type: string
    sql: ${TABLE}.cash_pooling_list_account_name ;;
    description: "List of cash pooling account name for this currency."
  }

#}

}
