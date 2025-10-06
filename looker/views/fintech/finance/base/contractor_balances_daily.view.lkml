view: contractor_balances_daily {
  sql_table_name:
    -- if dev -- dev_analytics.finance.contractor_balances_daily
    -- if prod -- analytics.finance.contractor_balances_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date: 01/19/24;;
## Updated date: 13/06/24;;
## Description:'Mart table for tracking contractor balances daily. Each row is the contractors end of day balance';;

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

  dimension: contractor_balances_daily_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.contractor_balances_daily_id ;;
    description: "Unique key for model"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Contractor profile ID"
  }

  dimension: admin_link_to_profile {
    type: string
    sql: ${TABLE}.admin_link_to_profile ;;
    description: "Admin url link to contractor profile"
    link: {
      label: "Admin link to profile"
      url: "{{ admin_link_to_profile }}"
    }
  }

  dimension: count_balance_days_type {
    type: string
    sql: ${TABLE}.count_balance_days_type ;;
    description: "Classify the daily balance in negative 30+ days, negative 0-29 days, positive 30+ days, positive 0-29 day, and zero"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Transaction currency"
  }

  dimension: contract_contractor_type {
    type: string
    sql: ${TABLE}.contract_contractor_type ;;
    description: "Identifies if the contract has both profile and contract as IC"
  }

  dimension: balance_eod_usd {
    type: number
    sql: ${TABLE}.balance_eod_usd ;;
    value_format_name: currency_value_format
    description: "Contractor balance usd at the end of day"
  }

  dimension: balance_eod_lc {
    type: number
    sql: ${TABLE}.balance_eod_lc ;;
    value_format_name: currency_value_format
    description: "Contractor balance lc at the end of day"
  }

  dimension: count_positives_balance_days {
    type: number
    sql: ${TABLE}.count_positives_balance_days ;;
    description: "Number of days with positive balances from the first positive balance"
  }

  dimension: count_negative_balance_days {
    type: number
    sql: ${TABLE}.count_negative_balance_days ;;
    value_format_name: currency_value_format
    description: "Number of days with negative balances from the first negative balance"
  }

  dimension: is_deel_internal {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_deel_internal ;;
    description: "Boolean to flag if contractor_profile_id is internal [organization_name = 'Deel HQ']          "
  }

  dimension: is_last_day_month {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_last_day_month ;;
    description: "boolean, true if balance_date is last day of month"
  }

  dimension: has_currently_active_contract {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.has_currently_active_contract ;;
    description: "boolean, whether the contractor profile currently has an active contract"
  }

  dimension_group: balance {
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
    sql: ${TABLE}.balance_date ;;
    description: "Balance reference date"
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
