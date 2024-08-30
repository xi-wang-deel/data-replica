include: "/looker/views/dbt_contracts/base/compensation_report.view.lkml"

view: +compensation_report {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:08/13/24;;
## Updated date:08/13/24;;
## Description:'Model provides detailed insights into salary trends over time. The report aims to offer a more accurate, standardized, and insightful view of compensation patterns across different job titles, industries, and demographic segments.';;

#}


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: seniority_level_group {
    type: string
    group_label: "Seniority fields"
    sql: case
            when ${seniority_level_clean} = 1 then '1 - Junior'
            when ${seniority_level_clean} = 2 then '2 - Mid'
            when ${seniority_level_clean} = 3 then '3 - Senior'
            when ${seniority_level_clean} in (4, 5) then '4 - Lead'
            when ${seniority_level_clean} in (6, 7, 8, 9) then '5 - Management'
            when ${seniority_level_clean} = 10 then '6 - Executive'
          end ;;
    description: "Seniority levels grouped into categories to increase population in each group and assign name to each category."
  }

  dimension: worker_age {
    type: number
    group_label: "Contract fields"
    sql: datediff('year', ${worker_date_of_birth}, current_date) ;;
    description: "Worker age"
  }

  dimension: worker_age_bucket {
    type: string
    group_label: "Contract fields"
    sql: case
            when ${worker_age} between 16 and 24 then '16 - 24'
            when ${worker_age} between 25 and 34 then '25 - 34'
            when ${worker_age} between 35 and 44 then '35 - 44'
            when ${worker_age} between 45 and 54 then '45 - 54'
            when ${worker_age} between 55 and 64 then '55 - 64'
            when ${worker_age} between 65 and 80 then '65 - 80'
          end ;;
    description: "Worker age bucket"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_active_contracts_now {
    type: count_distinct
    label: "Count contracts - now"
    sql: ${unique_key} ;;
    drill_fields: [detail*]
    filters: [date: "yesterday"]
    description: "Count active contracts on the last available date (yesterday)."
  }

  measure: count_active_contracts_last_year {
    type: count_distinct
    label: "Count contracts - last year"
    sql: ${unique_key} ;;
    drill_fields: [detail*]
    filters: [date: "365 days ago for 1 day"]
    description: "Count active contracts on the corresponding day last year."
  }

  measure: count_active_contracts {
    type: count_distinct
    label: "Count active contracts"
    sql: ${unique_key} ;;
    drill_fields: [detail*]
    description: "Count active contracts - please use date dimension to break down the data."
  }

# ANNUALIZED EARNINGS

# Annualized earnings - YoY change average

  measure: avg_annualized_earnings_usd_now {
    type: average
    label: "Average - now"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    filters: [date: "yesterday"]
    description: "Average annualized earnings in USD on the last available date (yesterday)."
  }

  measure: avg_annualized_earnings_usd_last_year {
    type: average
    label: "Average - last year"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    filters: [date: "365 days ago for 1 day"]
    description: "Average annualized earnings in USD on the corresponding day last year."
  }

  measure: pct_yoy_change_average_annualized_earnings_usd {
    type: number
    label: "% YoY change (now-last_year)"
    group_label: "Annualized Earnings [USD]"
    sql: (${avg_annualized_earnings_usd_now} - ${avg_annualized_earnings_usd_last_year}) / ${avg_annualized_earnings_usd_last_year};;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Year over year percentage change of average annualized earnings in USD between now and corresponding day last year."
  }

# Annualized earnings - YoY change median

  measure: median_annualized_earnings_usd_now {
    type: average
    label: "Average - now"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    filters: [date: "yesterday"]
    description: "Average annualized earnings in USD on the last available date (yesterday)."
  }

  measure: median_annualized_earnings_usd_last_year {
    type: average
    label: "Average - last year"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    filters: [date: "365 days ago for 1 day"]
    description: "Average annualized earnings in USD on the corresponding day last year."
  }

  measure: pct_yoy_change_median_annualized_earnings_usd {
    type: number
    label: "% YoY change (now-last_year)"
    group_label: "Annualized Earnings [USD]"
    sql: (${median_annualized_earnings_usd_now} - ${median_annualized_earnings_usd_last_year}) / ${median_annualized_earnings_usd_last_year};;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Year over year percentage change of average annualized earnings in USD between now and corresponding day last year."
  }

# Annualized earnings - averages and percentiles

  measure: avg_annualized_earnings_usd {
    type: average
    label: "Average"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Average annualized earnings in USD - please use date dimension to break down the data."
  }

  measure: p10_annualized_earnings_usd {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "10th Percentile of Annualized Earnings [USD] - 10% of contracts had compensation lower than this value."
  }

  measure: p25_annualized_earnings_usd {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "25th Percentile of Annualized Earnings [USD] - 25% of contracts had compensation lower than this value."
  }

  measure: p50_annualized_earnings_usd {
    type: percentile
    percentile: 50
    label: "p50 (median)"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "MEdian - 50th Percentile of Annualized Earnings [USD] - 50% of contracts had compensation lower than this value."
  }

  measure: p75_annualized_earnings_usd {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "75th Percentile of Annualized Earnings [USD] - 75% of contracts had compensation lower than this value."
  }

  measure: p90_annualized_earnings_usd {
    type: percentile
    percentile: 90
    label: "p90"
    group_label: "Annualized Earnings [USD]"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "90th Percentile of Annualized Earnings [USD] - 90% of contracts had compensation lower than this value."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
