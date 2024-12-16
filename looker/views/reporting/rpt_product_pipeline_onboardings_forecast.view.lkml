view: rpt_product_pipeline_onboardings_forecast {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_onboardings_forecast
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_onboardings_forecast
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'DANIEL_KO' ;;
## Created date:11/11/24;;
## Updated date:11/11/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      success_plan_id,
      organization_id,
      obm,
      product,
      success_plan_name,
      success_plan_status,
      actual_start_date,
      closed_date,
      initial_expected_go_live_date,
      current_expected_go_live_date
    ]
  }

  #}

  ##################
  #---DIMENSIONS---#
  ##################

  #{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier per row. Surrogate key from success plan id and product."
  }

  dimension: success_plan_id {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS unique ID for the success plan object"
  }

  dimension: sf_owner_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.sf_owner_id ;;
    description: "Identifier for a user (Deel employee) in Salesforce"
  }

  dimension: sf_account_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.sf_account_id ;;
    description: "Identifier for account of client in Salesforce"
  }

  dimension: gs_owner_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.gs_owner_id ;;
    description: "Identifier for the owner of the success plan, usually the OBM"
  }

  dimension: gs_manager_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.gs_manager_id ;;
    description: "Identifier for the manager of the success plan owner"
  }

  dimension: organization_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: sf_opportunity_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.sf_opportunity_id ;;
    description: "Salesforce id - used for mapping between sales opportunities and gainsight success plans"
  }

  dimension: success_plan_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_name ;;
    link: {
      label: "View Succes Plan in Gainsight"
      url: "{{ success_plan_url }}"
    }
    description: "Name of the success plan in Gainsight"
    drill_fields: [detail*]
  }

  dimension: success_plan_country {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_country ;;
    description: "Country of onboarding project for the success plan"
  }

  dimension: country_code {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code of onboarding project for the success plan"
  }

  dimension: success_plan_type {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Value selected for the Success Plan type          "
  }

  dimension: success_plan_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Value selected for the Success Plan status"
  }

  dimension: entity_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.entity_name ;;
    description: "Entity name"
  }

  dimension: obm_pulse {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.obm_pulse ;;
    description: "OBM's most recent Pulse on how the onboarding is progressing"
  }

  dimension: obm_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "Success plan owner email"
  }

  dimension: obm {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.owner_name ;;
    description: "Success plan owner name"
  }

  dimension: manager_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.manager_email ;;
    description: "Email of the manager of a success plan owner"
  }

  dimension: manager_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.manager_name ;;
    description: "Name of the manager of a success plan owner"
  }

  dimension: pim_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_email ;;
    description: "Payroll Implementation Manager email"
  }

  dimension: pim {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_name ;;
    description: "Payroll Implementation Manager name"
  }

  dimension: pim_manager_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_manager_email ;;
    description: "Email of the manager of the Payroll Implementation Manager"
  }

  dimension: pim_manager_name {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_manager_name ;;
    description: "Name of the manager of the Payroll Implementation Manager"
  }

  dimension: product {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.product ;;
    description: "Success plan product"
  }

  dimension: sales_expected_total_quantity {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Total expected sales quantity"
  }

  dimension: obm_expected_first_paycycle_quantity {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded ;;
    description: "Number of employees onboarded"
  }

  dimension: sales_price_cpq {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_price_cpq ;;
    description: "Sales price"
  }

  dimension: activated_contracts {
    group_label: "SP Contract Dimensions"
    type: number
    sql: ${TABLE}.activated_contracts ;;
    description: "Number of activated contracts within the success plan scope"
  }

  dimension: days_onboarding_completion {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_completion ;;
    description: "Number of days between the actual start date and closed date of a success plan"
  }

  dimension: onboarding_project_name {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_project_name ;;
    description: "The name of the onboarding project. It contains values such as “OB Proj-15020”."
  }

  dimension: start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.start_date ;;
    description: "The date that the success plan started"
  }

  dimension_group: actual_start {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.actual_start_date ;;
    description: "The actual date when the OBM or PIM completed the first task in the success plan"
  }

  dimension: due_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.due_date ;;
    description: "The due date of a success plan"
  }

  dimension: created_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.created_date ;;
    description: "Creation date of the success plan"
  }

  dimension: cancelled_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.cancelled_date ;;
    description: "Date that the success plan status was changed to Cancelled - this is created through an activity timeline triggered on the status change for a given SP. Please note we backfill some data using the closed_date, this is due to the cancellation event being created after Gainsight implementation."
  }

  dimension_group: closed {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.closed_date ;;
    description: "Date when success plan was closed"
  }

  dimension_group: current_expected_go_live {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.actual_go_live_date ;;
    description: "Actual go live date of success plan"
  }

  dimension_group: initial_expected_go_live {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.planned_go_live_date ;;
    description: "Planned go live date of success plan"
  }

  dimension: onboarding_journey {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_journey ;;
    description: "Name of the onboarding journey"
  }

  dimension: percent_complete {
    group_label: "Success Plan Dimensions"
    type: number
    value_format_name: percent_0
    sql: ${TABLE}.percent_complete ;;
    description: "Percentage of project completion"
  }

  dimension: sales_expected_first_pay_cycle_quantity {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "First pay-cycle expected sales quantity"
  }

  dimension: initial_mrr_sales {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.initial_mrr_sales ;;
    description: "Calculated field by product for the expected MRR from a sales perspective"
  }

  dimension: initial_mrr_obm {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.initial_mrr_obm ;;
    description: "Calculated field by product for the expected MRR from a OBM perspective"
  }

  dimension: realized_mrr {
    group_label: "SP Contract Dimensions"
    type: number
    sql: ${TABLE}.realized_mrr ;;
    description: "Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price."
  }

  dimension: is_high_potential_account {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_high_potential_account ;;
    description: "A High Potential Account is an account that has been identified as having significant potential for growth and is therefore given special attention during onboarding and CS processes."
  }

  dimension: is_onboarding_delayed {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_onboarding_delayed ;;
    description: "Returns TRUE when current_expected_go_live_date is after initial_expected_go_live_date"
  }

  dimension: prmpim_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.prmpim_email ;;
    description: "Email for the Payroll Manager or Payroll Implementation Manager who was involved in the GP/USP project"
  }

  dimension: prm_1_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.prm_1_email ;;
    description: "Email for the first Payroll Manager who was involved in the GP/USP project"
  }

  dimension: prm_2_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.prm_2_email ;;
    description: "Email for the second Payroll Manager who was involved in the GP/USP project"
  }

  dimension: pim_1_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_1_email ;;
    description: "Email for the first Payroll Implementation Manager who was involved in the GP/USP project"
  }

  dimension: pim_2_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_2_email ;;
    description: "Email for the second Payroll Implementation Manager who was involved in the GP/USP project"
  }

  dimension: entity_id {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: success_plan_url {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_url ;;
    description: "Link to Success Plan"
  }

  dimension: target_first_payment_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.target_first_payment_date ;;
    description: "Target first payment date as confirmed by the OBM with the client at the commencement of onboarding"
  }

  dimension: expected_first_payroll_start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.expected_first_payroll_start_date ;;
    description: "Expected start date coming from the opportunity product which is linked to the onboarding project"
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
    description: "Total number of new onboardings expected for the onboarding project"
    type: number
    sql: ${TABLE}.adjusted_quantity ;;
  }

  dimension: is_new_entity {
    group_label: "Product Pipeline"
    description: "Boolean of whether or not onboarding project is for a new entity"
    type: yesno
    sql: ${TABLE}.is_new_entity ;;
  }

  dimension_group: coalesced_go_live {
    group_label: "Product Pipeline"
    description: "Estimated go live date"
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

  measure: count_new_entity {
    description: "Count of new entities"
    type: count
    filters: [is_new_entity: "yes"]
  }

  measure: percent_null_employees_onboarded {
    type: average
    sql: case when ${obm_expected_first_paycycle_quantity} is null then 1.0 else 0.0 end ;;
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
    sql: case when ${country_code} is null then 1.0 else 0.0 end ;;
    value_format: "0.0%"
  }

#}

}
