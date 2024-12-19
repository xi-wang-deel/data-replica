view: fact_workers_daily_activity {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_employees.fact_workers_daily_activity
   -- if prod -- people_analytics.dbt_employees.fact_workers_daily_activity
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:12/18/24;;
## Updated date:12/18/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: base_date {
    type: date
    sql: ${TABLE}.base_date ;;
    description: ""
  }

  dimension: base_month {
    type: date
    sql: ${TABLE}.base_month ;;
    description: ""
  }

  dimension: base_quarter {
    type: date
    sql: ${TABLE}.base_quarter ;;
    description: ""
  }

  dimension: base_year {
    type: date
    sql: ${TABLE}.base_year ;;
    description: ""
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: ""
  }

  dimension: deel_workers_hris_id {
    type: string
    sql: ${TABLE}.deel_workers_hris_id ;;
    description: ""
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Reference to the contract"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "The id of the contract"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: hr_business_partner {
    type: string
    sql: ${TABLE}.hr_business_partner ;;
    description: "The HR Business Partner (HRBP) assigned to the worker"
  }

  dimension: dept_head {
    type: string
    sql: ${TABLE}.dept_head ;;
    description: ""
  }

  dimension: base_annual_compensation {
    type: string
    sql: ${TABLE}.base_annual_compensation ;;
    description: "The base pay amount standardized as an annual payment"
  }

  dimension: monthly_compensation_estimated_usd {
    type: string
    sql: ${TABLE}.monthly_compensation_estimated_usd ;;
    description: ""
  }

  dimension: on_target_bonus_monthly_usd {
    type: string
    sql: ${TABLE}.on_target_bonus_monthly_usd ;;
    description: ""
  }

  dimension: on_target_commission_monthly_usd {
    type: string
    sql: ${TABLE}.on_target_commission_monthly_usd ;;
    description: ""
  }

  dimension: contract_country_code {
    type: string
    sql: ${TABLE}.contract_country_code ;;
    description: "The contract country code"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "The contract country
          "
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}.nationality ;;
    description: "The nationality of the worker"
  }

  dimension: et_compensation_rate {
    type: string
    sql: ${TABLE}.et_compensation_rate ;;
    description: "The compensation rate (gross value) in contract payment currency"
  }

  dimension: et_annualized_compensation_estimated {
    type: string
    sql: ${TABLE}.et_annualized_compensation_estimated ;;
    description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: et_compensation_rate_usd {
    type: string
    sql: ${TABLE}.et_compensation_rate_usd ;;
    description: "The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)"
  }

  dimension: et_annualized_compensation_estimated_usd {
    type: string
    sql: ${TABLE}.et_annualized_compensation_estimated_usd ;;
    description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: target_annual_bonus {
    type: number
    sql: ${TABLE}.target_annual_bonus ;;
    description: "The normalized annual amount for a variable compensation
 "
  }

  dimension: on_target_commission {
    type: number
    sql: ${TABLE}.on_target_commission ;;
    description: "The amount paid for the commission"
  }

  dimension: start_date {
    type: date
    sql: ${TABLE}.start_date ;;
    description: "Start date of the person linked to the hris profile"
  }

  dimension: contract_start_date {
    type: date
    sql: ${TABLE}.contract_start_date ;;
    description: ""
  }

  dimension: completion_date {
    type: date
    sql: ${TABLE}.completion_date ;;
    description: "Date when the employment finishes"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: ""
  }

  dimension: business_control {
    type: string
    sql: ${TABLE}.business_control ;;
    description: "Auxiliary temporary field to transitioning from one department to two departments"
  }

  dimension: parent_department {
    type: string
    sql: ${TABLE}.parent_department ;;
    description: "Name of the Parent Deparment"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department
       "
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "In what Finance Department the worker belongs to"
  }

  dimension: department_tier_2 {
    type: string
    sql: ${TABLE}.department_tier_2 ;;
    description: "The second department in the department route hierarchy"
  }

  dimension: department_tier_3 {
    type: string
    sql: ${TABLE}.department_tier_3 ;;
    description: "The third department in the department route hierarchy"
  }

  dimension: department_tier_4 {
    type: string
    sql: ${TABLE}.department_tier_4 ;;
    description: "The fourth department in the department route hierarchy"
  }

  dimension: department_tier_5 {
    type: string
    sql: ${TABLE}.department_tier_5 ;;
    description: "The fifth department in the department route hierarchy"
  }

  dimension: department_tier_6 {
    type: string
    sql: ${TABLE}.department_tier_6 ;;
    description: "The sixth department in the department route hierarchy"
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "Boolean showing if the worker is a manager"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

  dimension: termination_end_date {
    type: date
    sql: ${TABLE}.termination_end_date ;;
    description: "Actual end date associated with the termination object for the contract"
  }

  dimension: et_effective_from {
    type: date
    sql: ${TABLE}.et_effective_from ;;
    description: "The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts"
  }

  dimension: et_effective_to {
    type: date
    sql: ${TABLE}.et_effective_to ;;
    description: "The date in where the employment term/work statement/amendment stops being valid"
  }

  dimension: is_future_contract {
    type: yesno
    sql: ${TABLE}.is_future_contract ;;
    description: "Boolean to indicate if the contract start date is in a future date"
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to
      "
  }

  dimension: is_first_amendment {
    type: yesno
    sql: ${TABLE}.is_first_amendment ;;
    description: ""
  }

  dimension: was_terminated_this_month {
    type: yesno
    sql: ${TABLE}.was_terminated_this_month ;;
    description: ""
  }

  dimension: was_terminated_this_quarter {
    type: yesno
    sql: ${TABLE}.was_terminated_this_quarter ;;
    description: ""
  }

  dimension: was_terminated_this_year {
    type: yesno
    sql: ${TABLE}.was_terminated_this_year ;;
    description: ""
  }

  dimension: was_hired_this_month {
    type: yesno
    sql: ${TABLE}.was_hired_this_month ;;
    description: ""
  }

  dimension: was_hired_this_quarter {
    type: yesno
    sql: ${TABLE}.was_hired_this_quarter ;;
    description: ""
  }

  dimension: was_hired_this_year {
    type: yesno
    sql: ${TABLE}.was_hired_this_year ;;
    description: ""
  }

  dimension: was_hired_this_day {
    type: yesno
    sql: ${TABLE}.was_hired_this_day ;;
    description: ""
  }

  dimension: was_terminated_this_day {
    type: yesno
    sql: ${TABLE}.was_terminated_this_day ;;
    description: ""
  }

  dimension: was_active_last_day_of_month {
    type: yesno
    sql: ${TABLE}.was_active_last_day_of_month ;;
    description: ""
  }

  dimension: was_active_last_day_of_quarter {
    type: yesno
    sql: ${TABLE}.was_active_last_day_of_quarter ;;
    description: ""
  }

  dimension: was_active_last_day_of_year {
    type: yesno
    sql: ${TABLE}.was_active_last_day_of_year ;;
    description: ""
  }

  dimension: was_active_first_day_of_month {
    type: yesno
    sql: ${TABLE}.was_active_first_day_of_month ;;
    description: ""
  }

  dimension: was_active_first_day_of_quarter {
    type: yesno
    sql: ${TABLE}.was_active_first_day_of_quarter ;;
    description: ""
  }

  dimension: was_active_first_day_of_year {
    type: yesno
    sql: ${TABLE}.was_active_first_day_of_year ;;
    description: ""
  }

  dimension: was_active_whole_month {
    type: yesno
    sql: ${TABLE}.was_active_whole_month ;;
    description: ""
  }

  dimension: was_active_whole_quarter {
    type: yesno
    sql: ${TABLE}.was_active_whole_quarter ;;
    description: ""
  }

  dimension: was_active_whole_year {
    type: yesno
    sql: ${TABLE}.was_active_whole_year ;;
    description: ""
  }

  dimension: was_job_title_changed_this_day {
    type: yesno
    sql: ${TABLE}.was_job_title_changed_this_day ;;
    description: ""
  }

  dimension: was_job_title_changed_this_month {
    type: yesno
    sql: ${TABLE}.was_job_title_changed_this_month ;;
    description: ""
  }

  dimension: was_job_title_changed_this_quarter {
    type: yesno
    sql: ${TABLE}.was_job_title_changed_this_quarter ;;
    description: ""
  }

  dimension: was_job_title_changed_this_year {
    type: yesno
    sql: ${TABLE}.was_job_title_changed_this_year ;;
    description: ""
  }

  dimension: is_key_hire {
    type: yesno
    sql: ${TABLE}.is_key_hire ;;
    description: ""
  }

  dimension: ote_usd {
    type: string
    sql: ${TABLE}.ote_usd ;;
    description: ""
  }

  dimension: flc_multiplier {
    type: string
    sql: ${TABLE}.flc_multiplier ;;
    description: ""
  }

  dimension: monthly_benefits_plan_cost_usd {
    type: number
    sql: ${TABLE}.monthly_benefits_plan_cost_usd ;;
    description: ""
  }

  dimension: worker_cost_usd_estimated {
    type: string
    sql: ${TABLE}.worker_cost_usd_estimated ;;
    description: ""
  }

  dimension: is_last_row {
    type: yesno
    sql: ${TABLE}.is_last_row ;;
    description: ""
  }

  dimension: is_amendment_extrapolated {
    type: yesno
    sql: ${TABLE}.is_amendment_extrapolated ;;
    description: ""
  }

#}

}
