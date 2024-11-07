view: fincrime_transaction_monitoring_payments {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_transaction_monitoring_payments
  -- if prod -- analytics.dbt_machine_learning.fincrime_transaction_monitoring_payments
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

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
  }

  dimension: client_id {
    type: number
    sql: ${TABLE}.client_id ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}.company_size_segment ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}.contractor_id ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.created_at ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}.cs_customer_tier ;;
  }

  dimension: increase_rate_from_company_size_median {
    type: number
    sql: ${TABLE}.increase_rate_from_company_size_median ;;
  }

  dimension: increase_rate_from_company_tier_median {
    type: number
    sql: ${TABLE}.increase_rate_from_company_tier_median ;;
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

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
  }

  dimension_group: saved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.saved_at ;;
  }

  dimension: total_invoice_amount_usd_last_30_days {
    type: number
    sql: ${TABLE}.total_invoice_amount_usd_last_30_days ;;
  }

  dimension: total_pair_amount_usd_last_30_days {
    type: number
    sql: ${TABLE}.total_pair_amount_usd_last_30_days ;;
  }

  dimension: total_pair_count_last_30_days {
    type: number
    sql: ${TABLE}.total_pair_count_last_30_days ;;
  }

  dimension: transaction_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.transaction_id ;;
  }


#}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
  }
}
