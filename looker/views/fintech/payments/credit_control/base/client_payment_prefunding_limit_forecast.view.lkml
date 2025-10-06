view: client_payment_prefunding_limit_forecast {
  sql_table_name: 
   -- if dev -- dev_analytics.rpt_payments.rpt_client_payment_prefunding_limit_forecast_pivoted
   -- if prod -- analytics.rpt_payments.rpt_client_payment_prefunding_limit_forecast_pivoted
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:08/12/25;;
## Updated date:08/12/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.org_id ;;
    description: "Organization the forecasting is being done for"
  }

  dimension: forecasted_month {
    type: date
    sql: ${TABLE}.forecasted_month ;;
    description: "Month the forecasting is being done for"
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Name of the organization"
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}.admin_dash_link ;;
    description: "Admin link for the organization the forecasting is being done for"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Product the forecast is for: IC, PEO, EOR, GP, MILESTONES (ic, milestone based contracts)"
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Forecasted amount in USD"
  }

  dimension: contract_count {
    type: number
    sql: ${TABLE}.contract_count ;;
    description: "Count of contracts for that specific product"
  }

#}

}