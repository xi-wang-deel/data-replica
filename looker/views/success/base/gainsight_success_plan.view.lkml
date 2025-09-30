view: gainsight_success_plan {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.gainsight_success_plan
    -- if prod -- analytics.customer_success.gainsight_success_plan
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MONIKA_PAVLOVA' ;;
## Created date:02/08/24;;
## Updated date:02/08/24;;
## Description:'This view contains the production ready data for Gainsight Success Plans';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      success_plan_id,
      organization_id,
      sf_owner_id,
      success_plan_name,
      success_plan_status,
      success_plan_type,
      cancelled_date,
      closed_date,
      created_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: success_plan_id {
    group_label: "Success Plan Dimensions"
    primary_key: yes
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

  dimension: organization_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: entity_id {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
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
  }

  dimension: success_plan_country {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_country ;;
    description: "Country of onboarding project for the success plan"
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

  dimension: success_plan_url {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_url ;;
    description: "Link to Success Plan"
  }

  dimension: prmpim_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.prmpim_email ;;
    description: "Email for the Payroll Manager or Payroll Implementation Manager who was involved in the GP/USP project             "
  }

  dimension: prm_1_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.prm_1_email ;;
    description: "Email for the first Payroll Manager who was involved in the GP/USP project   "
  }

  dimension: prm_2_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.prm_2_email ;;
    description: "Email for the second Payroll Manager who was involved in the GP/USP project   "
  }

  dimension: pim_1_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_1_email ;;
    description: "Email for the first Payroll Implementation Manager who was involved in the GP/USP project   "
  }

  dimension: pim_2_email {
    group_label: "PRM/PIM Dimensions"
    type: string
    sql: ${TABLE}.pim_2_email ;;
    description: "Email for the second Payroll Implementation Manager who was involved in the GP/USP project   "
  }

  dimension: onboarding_journey {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_journey ;;
    description: "Name of the onboarding journey."
  }

  dimension: obm_pulse {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.obm_pulse ;;
    description: "OBM's most recent Pulse on how the onboarding is progressing"
  }

  dimension: owner_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "Success plan owner email"
  }

  dimension: owner_name {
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

  dimension: mutual_action_plan {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.mutual_action_plan ;;
    description: "Link to Mutual Action Plan Slide Deck."
  }

  dimension: gp_discovery_link {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.gp_discovery_link ;;
    description: "This is an URL Field which purpose is to store discoveries in a scaleable way for GP projects."
  }

  dimension: mass_termination_tracker {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.mass_termination_tracker ;;
    description: "This is an URL Field which purpose is to store Mass Termination Trackers."
  }

  dimension: us_payroll_onboarding_checklist_tracker {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.us_payroll_onboarding_checklist_tracker ;;
    description: "US Payroll Onboarding Checklist Tracker."
  }

  dimension: pim_implementation_type {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.pim_implementation_type ;;
    description: "This is defined as the type of implementation that a PIM will run. Dropdown options are: Fully Managed, Partially Managed & PRM Managed."
  }

  dimension: client_integrations_list {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.client_integrations_list ;;
    description: "List of all integrations that the client wants to implement. Collected by the OBM during the kickoff call."
  }

  dimension: entity_services_required_for_onboarding {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.entity_services_required_for_onboarding ;;
    description: "Choose this if Entity Services (FER/NEP) are required for this GP Onboarding."
  }

  dimension: payment_method {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "This is a manual input to identify how the client will be paying. Deel - means deel pays. Client - means client pays."
  }

  dimension: onboarding_project_name {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_project_name ;;
    description: "The name of the onboarding project. It contains values such as “OB Proj-15020”."
  }

  dimension: days_obm_assigned_to_in_progress {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.days_obm_assigned_to_in_progress ;;
    description: "Number of days between Created Date and Active Date."
  }

  dimension: target_gld_delta {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.target_gld_delta ;;
    description: "Number of days between the OF Expected Go-Live Date and Target Go-Live Date for a CS Success Plan Onboarding."
  }

  dimension: days_onboarding_closure {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_closure ;;
    description: "Number of days between Active Date and Closed Date for a CS Success Plan Onboarding."
  }

  dimension: expected_total_mass_termination_contracts {
    group_label: "Success Plan Dimensions"
    type: number
    sql: ${TABLE}.expected_total_mass_termination_contracts ;;
    description: "Expected # of offboardings as confirmed by the OBM with the client at the commencement of mass termination."
  }

  dimension: objective_closed_won {
    group_label: "SP Objective Dimensions"
    type: number
    sql: ${TABLE}.objective_closed_won ;;
    description: "The number of objectives of status Closed Won in a success plan"
  }

  dimension: objective_open {
    group_label: "SP Objective Dimensions"
    type: number
    sql: ${TABLE}.objective_open ;;
    description: "The number of objectives of status Open in a success plan"
  }

  dimension: objective_closed_lost {
    group_label: "SP Objective Dimensions"
    type: number
    sql: ${TABLE}.objective_closed_lost ;;
    description: "The number of objectives of status Closed Lost in a success plan"
  }

  dimension: objective_total {
    group_label: "SP Objective Dimensions"
    type: number
    sql: ${TABLE}.objective_total ;;
    description: "The total number of objectives in a success plan"
  }

  dimension: task_open {
    group_label: "SP Task Dimensions"
    type: number
    sql: ${TABLE}.task_open ;;
    description: "The number of Tasks that are open in a success plan"
  }

  dimension: task_closed {
    group_label: "SP Task Dimensions"
    type: number
    sql: ${TABLE}.task_closed ;;
    description: "The number of Tasks that are closed in a success plan (Closed tasks from all objectives in a success plan)"
  }

  dimension: sales_expected_first_pay_cycle_quantity_eor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_eor ;;
    description: "Sales' expected number of first cycle EOR employees."
  }

  dimension: sales_expected_total_quantity_eor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_total_quantity_eor ;;
    description: "Sales' expected total number of EOR employees."
  }

  dimension: obm_expected_first_pay_cycle_quantity_eor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_eor ;;
    description: "OBM's expected number of EOR employees in the first pay cycle."
  }

  dimension: sales_price_cpq_eor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_eor ;;
    description: "Sales' expected price per EOR employee."
  }

  dimension: sales_expected_first_pay_cycle_quantity_ic {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_ic ;;
    description: "Sales' expected number of first cycle IC employees."
  }

  dimension: sales_expected_total_quantity_ic {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_total_quantity_ic ;;
    description: "Sales' expected total number of IC employees."
  }

  dimension: obm_expected_first_pay_cycle_quantity_ic {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_ic ;;
    description: "OBM's expected number of IC employees in the first pay cycle."
  }

  dimension: sales_price_cpq_ic {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_ic ;;
    description: "Sales' expected price per IC employee."
  }

  dimension: sales_expected_first_pay_cycle_quantity_cor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_cor ;;
    description: "Sales' expected number of first cycle COR employees."
  }

  dimension: sales_expected_total_quantity_cor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_total_quantity_cor ;;
    description: "Sales' expected total number of COR employees."
  }

  dimension: obm_expected_first_pay_cycle_quantity_cor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_cor ;;
    description: "OBM's expected number of COR employees in the first pay cycle."
  }

  dimension: sales_price_cpq_cor {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_cor ;;
    description: "Sales' expected price per COR employee."
  }

  dimension: sales_expected_first_pay_cycle_quantity {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "Sales' expected number of first cycle employees."
  }

  dimension: sales_expected_total_quantity {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Sales' expected total number of employees."
  }

  dimension: obm_expected_first_pay_cycle_quantity {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity ;;
    description: "OBM's expected number of employees in the first pay cycle."
  }

  dimension: price {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.price ;;
    description: "Expected price per employee."
  }

  dimension: is_created {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_created ;;
    description: "Returns TRUE if the Success Plan was created on the current day"
  }

  dimension: is_open {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_open ;;
    description: "Returns TRUE if the Success Plan not closed on the current day"
  }

  dimension: is_cancelled {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_cancelled ;;
    description: "Returns TRUE if the Success Plan has a status of 'Cancelled'"
  }

  dimension: is_closed {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Returns TRUE if the Success Plan was closed on the current day or prior"
  }

  dimension: is_high_potential_account {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_high_potential_account ;;
    description: "A High Potential Account is an account that has been identified as having significant potential for growth and is therefore given special attention during onboarding and CS processes."
  }

  dimension: has_target_gld_delta {
    group_label: "SP Onboarding Dimensions"
    type: yesno
    sql: ${TABLE}.has_target_gld_delta ;;
    description: "Returns TRUE when Target Go-Live Date is greater than OF Expected Go-Live Date."
  }

  dimension: has_payroll_parallel_run {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.has_payroll_parallel_run ;;
    description: "Whether a Parallel Run is required. Collected by the OBM during the kickoff call."
  }

  dimension: has_payroll_gl_configurations {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.has_payroll_gl_configurations ;;
    description: "Whether General Ledger (GL) configuration is required. Collected by the OBM during the kickoff call."
  }

  dimension: is_benefit_included {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_benefit_included ;;
    description: "This is defined whether or not there are benefits for PEO."
  }

  dimension_group: cancelled {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cancelled_date ;;
    description: "Date that the success plan status was changed to Cancelled - this is created through an activity timeline triggered on the status change for a given SP. Please note we backfill some data using the closed_date, this is due to the cancellation event being created after Gainsight implementation."
  }

  dimension: closed_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.closed_date ;;
    description: "Date when success plan was closed"
  }

  dimension: target_first_payment_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.target_first_payment_date ;;
    description: "Target first payment date as confirmed by the OBM with the client at the commencement of onboarding"
  }

  dimension: of_expected_go_live_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.of_expected_go_live_date ;;
    description: "Go-live date Sales committed to within the Order Form.."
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
    sql: ${TABLE}.current_expected_go_live_date ;;
    description: "Current expected go-live date of the success plan."
  }

  dimension_group: target_go_live {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.target_go_live_date ;;
    description: "Confirmed Target Go-live by Onboarding Team at the start of a project (defaults to OF Expected Go-Live Date in case it's not specified)."
  }

  dimension: target_start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.target_start_date ;;
    description: "Target start date as confirmed by the OBM with the client at the commencement of onboarding."
  }

  dimension_group: created {
    group_label: "Success Plan Dates"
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of creation for the success plan"
  }

  dimension: updated_at {
    group_label: "Success Plan Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the success plan records was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_success_plan {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
