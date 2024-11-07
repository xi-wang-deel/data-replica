view: fincrime_transaction_monitoring_withdrawals {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_transaction_monitoring_withdrawals
  -- if prod -- analytics.dbt_machine_learning.fincrime_transaction_monitoring_withdrawals
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:;;
## Updated date:;;
## Description:' '.;;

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

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}.beneficiary_name ;;
  }

  dimension: contractor_risk_score {
    type: number
    sql: ${TABLE}.contractor_risk_score ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}.country ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.created_at ;;
  }

  dimension: increase_rate_from_lifetime_median {
    type: number
    sql: ${TABLE}.increase_rate_from_lifetime_median ;;
  }

  dimension: increase_rate_from_monthly_median {
    type: number
    sql: ${TABLE}.increase_rate_from_monthly_median ;;
  }

  dimension: increase_rate_from_quarterly_median {
    type: number
    sql: ${TABLE}.increase_rate_from_quarterly_median ;;
  }

  dimension: increase_rate_from_weekly_median {
    type: number
    sql: ${TABLE}.increase_rate_from_weekly_median ;;
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}.legal_company_name ;;
  }

  dimension: name_matches {
    type: yesno
    sql: ${TABLE}.name_matches ;;
  }

  dimension: number_of_profiles_sharing_account_number {
    type: number
    sql: ${TABLE}.number_of_profiles_sharing_account_number ;;
  }

  dimension: number_of_profiles_sharing_beneficiary_name {
    type: number
    sql: ${TABLE}.number_of_profiles_sharing_beneficiary_name ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
  }

  dimension: profile_name {
    type: string
    sql: ${TABLE}.profile_name ;;
  }

  dimension_group: saved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.saved_at ;;
  }

  dimension: total_pair_count_last_30_days {
    type: number
    sql: ${TABLE}.total_pair_count_last_30_days ;;
  }

  dimension: total_pair_withdrawal_amount_usd_last_30_days {
    type: number
    sql: ${TABLE}.total_pair_withdrawal_amount_usd_last_30_days ;;
  }

  dimension: used_risky_method_first_time {
    type: yesno
    sql: ${TABLE}.used_risky_method_first_time ;;
  }

  dimension: withdrawal_amount_usd {
    type: number
    sql: ${TABLE}.withdrawal_amount_usd ;;
  }

  dimension: withdrawal_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.withdrawal_id ;;
  }

  dimension: withdrawer_profile_id {
    type: number
    sql: ${TABLE}.withdrawer_profile_id ;;
  }

   #}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
    drill_fields: [profile_name, legal_company_name, beneficiary_name, number_of_profiles_sharing_beneficiary_name]
  }
}
