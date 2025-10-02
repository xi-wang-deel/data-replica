view: rpt_product_pipeline_onboardings_forecast {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_onboardings_forecast
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_onboardings_forecast
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALESSANDRO_FOA' ;;
## Created date:11/11/24;;
## Updated date:09/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cs_onboarding_key {
    group_label: "Success Plan Dimensions"
    description: "Foreign Key to cs_onboarding"
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.cs_onboarding_key ;;
  }

  dimension: success_plan_id {
    group_label: "Success Plan Dimensions"
    description: "GS unique ID for the success plan object"
    type: string
    sql: ${TABLE}.success_plan_id ;;
  }

  dimension: success_plan_type {
    group_label: "Success Plan Dimensions"
    description: "Value selected for the Success Plan type"
    type: string
    sql: ${TABLE}.success_plan_type ;;
  }

  dimension: organization_id {
    group_label: "Organizations"
    type: number
    value_format_name: id
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: entity_id {
    group_label: "Organizations"
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
    type: string
    sql: ${TABLE}.entity_id ;;
  }

  dimension: success_plan_status {
    group_label: "Product Pipeline"
    description: "Value selected for the Success Plan status"
    type: string
    sql: ${TABLE}.success_plan_status ;;
  }

  dimension: coalesced_success_plan_country {
    group_label: "Product Pipeline"
    description: "Coalesce of salesforce location and gainsight country"
    type: string
    sql: ${TABLE}.coalesced_success_plan_country ;;
  }

  dimension: coalesced_country_code {
    group_label: "Product Pipeline"
    description: "Coalesce of salesforce location code and gainsight country code"
    type: string
    sql: ${TABLE}.coalesced_country_code ;;
  }

  dimension: coalesced_onboarding_quantity {
    group_label: "Product Pipeline"
    description: "Coalesce of gainsight first paycycle quantity, salesforce first paycycle quantity and salesforce total paycycle quantity"
    type: number
    sql: ${TABLE}.coalesced_onboarding_quantity ;;
  }

  dimension: activated_contracts_project_duration {
    group_label: "Product Pipeline"
    description: "Number of activated contracts within the duration of the success plan (by product):
* GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on the same month or before the month of Actual Go-Live Date (default to Current Expected Go-Live Date / OF Expected Go-Live Date) or Closed Date - whichever is greater.
* Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is between the first day of the month of Actual Go-Live Date or Closed Date - whichever is lesser - and the last day of the month of Actual Go-Live Date or Closed Date - whichever is greater."
    type: number
    sql: ${TABLE}.activated_contracts_project_duration ;;
  }

  dimension: num_gp_active_contracts {
    group_label: "Product Pipeline"
    description: "GP and EOR onboarding pipeline defined active payroll contracts at an organization/country grain"
    type: number
    sql: ${TABLE}.num_gp_active_contracts ;;
  }

  dimension: num_gp_active_contracts_parallel {
    group_label: "Product Pipeline"
    description: "GP and EOR onboarding pipeline defined active parallel payroll contracts at an organization/country grain"
    type: number
    sql: ${TABLE}.num_gp_active_contracts_parallel ;;
  }

  dimension: adjusted_quantity {
    group_label: "Product Pipeline"
    description: "Total number of new onboardings expected for the onboarding project as of current date"
    type: number
    sql: ${TABLE}.adjusted_quantity ;;
  }

  dimension: expected_mrr {
    group_label: "Product Pipeline"
    description: "expected monthly recurrent revenue"
    type: number
    sql: ${TABLE}.expected_mrr ;;
  }

  dimension: is_new_entity {
    group_label: "Product Pipeline"
    description: "Boolean of whether or not onboarding project is for a new entity"
    type: yesno
    sql: ${TABLE}.is_new_entity ;;
  }

  dimension_group: coalesced_go_live {
    group_label: "Product Pipeline"
    description: "Coalesce of gainsight actual go live date, gainsight current expected go live date and order form expected go live date"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.coalesced_go_live_date ;;
  }

  dimension: payroll_region {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.payroll_region ;;
    description: "Region the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_subregion {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.payroll_subregion ;;
    description: "Subregion the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_region_tier {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.payroll_region_tier ;;
    description: "Tier of the region, defined by Payroll Ops team"
  }




#}

##################
#----MEASURES----#
##################

#{

  measure: sum_adjusted_quantity {
    description: "Sum of adjusted onboarding quantity"
    type: sum
    sql: ${adjusted_quantity} ;;
  }

  measure: sum_gp_active_contracts {
    description: "Sum of number of gp active contracts"
    type: sum
    sql: ${num_gp_active_contracts} ;;
  }

  measure: sum_expected_mrr {
    description: "Sum of expected MRR"
    type: sum
    sql: ${expected_mrr} ;;
  }

  measure: count_new_entity {
    description: "Count of new entities"
    type: count
    filters: [is_new_entity: "yes"]
  }

  measure: count_null_employees_onboarded {
    type: sum
    sql: case when ${coalesced_onboarding_quantity} is null then 1 else 0 end ;;
  }

  measure: count_null_entity_id {
    type: sum
    sql: case when ${entity_id} is null then 1 else 0 end ;;
  }

  measure: count_null_go_live_date {
    type: sum
    sql: case when ${coalesced_go_live_date} is null then 1 else 0 end ;;
  }

  measure: count_null_country {
    type: sum
    sql: case when ${coalesced_success_plan_country} is null then 1 else 0 end ;;
  }

  measure: percent_null_employees_onboarded {
    type: average
    sql: case when ${coalesced_onboarding_quantity} is null then 1.0 else 0.0 end ;;
    value_format: "0.0%"
  }

  measure: percent_null_entity_id {
    type: average
    sql: case when ${entity_id} is null then 1.0 else 0.0 end ;;
    value_format: "0.0%"
  }

  measure: percent_null_go_live_date {
    type: average
    sql: case when ${coalesced_go_live_date} is null then 1.0 else 0.0 end ;;
    value_format: "0.0%"
  }

  measure: percent_null_country {
    type: average
    sql: case when ${coalesced_success_plan_country} is null then 1.0 else 0.0 end ;;
    value_format: "0.0%"
  }

#}

}
