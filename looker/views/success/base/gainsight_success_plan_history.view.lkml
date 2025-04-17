view: gainsight_success_plan_history {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.gainsight_success_plan_history
   -- if prod -- analytics.customer_success.gainsight_success_plan_history
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MONIKA_PAVLOVA' ;;
## Created date:09/13/24;;
## Updated date:09/13/24;;
## Description:'This view contains the production ready data for Gainsight SPs history.';;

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
    description: "Unique key consisting of gsid (success plan id) and current date."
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
    description: "Salesforce user ID associated with the GS User"
  }

  dimension: organization_id {
    group_label: "Success Plan FK"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization ID extracted from the GS company"
  }

  dimension: entity_id {
    group_label: "Success Plan FK"
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight"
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
    description: "Name of the picklist object"
  }

  dimension: success_plan_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Name of the picklist object"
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
    group_label: "PRM/PIM Dimensions"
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

  dimension: onboarding_project_name {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_project_name ;;
    description: "The name of the onboarding project. It contains values such as “OB Proj-15020”."
  }

  dimension: payment_method {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "This is a manual input to identify how the client will be paying. Deel - means deel pays. Client - means client pays."
  }

  dimension: onboarding_journey {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_journey ;;
    description: "Name of the onboarding journey."
  }

  dimension: obm_pulse {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.obm_pulse ;;
    description: "OBM's most up to date Pulse of how the onboarding is progressing."
  }

  dimension: owner_email {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "Gainsight user email of the success plan owner."
  }

  dimension: owner_name {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.owner_name ;;
    description: "Gainsight user name of the success plan owner."
  }

  dimension: manager_email {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.manager_email ;;
    description: "Gainsight user email of the manager of the success plan owner."
  }

  dimension: manager_name {
    group_label: "SP Onboarding Dimensions"
    type: string
    sql: ${TABLE}.manager_name ;;
    description: "Gainsight user name of the manager of the success plan owner."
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

  dimension: percent_complete {
    group_label: "Success Plan Dimensions"
    type: number
    value_format_name: percent_0
    sql: ${TABLE}.percent_complete ;;
    description: "Percentage of project completion"
  }

  dimension: days_onboarding_extended {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_extended ;;
    description: "Number of days between the Sales Expected Go-Live Date and Current Expected Go-Live Date for a CS Success Plan Onboarding."
  }

  dimension: days_onboarding_closure {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_closure ;;
    description: "Number of days between Active Date and Closed Date for a CS Success Plan Onboarding."
  }

  dimension: onboarding_complexity_score {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.onboarding_complexity_score ;;
    description: "Complexity Score of the OB Project (pulled from SFDC)."
  }

  dimension: expected_total_mass_termination_contracts {
    group_label: "Success Plan Dimensions"
    type: number
    sql: ${TABLE}.expected_total_mass_termination_contracts ;;
    description: "Expected # of offboardings as confirmed by the OBM with the client at the commencement of mass termination."
  }

  dimension: employees_onboarded_gp {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_gp ;;
    description: "Number of GP employees onboarded"
  }

  dimension: sales_expected_total_quantity_gp {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_gp ;;
    description: "Total expected sales GP quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_gp {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_gp ;;
    description: "GP sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_gp {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_gp ;;
    description: "First paycycle expected sales GP quantity. Auto-populated from Salesforce."
  }

  dimension: employees_onboarded_eor {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_eor ;;
    description: "Number of EOR employees onboarded"
  }

  dimension: sales_expected_total_quantity_eor {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_eor ;;
    description: "Total expected sales EOR quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_eor {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_eor ;;
    description: "EOR sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_eor {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_eor ;;
    description: "First paycycle expected sales EOR quantity. Auto-populated from Salesforce."
  }

  dimension: employees_onboarded_hris {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_hris ;;
    description: "Number of HRIS direct workers onboarded"
  }

  dimension: sales_expected_total_quantity_hris {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_hris ;;
    description: "Total expected sales HRIS quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_hris {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_hris ;;
    description: "HRIS sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_hris {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_hris ;;
    description: "First paycycle expected sales HRIS quantity. Auto-populated from Salesforce."
  }

  dimension: employees_onboarded_ic {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_ic ;;
    description: "Number of ICs onboarded"
  }

  dimension: sales_expected_total_quantity_ic {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_ic ;;
    description: "Total expected sales IC quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_ic {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_ic ;;
    description: "IC sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_ic {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_ic ;;
    description: "First paycycle expected sales IC quantity. Auto-populated from Salesforce."
  }

  dimension: employees_onboarded_shield {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_shield ;;
    description: "Number of Shields onboarded"
  }

  dimension: sales_expected_total_quantity_shield {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_shield ;;
    description: "Total expected sales Shield quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_shield {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_shield ;;
    description: "Shield sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_shield {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_shield ;;
    description: "First paycycle expected sales Shield quantity. Auto-populated from Salesforce."
  }

  dimension: employees_onboarded_peo {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_peo ;;
    description: "Number of PEOs onboarded"
  }

  dimension: sales_expected_total_quantity_peo {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_peo ;;
    description: "Total expected sales PEO quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_peo {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_peo ;;
    description: "PEO sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_peo {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_peo ;;
    description: "First paycycle expected sales PEO quantity. Auto-populated from Salesforce."
  }

  dimension: employees_onboarded_usp {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_usp ;;
    description: "Number of USPs onboarded"
  }

  dimension: sales_expected_total_quantity_usp {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity_usp ;;
    description: "Total expected sales USP quantity. Auto-populated from Salesforce."
  }

  dimension: sales_price_cpq_usp {
    group_label: "SP Sales Dimensions"
    type: string
    sql: ${TABLE}.sales_price_cpq_usp ;;
    description: "USP sales price in the first year from CPQ. Auto-populated from Salesforce."
  }

  dimension: sales_expected_first_pay_cycle_quantity_usp {
    group_label: "SP Sales Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity_usp ;;
    description: "First paycycle expected sales USP quantity. Auto-populated from Salesforce."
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

  dimension: is_due {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_due ;;
    description: "Returns TRUE if the Success Plan was due on the current day"
  }

  dimension: is_overdue {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Returns TRUE if the Success Plan was past its due date on the current day"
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

  dimension: is_onboarding_extended {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_onboarding_extended ;;
    description: "Returns TRUE when Current Expected Go-Live Date is greater than Sales Expected Go-Live Date."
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
    type: string
    sql: ${TABLE}.is_benefit_included ;;
    description: "This is defined whether or not there are benefits for PEO. It's defined as string as we need to check whether the OBMs have missed to assign a Yes/No value."
  }

  dimension: is_high_potential_account {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_high_potential_account ;;
    description: "A High Potential Account is an account that has been identified as having significant potential for growth and is therefore given special attention during onboarding and CS processes"
  }

  dimension: days_since_success_plan_creation {
    group_label: "Success Plan Dimensions"
    type: number
    sql: ${TABLE}.days_since_success_plan_creation ;;
    description: "Number of days since the success plan has been created. The creation date is compared to the partition date."
  }

  dimension: start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.start_date ;;
    description: "The date that the success plan started."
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

  dimension: closed_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.closed_date ;;
    description: "Date when success plan was closed"
  }

  dimension: current_expected_go_live_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.current_expected_go_live_date ;;
    description: "Current expected go-live date of the success plan."
  }

  dimension: target_start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.target_start_date ;;
    description: "Target start date as confirmed by the OBM with the client at the commencement of onboarding."
  }

  dimension: target_first_payment_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.target_first_payment_date ;;
    description: "Target first payment date as confirmed by the OBM with the client at the commencement of onboarding. Manual input by OBM."
  }

  dimension: expected_first_payroll_start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.expected_first_payroll_start_date ;;
    description: "Start date coming from the opportunity product which is linked to the onboarding project."
  }

  dimension: onboarding_project_created_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.onboarding_project_created_date ;;
    description: "The date on which the opportunity was created in Salesforce."
  }

  dimension_group: partition {
    group_label: "Success Plan Dates"
    type: time
    timeframes: [
      date,
      week,
      day_of_week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.partition_date ;;
    description: "The partition date specifies the exact date when a history snapshot was taken."
  }

#}

}
