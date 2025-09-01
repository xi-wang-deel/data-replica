view: fact_deel_it_monthly_service_uptake_cohorts {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_monthly_service_uptake_cohorts
   -- if prod -- analytics.deel_it.fact_deel_it_monthly_service_uptake_cohorts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALESSANDRO_BROGGIO' ;;
## Created date:12/19/24;;
## Updated date:12/19/24;;
## Description:'This fact table provides comprehensive monthly service uptake analysis with cohort tracking capabilities. It combines organization activation dates (cohorts) with monthly service usage metrics to enable analysis of how service adoption evolves over time since organizations first became active. The model tracks total active organizations, service usage counts, and averages per month, while maintaining cohort context for retention and growth analysis.';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: unique_key {
    type: string
    label: "Unique Key"
    group_label: "IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key uniquely identifying each monthly cohort record"
    hidden: yes
    primary_key: yes
  }

  dimension: date_month {
    type: string
    label: "Date Month"
    group_label: "Time"
    sql: ${TABLE}.date_month ;;
    description: "The month for which the service uptake metrics are calculated"
  }

  dimension: cohort_month {
    type: string
    label: "Cohort Month"
    group_label: "Time"
    sql: ${TABLE}.cohort_month ;;
    description: "The month when organizations in this cohort first became active"
  }

  dimension: total_active_organizations {
    type: number
    label: "Total Active Organizations"
    group_label: "Metrics"
    sql: ${TABLE}.total_active_organizations ;;
    description: "The total count of unique organizations that were active during the specified month"
  }

  dimension: total_services_used_current_month {
    type: number
    label: "Total Services Used Current Month"
    group_label: "Metrics"
    sql: ${TABLE}.total_services_used_current_month ;;
    description: "The sum of all services used across all organizations during the specified month"
  }

  dimension: avg_services_per_org_current_month {
    type: number
    label: "Average Services Per Org Current Month"
    group_label: "Metrics"
    sql: ${TABLE}.avg_services_per_org_current_month ;;
    description: "The average number of services used per organization during the specified month"
  }

  dimension: months_since_cohort_start {
    type: number
    label: "Months Since Cohort Start"
    group_label: "Cohort Analysis"
    sql: ${TABLE}.months_since_cohort_start ;;
    description: "The number of months that have passed since the cohort_month"
  }

  dimension_group: date_month_time {
    type: time
    label: "Date Month"
    group_label: "Time"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_month ;;
    description: "The month for which the service uptake metrics are calculated"
  }

  dimension_group: cohort_month_time {
    type: time
    label: "Cohort Month"
    group_label: "Time"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cohort_month ;;
    description: "The month when organizations in this cohort first became active"
  }

#}

##################
#---MEASURES---#
##################

#{
  measure: count {
    type: count
    description: "Count of monthly cohort records"
  }

  measure: total_organizations {
    type: sum
    sql: ${total_active_organizations} ;;
    description: "Total active organizations across all months and cohorts"
  }

  measure: total_services_used {
    type: sum
    sql: ${total_services_used_current_month} ;;
    description: "Total services used across all months and cohorts"
  }

  measure: avg_services_per_org {
    type: average
    sql: ${avg_services_per_org_current_month} ;;
    description: "Average services per organization across all months and cohorts"
  }

  measure: avg_organizations_per_month {
    type: average
    sql: ${total_active_organizations} ;;
    description: "Average number of active organizations per month"
  }

  measure: avg_services_per_month {
    type: average
    sql: ${total_services_used_current_month} ;;
    description: "Average number of services used per month"
  }

  measure: cohort_retention_rate {
    type: number
    sql: ${total_active_organizations} / lag(${total_active_organizations}) over (partition by ${cohort_month} order by ${date_month}) ;;
    description: "Retention rate of organizations from previous month within the same cohort"
    value_format_name: percent_2
  }

  measure: service_adoption_rate {
    type: number
    sql: ${avg_services_per_org_current_month} / lag(${avg_services_per_org_current_month}) over (partition by ${cohort_month} order by ${date_month}) ;;
    description: "Rate of change in average services per organization from previous month"
    value_format_name: percent_2
  }

  measure: total_services_growth_rate {
    type: number
    sql: ${total_services_used_current_month} / lag(${total_services_used_current_month}) over (partition by ${cohort_month} order by ${date_month}) ;;
    description: "Rate of change in total services used from previous month within the same cohort"
    value_format_name: percent_2
  }

  measure: avg_services_per_org_growth_rate {
    type: number
    sql: ${avg_services_per_org_current_month} / lag(${avg_services_per_org_current_month}) over (partition by ${cohort_month} order by ${date_month}) ;;
    description: "Rate of change in average services per organization from previous month within the same cohort"
    value_format_name: percent_2
  }

#}

##################
#---FILTERS---#
##################

#{
  filter: is_current_cohort {
    type: yesno
    sql: ${cohort_month} = date_trunc('month', current_date()) ;;
    description: "Filter for organizations that became active in the current month"
  }

  filter: is_recent_cohort {
    type: yesno
    sql: ${cohort_month} >= dateadd('month', -6, current_date()) ;;
    description: "Filter for organizations that became active in the last 6 months"
  }

  filter: is_established_cohort {
    type: yesno
    sql: ${months_since_cohort_start} >= 12 ;;
    description: "Filter for organizations that have been active for 12+ months"
  }

  filter: has_high_service_uptake {
    type: yesno
    sql: ${avg_services_per_org_current_month} >= 3 ;;
    description: "Filter for months with high service adoption (3+ services per org)"
  }

  filter: is_core_period {
    type: yesno
    sql: ${months_since_cohort_start} between 1 and 6 ;;
    description: "Filter for the core growth period (months 1-6 after activation)"
  }

#}

}
