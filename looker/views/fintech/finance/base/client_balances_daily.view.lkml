view: client_balances_daily {
  sql_table_name:
    -- if dev -- dev_analytics.finance.client_balances_daily
    -- if prod -- analytics.finance.client_balances_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARIIA_KHAFIZOVA' ;;
## Created date:10/01/25;;
## Updated date:10/01/25;;
## Description:'Mart table for tracking client balances daily. Each row is the client end of day balance in certain currency';;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: client_balances_daily_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.client_balances_daily_id ;;
    description: "Unique key for model"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ID of an organization; a higher level entity above Salesforce account"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the lc balance"
  }

  dimension: general_funds_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.general_funds_usd ;;
    value_format_name: currency_value_format
    description: "General funds balance in USD of an organization
Includes all client balance transaction types except: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT"
  }

  dimension: general_funds_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.general_funds_lc ;;
    value_format_name: currency_value_format
    description: "General funds balance of an organization for a specific currency
Includes all transaction types except: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT"
  }

  dimension: eor_early_invoicing_funds_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.eor_early_invoicing_funds_usd ;;
    value_format_name: currency_value_format
    description: "EOR early invoicing funds balance in USD of an organization
Includes transaction types: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT"
  }

  dimension: eor_early_invoicing_funds_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.eor_early_invoicing_funds_lc ;;
    value_format_name: currency_value_format
    description: "EOR early invoicing funds balance of an organization for a specific currency; Includes transaction types: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT"
  }

  dimension: prepaid_billing_credits_balance_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.prepaid_billing_credits_balance_usd ;;
    value_format_name: currency_value_format
    description: "Prepaid billing credits balance of an organization, USD"
  }

  dimension: deel_granted_credits_balance_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.deel_granted_credits_balance_usd ;;
    value_format_name: currency_value_format
    description: "Deel granted credits balance of an organization, USD"
  }

  dimension: is_last_day_month {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_last_day_month ;;
    description: "Boolean, true if balance_date is last day of month"
  }

  dimension: has_negative_balance {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.has_negative_balance ;;
    description: "Boolean, true if at least one of organization's balances is negative for the day"
  }

  dimension_group: balance {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.balance_date ;;
    description: "Balance reference date"
  }

  dimension_group: loaded {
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
    sql: ${TABLE}.loaded_at ;;
    description: "Loaded_at timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
  }

#}

}
