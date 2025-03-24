view: compensation_report {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_contracts_activity
   -- if prod -- analytics.core.fact_contracts_activity
   ;;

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
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    label: "Unique Key"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: contract_id {
    hidden: no
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID"
  }

  dimension: date {
    group_label: "Dates"
    label: "Observed date"
    type: date
    sql: ${TABLE}.date ;;
    description: "Any day from 2018 until current date"
  }

  dimension_group: date {
    group_label: "Dates"
    label: "Observed date"
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}.date ;;
    description: "Any day from 2018 until current date"
  }

  dimension: is_month_last_day_or_now {
    label: "Is Month Last Day or Now"
    group_label: "Dates"
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Flag to identify if the day of activity is the last day of the month or the current day"
  }

  dimension: eor_is_internal {
    label: "Eor Is Internal"
    type: yesno
    hidden:  yes
    sql: ${TABLE}.eor_is_internal ;;
    description: "Boolean flag to identify if contract is deel internal eor contract."
  }

  dimension: contract_type {
    label: "Contract Type"
    group_label: "Contract fields"
    type: string
    hidden: yes
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: contract_type_main {
    label: "Contract Type Main"
    group_label: "Contract fields"
    type: string
    hidden: yes
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD"
  }

  dimension: contract_type_group {
    label: "Contract Type Group"
    group_label: "Contract fields"
    type: string
    sql: ${TABLE}.contract_type_group ;;
    description: "Shows the type of contract. There are 4 main contract type groupings deel has;
1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
2. EOR: eor
3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
    C. CMOD: contractor_outside_deel
4. PEO: peo
5. CMOD: Contractors managed outside of Deel"
  }

  dimension: country {
    label: "Country"
    group_label: "Contract fields"
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "Contract country"
  }

  dimension: state {
    label: "State"
    group_label: "Contract fields"
    type: string
    sql: ${TABLE}.contract_state ;;
    description: "Country state (location) of the contract"
  }

  dimension_group: activated_at {
    group_label: "Dates"
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp where the contract becomes active (activation logic is different for each contract type)"
  }

  dimension_group: deactivated_at {
    group_label: "Dates"
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deactivated_at ;;
    description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
  }

  dimension: job_title_clean {
    label: "Job Title Clean"
    group_label: "Job title fields"
    type: string
    sql: ${TABLE}.job_title_clean ;;
    description: "Includes clean job title from the steps in salary insights pipeline. Null when job_title is null"
  }

  dimension: job_title_group {
    label: "Job Title Group"
    group_label: "Job title fields"
    type: string
    sql: ${TABLE}.job_title_clean_grouped ;;
    description: "Includes grouped job title from the steps in salary insights pipeline. Null in many cases          "
  }

  dimension: job_title_name {
    label: "Job Title Name"
    group_label: "Job title fields"
    type: string
    sql: ${TABLE}.job_title_name ;;
    description: "Includes job title name for each contract. Can be null as job title is not mandatory for all contract types"
  }

  dimension: seniority_level_clean {
    type: number
    group_label: "Seniority fields"
    sql: ${TABLE}.seniority_level_clean ;;
    description: "Includes the final seniority level to be used, which is either the one from dim_contracts table or the one extracted from job_title.
      In the cases where neither of this information is available, it is assumed to be '2' (mid seniority level)"
  }

  dimension: is_seniority_level_reliable {
    group_label: "Seniority fields"
    type: yesno
    sql: ${TABLE}.is_seniority_level_reliable ;;
    description: "False if no information about seniority level available and the value becomes '2' (mid seniority level), True otherwise."
  }

  dimension: compensation_currency {
    group_label: "Compensation fields"
    type: string
    sql: ${TABLE}.compensation_currency ;;
    description: "Currency chosen by the contract in the term of employment to receive the money"
  }

  dimension: annualized_compensation_estimated {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_compensation_estimated ;;
    description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: annualized_compensation_estimated_usd {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_compensation_estimated_usd ;;
    description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: annualized_earnings {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_earnings ;;
    description: "It is the annualized amount, in local currency, for the contract's earnings based in the paid invoices
for the last three months from the last paid invoice.        "
  }

  dimension: annualized_earnings_usd {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_earnings_usd ;;
    description: "It is the annualized amount, in USD, for the contract's earnings based in the paid invoices
for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd)"
  }

  dimension: annualized_earnings_usd_365d_ago {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_earnings_usd_365d_ago ;;
    description: "The usd earnings  of a contract 365 days ago (if contracts was active then). Used to calculate earning growth over time."
  }

  dimension: annualized_earnings_365d_ago {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_earnings_365d_ago ;;
    description: "The earnings of a contract 365 days ago (if contracts was active then). Used to calculate earnings growth over time."
  }

  dimension: annualized_compensation_estimated_usd_365d_ago {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_compensation_estimated_usd_365d_ago ;;
    description: "The usd compensation of a contract 365 days ago (if contracts was active then). Used to calculate compensation growth over time."
  }

  dimension: annualized_compensation_estimated_365d_ago {
    group_label: "Compensation fields"
    type: number
    sql: ${TABLE}.annualized_compensation_estimated_365d_ago ;;
    description: "The compensation of a contract 365 days ago (if contracts was active then). Used to calculate compensation growth over time."
  }

  dimension: company_size_segment {
    label: "Company Size Segment"
    group_label: "Organization fields"
    type: string
    sql: ${TABLE}.company_size_segment ;;
    description: ""
  }

  dimension: industry {
    label: "Industry"
    group_label: "Organization fields"
    type: string
    sql: ${TABLE}.industry ;;
    description: "The industry the account's company is in"
  }

  dimension: organization_country_code {
    label: "Organization country code"
    group_label: "Organization fields"
    type: string
    sql: ${TABLE}.organization_country_code ;;
    description: "2 letter org country code"
  }

  dimension: worker_nationality {
    label: "Worker nationality"
    group_label: "Contract fields"
    type: string
    sql: ${TABLE}.worker_nationality ;;
    description: "Worker nationality"
  }

  dimension: worker_date_of_birth {
    label: "Worker date of birth"
    hidden:  yes
    group_label: "Contract fields"
    type: date
    sql: ${TABLE}.worker_date_of_birth ;;
    description: "Worker date of birth"
  }

  dimension: is_active_on_date {
    type: yesno
    group_label: "Contract fields"
    sql: ${TABLE}.is_active_on_date ;;
    description: "Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation."
  }

#}

}
