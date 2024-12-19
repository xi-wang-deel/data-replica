view: fact_workers_monthly_activity {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_employees.fact_workers_monthly_activity
   -- if prod -- people_analytics.dbt_employees.fact_workers_monthly_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:12/17/24;;
## Updated date:12/17/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

# ----- Sets of fields for drilling ------
  set: department_detail {
    fields: [
      department_tier_2,
      department_tier_3,
      department_tier_4,
      department_tier_5,
      department_tier_6
    ]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    hidden: yes
    description: "The unique key of the model. It's comprised by the following fields: base_month, legal_entity_name, 
    contract_type_main, contract_country_code, nationality, is_manager, department_top_level, business_control, 
    parent_department, department, department_tier_2, department_tier_3, department_tier_4, department_tier_5, 
    department_tier_6, acquired_org"
  }

  dimension: base_month {
    type: date
    allow_fill: no
    sql: ${TABLE}.base_month ;;
    html:{{ rendered_value | date: "%b %Y" }};;
    description: "The month being evaluated"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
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

  dimension: contract_country_code {
    type: string
    sql: ${TABLE}.contract_country_code ;;
    description: "The contract country code"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "The contract country"
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}.nationality ;;
    description: "The nationality of the worker"
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "Boolean showing if the worker is a manager"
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
    description: "The worker department"
    drill_fields: [department_detail*]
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

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to
    "
  }

  dimension: total_monthly_compensation_estimated_usd {
    type: number
    sql: ${TABLE}.total_monthly_compensation_estimated_usd ;;
    description: "The estimated total compensation, in USD, of a given month"
  }

  dimension: total_on_target_bonus_monthly_usd {
    type: number
    sql: ${TABLE}.total_on_target_bonus_monthly_usd ;;
    description: "The total on target bonus amount, in USD, of a given month"
  }

  dimension: total_on_target_commission_monthly_usd {
    type: number
    sql: ${TABLE}.total_on_target_commission_monthly_usd ;;
    description: "The total on target commission amount, in USD, of a given month"
  }

  dimension: total_ote_usd {
    type: number
    sql: ${TABLE}.total_ote_usd ;;
    description: "The total OTE (On Target Earnings), in USD, of a given month"
  }

  dimension: total_benefits_plan_cost_usd {
    type: number
    sql: ${TABLE}.total_benefits_plan_cost_usd ;;
    description: "The total benefits plan costs, in USD, of a given a month. The total benefit costs is related to the worker's country, and it is a fixed amount, not proportional to their salary"
  }

  dimension: total_worker_cost_usd_estimated {
    type: number
    sql: ${TABLE}.total_worker_cost_usd_estimated ;;
    description: "The total estimated worker cost, in USD, of a given month. The Worker Cost is the sum of OTE * FLC (fully loaded cost) multiplier + benefits plan cost"
  }

  dimension: total_active_workers {
    type: number
    sql: ${TABLE}.total_active_workers ;;
    description: "The total of workers that were active on the first day of a given month"
  }

  dimension: total_hired_workers {
    type: number
    sql: ${TABLE}.total_hired_workers ;;
    description: "The total of workers that were hired throughout a given month"
  }

  dimension: total_terminated_workers {
    type: number
    sql: ${TABLE}.total_terminated_workers ;;
    description: "The total of workers that were terminated throughout a given month"
  }

  dimension: total_whole_month_workers {
    type: number
    sql: ${TABLE}.total_whole_month_workers ;;
    description: "The total of workers that were active throught the first and last day of a given month"
  }

  dimension: total_changed_job_titles {
    type: number
    sql: ${TABLE}.total_changed_job_titles ;;
    description: "The total occurrences of a job title changed throughout a given month"
  }

  dimension: total_key_hires {
    type: number
    sql: ${TABLE}.total_key_hires ;;
    description: "The total key hires on a given month. A key hire would be a worker that has some of these words in their job title: president, director or head"
  }


  dimension: job_title {
    type: number
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

#}



}
