view: cs_onboarding {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.cs_onboarding
   -- if prod -- analytics.customer_success.cs_onboarding
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MONIKA_PAVLOVA' ;;
## Created date:05/24/24;;
## Updated date:05/24/24;;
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
      expected_first_payroll_start_date,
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
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS unique ID for the success plan object."
  }

#  dimension: gs_creator_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.gs_creator_id ;;
#    description: "GS User ID for the user that created the success plan."
#  }

  dimension: sf_owner_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.sf_owner_id ;;
    description: "Identifier for a user (Deel employee) in Salesforce."
  }

#  dimension: gs_owner_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.gs_owner_id ;;
#    description: "Identifier for the owner of the success plan, usually the OBM."
#  }

#  dimension: pim_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.pim_id ;;
#    description: "Payroll Implementation Manager ID."
#  }

#  dimension: gs_manager_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.gs_manager_id ;;
#    description: "Identifier for the manager of the success plan owner."
#  }

#  dimension: success_plan_type_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.success_plan_type_id ;;
#    description: "GS type ID for the success plan."
#  }

#  dimension: gs_company_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.gs_company_id ;;
#    description: "GS company ID associated with the success plan."
#  }

  dimension: organization_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The ID of each organization in the Deel platform."
  }

  dimension: sf_account_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.sf_account_id ;;
    description: "Salesforce Account ID associated with the GS company."
  }

  dimension: entity_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the GS field: vitaly_entity_id_gc."
  }

#  dimension: status_id {
#    group_label: "SP FKs"
#    type: string
#    sql: ${TABLE}.status_id ;;
#    description: "GS status ID associated with the success plan."
#  }

  dimension: sf_opportunity_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.sf_opportunity_id ;;
    description: "Salesforce id - used for mapping between sales opportunities and gainsight success plans."
  }

  dimension: cor_opportunity_line_item_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.cor_opportunity_line_item_id ;;
    description: "Salesforce Opportunity Line Item ID for a COR product."
  }

  dimension: eor_opportunity_line_item_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.eor_opportunity_line_item_id ;;
    description: "Salesforce Opportunity Line Item ID for a EOR product."
  }

  dimension: gp_opportunity_line_item_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.gp_opportunity_line_item_id ;;
    description: "Salesforce Opportunity Line Item ID for a GP product."
  }

  dimension: ic_opportunity_line_item_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.ic_opportunity_line_item_id ;;
    description: "Salesforce Opportunity Line Item ID for an IC product."
  }

  dimension: usp_opportunity_line_item_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.usp_opportunity_line_item_id ;;
    description: "Salesforce Opportunity Line Item ID for a USP product."
  }

  dimension: onboarding_project_id {
    group_label: "SP FKs"
    type: string
    sql: ${TABLE}.onboarding_project_id ;;
    description: "Salesforce Onboarding Project ID for the success plan."
  }

  dimension: success_plan_name {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.success_plan_name ;;
    link: {
      label: "View Succes Plan in Gainsight"
      url: "{{ success_plan_url }}"
    }
    description: "Name of the success plan in Gainsight."
    drill_fields: [detail*]
  }

  dimension: success_plan_country {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.success_plan_country ;;
    description: "Country of onboarding project for the success plan."
  }

  dimension: country_code {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code of onboarding project for the success plan."
  }

  dimension: success_plan_location {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.success_plan_location ;;
    description: "Location of onboarding project for the success plan."
  }

  dimension: location_code {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.location_code ;;
    description: "Location code of onboarding project for the success plan."
  }

  dimension: success_plan_type {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Value selected for the Success Plan type."
  }

  dimension: success_plan_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Value selected for the Success Plan status."
  }

  dimension: entity_name {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.entity_name ;;
    description: "Entity name"
  }

  dimension: success_plan_url {
    group_label: "SP Dimensions"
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

  dimension: onboarding_journey {
    group_label: "Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_journey ;;
    description: "Name of the onboarding journey"
  }

  dimension: obm_pulse {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.obm_pulse ;;
    description: "OBM's most recent Pulse on how the onboarding is progressing"
  }

  dimension: obm_email {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "Success plan owner email"
  }

  dimension: obm {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.owner_name ;;
    description: "Success plan owner name"
  }

  dimension: manager_email {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.manager_email ;;
    description: "Email of the manager of a success plan owner"
  }

  dimension: manager_name {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.manager_name ;;
    description: "Name of the manager of a success plan owner"
  }

  dimension: pim_email {
    group_label: "SP Dimensions"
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
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.product ;;
    description: "Success plan product"
  }

  dimension: onboarding_project_name {
    group_label: "Onboarding Dimensions"
    type: string
    sql: ${TABLE}.onboarding_project_name ;;
    description: "The name of the onboarding project. It contains values such as “OB Proj-15020”."
  }

  dimension: kickoff_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.kickoff_status ;;
    description: "Indicates the status of the onboarding kick-off call."
  }

  dimension: payroll_activation_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.payroll_activation_status ;;
    description: "Tracking CDD2/Alviere confirmation and Payroll Product Activation."
  }

  dimension: payroll_discovery_call_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.payroll_discovery_call_status ;;
    description: "Payroll Discovery call completion status."
  }

  dimension: onboarding_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.onboarding_status ;;
    description: "Status of Client's Employee set-up on Admin."
  }

  dimension: document_submission_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.document_submission_status ;;
    description: "Are all required documents uploaded and signed off by Payroll."
  }

  dimension: deposit_payment_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.deposit_payment_status ;;
    description: "Status of the deposit payment."
  }

  dimension: pay_pro_setup {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.pay_pro_setup ;;
    description: "PayPro Setup for US Payroll."
  }

  dimension: review_benefits_requirements {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.review_benefits_requirements ;;
    description: "If Action Required - Confirm requirements for Benefits deduction set-up."
  }

  dimension: future_benefits_deduction_alignment {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.future_benefits_deduction_alignment ;;
    description: "If Action Required - Align on expected actions on Client side."
  }

  dimension: benefits_deduction_setup_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.benefits_deduction_setup_status ;;
    description: "If Action Required - Track progress with Benefits deduction set-up."
  }

  dimension: ytdparallel_data_review_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.ytdparallel_data_review_status ;;
    description: "Tracking Data review status for signing-off on YTD or Parallel run start."
  }

  dimension: state_and_local_registration_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.state_and_local_registration_status ;;
    description: "Has Client provided all Registration docs and are they signed-off."
  }

  dimension: deel_training_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.deel_training_status ;;
    description: "Has OBM completed client trainings."
  }

  dimension: pim_first_payroll_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.pim_first_payroll_status ;;
    description: "PIM: First Payroll Status."
  }

  dimension: onboarding_internal_handover_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.onboarding_internal_handover_status ;;
    description: "Confirming all internal handovers are completed."
  }

  dimension: employees_onboarding_status {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.employees_onboarding_status ;;
    description: "Onboarding status for the employees included in the success plan."
  }

  dimension: current_notes_plain_text {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.current_notes_plain_text ;;
    description: "Current plain text field to remove special characters from the Activity Notes field."
  }

  dimension: current_onboarding_delay_reason {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.current_onboarding_delay_reason ;;
    description: "Reason behind the onboarding delay."
  }

  dimension: current_onboarding_timeline_update_type {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.current_onboarding_timeline_update_type ;;
    description: "Type of onboarding timeline update, which can either be Delayed or Planned."
  }

  dimension: monday_com_board {
    group_label: "SP Dimensions"
    type: string
    sql: ${TABLE}.monday_com_board ;;
    description: "Link to the Monday platform"
    link: {
      label: "Monday"
      url: "{{ value }}"
    }
  }

  dimension: sales_expected_total_quantity {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_total_quantity ;;
    description: "Total expected sales quantity"
  }

  dimension: sales_expected_first_pay_cycle_quantity {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.sales_expected_first_pay_cycle_quantity ;;
    description: "First pay-cycle expected based on Order Form commitment. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities."
  }

  dimension: obm_expected_first_pay_cycle_quantity {
    group_label: "Onboarding Dimensions"
    type: number
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity ;;
    description: "First pay-cycle expected based on the OBM's input. Unpivoted from product specific total expected sales quantities."
  }

  dimension: sales_price_cpq {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.sales_price_cpq ;;
    description: "Sales price"
  }

  dimension: activated_contracts {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.activated_contracts ;;
    description: "Number of activated contracts within the success plan scope (by product):
    * GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on or before the first day of the month of Actual Go-Live Date (default to Current Expected Go-Live Date / OF Expected Go-Live Date) or Closed Date - whichever is greater - plus 4 months.
    * Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is between the first day of the month of Created Date and the first day of the month of Closed Date plus 4 months."
  }

  dimension: activated_contracts_project_duration {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.activated_contracts_project_duration ;;
    description: "Number of activated contracts within the duration of the success plan (by product):
    * GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on the same month or before the month of Actual Go-Live Date or Closed Date - whichever is greater.
    * Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is between the first day of the month of Actual Go-Live Date or Closed Date - whichever is lesser - and the last day of the month of Actual Go-Live Date or Closed Date - whichever is greater."
  }

  dimension: activated_contracts_first_cycle {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.activated_contracts_first_cycle ;;
    description: "Number of activated contracts within the first cycle of the success plan (by product):
    * GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on or before the month of Actual Go-Live Date.
    * Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is within the month of Actual Go-Live Date."
  }

  dimension: initial_mrr_sales {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.initial_mrr_sales ;;
    description: "Calculated field by product for the expected MRR from a sales perspective"
  }

  dimension: obm_expected_first_pay_cycle_mrr {
    group_label: "Revenue Dimensions"
    type: number
    sql: ${TABLE}.obm_expected_first_pay_cycle_mrr ;;
    description: "Calculated field by product for the the first cycle's expected MRR from the OBM's perspective."
  }

  dimension: realized_mrr {
    group_label: "Revenue Dimensions"
    label: "Realized MRR"
    type: number
    sql: ${TABLE}.realized_mrr ;;
    description: "Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price."
  }

  dimension: realized_mrr_project_duration {
    group_label: "Revenue Dimensions"
    label: "Realized MRR Project Duration"
    type: number
    sql: ${TABLE}.realized_mrr_project_duration ;;
    description: "Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts (project duration) by the sales price."
  }

  dimension: realized_mrr_first_cycle {
    group_label: "Revenue Dimensions"
    label: "Realized MRR First Cycle"
    type: number
    sql: ${TABLE}.realized_mrr_first_cycle ;;
    description: "Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts (first cycle) by the sales price."
  }

  dimension: onboarding_complexity_score {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.onboarding_complexity_score ;;
    description: "Complexity Score of the OB Project (pulled from SFDC)."
  }

  dimension: hours_system_sync {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.hours_system_sync ;;
    description: "Hours between Onboarding Project Onboarding Assignment Timestamp and Success Plan Created At."
  }

  dimension: days_obm_assigned_to_first_status_movement {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_obm_assigned_to_first_status_movement ;;
    description: "Number of days between Created Date and First Status Movement Date."
  }

  dimension: days_obm_assigned_to_in_progress {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_obm_assigned_to_in_progress ;;
    description: "Number of days between Created Date and Active Date."
  }

  dimension: target_gld_delta {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.target_gld_delta ;;
    description: "Number of days between the OF Expected Go-Live Date and Target Go-Live Date for a CS Success Plan Onboarding."
  }

  dimension: days_onboarding_closure {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_closure ;;
    description: "Number of days between Active Date and Closed Date for a CS Success Plan Onboarding."
  }

  dimension: days_onboarding_go_live {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_go_live ;;
    description: "Number of days between Active Date and Actual Go-Live Date."
  }

  dimension: days_onboarding_delay {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_delay ;;
    description: "Number of days between Delay Cutoff Date (based on Target Go-Live Date) and Actual Go-Live Date, for delayed success plans only."
  }

  dimension: days_onboarding_delay_forecast {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_delay_forecast ;;
    description: "Predicted number of delayed days (based on Current Expected Go-Live Date being after Delay Cutoff Date)."
  }

  dimension: days_onboarding_delay_full {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.days_onboarding_delay_full ;;
    description: "Number of days between Target Go-Live Date and Actual Go-Live Date, for delayed success plans only."
  }

  dimension: complexity_index {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.complexity_index ;;
    description: "Complexity index of the success plan."
  }

  dimension: count_parallel_runs {
    group_label: "SP Dimensions"
    type: number
    sql: ${TABLE}.count_parallel_runs ;;
    description: "Count of parallel runs associated with the success plan."
  }

  dimension: is_created {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_created ;;
    description: "Returns TRUE if the Success Plan was created on the current date."
  }

  dimension: is_open {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_open ;;
    description: "Returns TRUE if the Success Plan is still open on the current date."
  }

  dimension: is_cancelled {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_cancelled ;;
    description: "Returns TRUE if the Success Plan is cancelled as of the current date."
  }

  dimension: is_closed {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Returns TRUE if the Success Plan is closed as of the current date."
  }

  dimension: is_high_potential_account {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_high_potential_account ;;
    description: "A High Potential Account is an account that has been identified as having significant potential for growth and is therefore given special attention during onboarding and CS processes."
  }

  dimension: has_target_gld_delta {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.has_target_gld_delta ;;
    description: "Returns TRUE when Target Go-Live Date is greater than OF Expected Go-Live Date."
  }

  dimension: is_rapid_implementation {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_rapid_implementation ;;
    description: "Flag defining whether or not the success plan has rapid implementation (10 days implementation)."
  }

  dimension: is_included_in_delay_analysis {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_included_in_delay_analysis ;;
    description: "Flag determining whether the success plan should be included in any analysis regarding onboarding delays (based on Target Go-Live Date). Returns TRUE if the Delay Cutoff Date (Target GLD) has already been reached, and if the Success Plan Type is in ('Core', 'COR', 'EOR', 'IC', 'PEO', 'Embedded Payroll', 'Managed USP')."
  }

  dimension: is_onboarding_completed {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_onboarding_completed ;;
    description: "Returns TRUE if Actual Go-Live Date exists."
  }

  dimension: is_completed_on_time {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_completed_on_time ;;
    description: "Boolean that determines whether a success plan was completed on time. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date."
  }

  dimension: is_completed_on_time_excluding_delays {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_completed_on_time_excluding_delays ;;
    description: "Boolean that determines whether a success plan was completed on time, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_completed_on_time:
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date."
  }

  dimension: is_commitment_delivery {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_commitment_delivery ;;
    description: "Boolean that determines whether a success plan counted towards the monthly commitment delivery. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date."
  }

  dimension: is_commitment_delivery_excluding_delays {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_commitment_delivery_excluding_delays ;;
    description: "Boolean that determines whether a success plan counted towards the monthly commitment delivery, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_commitment_delivery:
    * Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
    * PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date."
  }

  dimension: is_onboarding_delayed {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_onboarding_delayed ;;
    description: "Depends on the success plan type, and returns TRUE if:
    * Core, IC, EOR & COR, PEO, GP, Embedded Payroll: Actual Go-Live Month (or Current Month, if it hasn't gone live yet) is later than Target Go-Live Month
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date (or Current Month, if it hasn't gone live yet) is 14 days or more later than Target Go-Live Date."
    link: {
      label: "View Onboarding Timeline Updates JIRA log"
      url: "https://deel.cloud.looker.com/looks/11510?f[fact_jira_issues.customfield_16746_onboarding_success_plan_name]= {{ success_plan_name._value }}"
    }
  }

  dimension: is_client_delay {
    group_label: "SP Flags"
    type: yesno
    sql: ${TABLE}.is_client_delay ;;
    description: "Flag indicating whether the success plan experienced any delays on the client's side."
  }


  dimension_group: actual_start {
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

  dimension_group: created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_date ;;
    description: "Creation date of the success plan."
  }

  dimension_group: first_status_movement {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_status_movement_date ;;
    description: "Date when the success plan first moved status in 'Not Started Yet' / 'Not Started Yet OLD' to 'Planned' / 'Planned OLD' / 'In Progress'."
  }

  dimension_group: active {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.active_date ;;
    description: "Date when the success plan becomes active (from 'not started' to 'in progress')."
  }

  dimension_group: cancelled {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cancelled_date ;;
    description: "Date when the success plan status was changed to Cancelled - this is created through an activity timeline triggered on the status change for a given SP. Please note we backfill some data using the closed_date, this is due to the cancellation event being created after Gainsight implementation."
  }

  dimension_group: closed {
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

  dimension_group: target_first_payment {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.target_first_payment_date ;;
    description: "Target first payment date as confirmed by the OBM with the client at the commencement of onboarding."
  }

  dimension_group: expected_first_payroll_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.expected_first_payroll_start_date ;;
    description: "Expected start date coming from the opportunity product which is linked to the onboarding project."
  }

  dimension_group: of_expected_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.of_expected_go_live_date ;;
    description: "Go-live date Sales committed to within the Order Form."
  }

  dimension_group: current_expected_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.current_expected_go_live_date ;;
    description: "Current expected go-live date of the success plan. Defaults to OF Expected Go-Live Date if it doesn't exist."
  }

  dimension_group: target_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.target_go_live_date ;;
    description: "Confirmed Target Go-live Date by Onboarding Team at the start of a project (defaults to OF Expected Go-Live Date in case it's not specified)."
  }

  dimension_group: latest_commitment {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_commitment_month ;;
    description: "Latest planned go-live month for the success plan, as established on the last available 1st day of the month (if status is 'in progress', 'not started yet' or 'planned')."
  }

  dimension_group: delay_cutoff_sales {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.delay_cutoff_date_sales ;;
    description: "This date represents the cutoff point from which a success plan is considered delayed (based on OF Expected Go-Live Date):
    * Core, IC, EOR & COR, PEO, GP, USP: After OF Expected Go-Live Month."
  }

  dimension_group: delay_cutoff_current {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.delay_cutoff_date_current ;;
    description: "This date represents the cutoff point from which a success plan is considered delayed (based on Current Expected Go-Live Date):
    * Core, IC, EOR & COR, PEO, GP, USP: After Current Expected Go-Live Month."
  }

  dimension_group: delay_cutoff_target {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.delay_cutoff_date_target ;;
    description: "This date represents the cutoff point from which a success plan is considered delayed (based on Target Go-Live Date):
    * Core, IC, EOR & COR, PEO, GP, USP: After Target Go-Live Month.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: 14 days after Target Go-Live Date"
  }

  dimension_group: actual_go_live {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.actual_go_live_date ;;
    description: "True Go-live Date marked by product-specific indicators confirming client is live with intended scope:
    * Core, IC, EOR & COR: Closed Date.
    * PEO: First PEO Regular Cycle Start Date.
    * GP, Embedded Payroll, Managed USP: First Regular Approved Cycle Start Date.
    * HRIS, Deel Engage, Deel ATS, WFP, Compensation: Closed Date."
  }

  dimension_group: gainsight_latest_activity {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.gainsight_latest_activity_date ;;
    description: "Last gainsight activity registered for a success plan."
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of creation for the success plan."
  }

  dimension_group: onboarding_assignment {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.onboarding_assignment_timestamp ;;
    description: "Timestamp when the onboarding project was assigned."
  }
}
