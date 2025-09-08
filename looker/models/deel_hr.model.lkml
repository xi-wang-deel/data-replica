connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/*/*/*fact_worker_org_structure_monthly.view.lkml"

include: "/looker/views/deel_hr/*/*.view.lkml"
include: "/looker/views/deel_hr/*/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"
include: "/looker/views/contracts/*/*hris_and_gp_contract_amendments.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*fact_contracts_activity.view.lkml"
include: "/looker/views/core/*/*contract_personal_information.view.lkml"
include: "/looker/views/core/*/*fact_organization_monthly.view.lkml"
include: "/looker/views/core/*/*fact_hris_profile_monthly.view.lkml"
include: "/looker/views/core/*/*dim_hris_profiles.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_organization_settings.view.lkml"
include: "/looker/views/core/*/*dim_user.view.lkml"
include: "/looker/views/success/*/*cs_tech_stack.view.lkml"
include: "/looker/views/core/utilities/base/dim_date.view.lkml"
include: "/looker/views/core/utilities/base/dim_country.view.lkml"
include: "/looker/views/deel_hr/compensation_management/base/fact_compensation_org_metrics.view.lkml"
include: "/looker/views/deel_hr/compensation_management/base/fact_compensation_cycles.view.lkml"
include: "/looker/views/connectivity/api/base/fact_api_requests.view.lkml"
include: "/looker/views/reporting/product/deel_hr/*/*deel_hr_activation.view.lkml"
include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"
include: "/looker/views/core/*/*fact_organization_product_monthly.view.lkml"
include: "/looker/views/deel_hr/worker_terminations/base/fact_worker_contract_terminations.lkml"

################
#---EXPLORES---#
################

explore: deel_hr_daily {
  label: "Deel HR KPIs (Daily KPIs by Org)"
  from: metrics_deelhr__bu_product_org_daily
  view_label: "Deel HR Daily"

  join: dim_date {
    view_label: "Dates"
    type: left_outer
    relationship: many_to_one
    fields: [dim_date.is_month_last_day_or_now]
    sql_on: ${deel_hr_daily.reporting_date} = ${dim_date.date} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_daily.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_organization_monthly {
    view_label: "Fact Organization Monthly"
    type: left_outer
    relationship: many_to_many
    sql_on: ${deel_hr_daily.organization_id} = ${fact_organization_monthly.organization_id} and ${deel_hr_daily.reporting_month} = ${fact_organization_monthly.reporting_month};;
  }
}

explore: deel_hr_monthly {
  label: "Deel HR KPIs (Monthly KPIs by Org)"
  from: metrics_deelhr__bu_product_org_monthly
  view_label: "Deel HR Monthly"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_time_tracking_timesheet_reports {
    view_label: "Timesheet Reports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_monthly.organization_id} = ${fact_time_tracking_timesheet_reports.organization_id}
      and ${deel_hr_monthly.reporting_month_month} = ${fact_time_tracking_timesheet_reports.reporting_month_month} ;;
  }
}

explore: fact_worker_org_structure_monthly {}

explore: deel_hr_usage {
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_usage.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: time_off_policies {
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_off_policies.organization_id} = ${dim_organization.organization_id} ;;
  }
}


explore: time_off_requests {
  join: time_off_policies {
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_off_requests.policy_id} = ${time_off_policies.policy_id} ;;
  }

  join: dim_organization {
    type: left_outer
    relationship: one_to_one
    sql_on: ${time_off_requests.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_eor_contracts {
    type: left_outer
    relationship: many_to_one
    fields: [dim_eor_contracts.employment_country, dim_eor_contracts.employment_state, dim_eor_contracts.employee_legal_name, dim_eor_contracts.termination_status, dim_eor_contracts.is_early_invoice_enabled]
    sql_on: ${time_off_requests.contract_oid} = ${dim_eor_contracts.contract_oid};;
  }

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    fields: [dim_contracts.contract_oid, dim_contracts.contract_type, dim_contracts.admin_dash_link, dim_contracts.client_profile_id, dim_contracts.contract_type_group, dim_contracts.contract_type_main, dim_contracts.country, dim_contracts.effective_date, dim_contracts.worker_name]
    sql_on: ${time_off_requests.contract_oid} = ${dim_contracts.contract_oid} ;;
  }
}

explore: deel_hr_dynamic_fields {
  from: deel_hr_custom_field_usage
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_dynamic_fields.organization_id} = ${organization.organization_id} ;;
  }
}

explore: fact_approval_requests {
  view_label: "Approvals"
  from: fact_approval_requests
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_approval_requests.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: data_change_request_fields {
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_approval_requests.approval_request_id} = ${data_change_request_fields.approval_request_id} ;;
  }
}

explore: deel_hr_workflows {
  view_label: "Workflow"
  from: deel_hr_workflows
  join: organization{
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_workflows.organization_id} = ${organization.organization_id} ;;
  }

  join: deel_hr_workflow_executions {
    view_label: "Workflow Executions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_workflow_executions.hris_workflow_id} = ${deel_hr_workflows.hris_workflow_id} ;;
  }

  join: deel_hr_workflow_triggers {
    view_label: "Workflow Triggers"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_workflows.hris_workflow_id} =  ${deel_hr_workflow_triggers.hris_workflow_id};;
  }

  join: deel_hr_workflow_errors {
    view_label: "Workflow Errors"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_hr_workflow_executions.hris_workflow_execution_id} =  ${deel_hr_workflow_errors.hris_workflow_execution_id};;
  }


  join: deel_hr_workflow_actions {
    view_label: "Workflow Actions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_workflows.hris_workflow_id} =  ${deel_hr_workflow_actions.hris_workflow_id};;
  }
}

explore: hris_termination_steps {
  from: fact_hris_termination_steps
  join: hris_termination_details {
    from: fact_hris_termination_details
    type: left_outer
    relationship: many_to_one
    sql_on: ${hris_termination_steps.termination_details_id} = ${hris_termination_details.termination_id};;
  }

  join: dim_contracts {
    view_label: "Dim Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${hris_termination_details.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_organization {
    view_label: "Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${dim_organization.organization_id} ;;
  }

}

explore: hris_termination_details {
  from: fact_hris_termination_details
  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${hris_termination_details.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_eor_contracts {
    view_label: "Dim EOR Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.eor_contract_id} = ${dim_eor_contracts.eor_contract_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${organization.organization_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_country {
    view_label: "Dim Country - Entity Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.country_code} = ${dim_country.alpha_2} ;;
  }


}

explore: deel_hr_activation {
  view_label: "Deel HR Activation"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_hr_activation.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_organization_settings {
    view_label: "Deel HR Organization Settings"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${dim_organization_settings.organization_id} ;;
  }

  join: deel_hr_user_segmentation {
    view_label: "Deel HR User Segmentation"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_activation.organization_id} = ${deel_hr_user_segmentation.organization_id} ;;
  }
}

explore: deel_hr_mass_edit_usage {
  view_label: "Bulk Edit Usage"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_mass_edit_usage.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: deel_hr_hris_change_requests {}

explore: deel_time_tracking_new {
  label: "Deel Time Tracking"

  # Leaving this join if necessary for future joins, but commenting it out as its not necessary for the current metrics.
  # join: contracts_activity {
  #   view_label: "Contracts Activity"
  #   from: fact_contracts_activity
  #   type: full_outer
  #   relationship: one_to_many
  #   sql_on: ${deel_time_tracking_new.contract_oid} =  ${contracts_activity.contract_oid} ;;
  # }

  join: dim_contracts {
    view_label: "Contracts"
    from: dim_contracts
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_time_tracking_new.contract_oid} =  ${dim_contracts.contract_oid} ;;
  }

  join: organization {
    view_label: "Organizations"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${organization.id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_time_tracking_new.contract_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_eor_contracts {
    view_label: "EOR Contracts"
    type: left_outer
    relationship: many_to_one
    fields: [dim_eor_contracts.eor_legal_entity_name]
    sql_on: ${deel_time_tracking_new.contract_oid} = ${dim_eor_contracts.contract_oid} ;;
  }
}


explore: fact_deel_hr_plugins_connection_activity {
  view_label: "Connection Activity"
  join: dim_organization {
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${fact_deel_hr_plugins_connection_activity.organization_id} = ${dim_organization.organization_id} ;;
  }
}


explore: fact_hris_profile_monthly {
  view_label: "» Fact HRIS profile monthly"

  join: organization {
    view_label: "Organizations"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    fields: [organization.company_name]
    sql_on: ${fact_hris_profile_monthly.organization_id} = ${organization.id} ;;
  }
}

explore: dim_hris_profiles {
  label: "Dim HRIS Profiles"
  view_label: "» HRIS Profiles"

  join: dim_country {
    view_label: "Profile Country"
    relationship: many_to_one
    sql_on: ${dim_hris_profiles.country} = ${dim_country.alpha_2} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${dim_hris_profiles.organization_id} = ${dim_organization.organization_id} ;;
  }
}


explore: fact_managed_hr_activations {
  label: "Managed HR"
  view_label: "» Managed HR Activations"

  join: dim_organization {
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${fact_managed_hr_activations.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_contracts {
    view_label: "Contracts"
    relationship: one_to_many
    sql_on: ${fact_managed_hr_activations.country_code} = ${dim_contracts.country} and ${fact_managed_hr_activations.organization_id} = ${dim_contracts.organization_id} ;;
    fields: [dim_contracts.admin_dash_link, dim_contracts.country, dim_contracts.contract_type_main, dim_contracts.count, dim_contracts.is_active_now, dim_contracts.contract_type, dim_contracts.count_active_contracts]
  }

  join: fact_contracts_activity {
    view_label: "Contracts Activity"
    relationship: one_to_many
    sql_on: ${fact_managed_hr_activations.country_code} = ${fact_contracts_activity.country} and ${fact_managed_hr_activations.organization_id} = ${fact_contracts_activity.organization_id} and ${fact_contracts_activity.date_date} between ${fact_managed_hr_activations.country_start_at_date} and ${fact_managed_hr_activations.country_end_at_date};;
  }

  join: fact_managed_hr_support_tickets {
    view_label: "Managed HR Support Tickets"
    relationship: one_to_many
    sql_on: ${fact_managed_hr_activations.country_code} = ${fact_managed_hr_support_tickets.country_code} and ${fact_managed_hr_activations.product_activation_id} = ${fact_managed_hr_support_tickets.product_activation_id} ;;
  }

}

explore: fact_hiring_salary_insight_reports {
  label: "Hiring Salary Insight Reports"
  view_label: "» Hiring Salary Insight Reports"

  join: dim_organization {
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${fact_hiring_salary_insight_reports.organization_id} = ${dim_organization.organization_id} ;;
  }
}





















##################### DEEL HR EXPLORE
explore: deel_hr {
  from: dim_organization
  view_label: ">> Organizations"
  ######## 1. BASE TABLES JOINS
  join: dim_hris_profiles {
    view_label: ">> HRIS Profiles"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_profiles.organization_id} = ${deel_hr.organization_id} ;;
  }
  join: dim_contracts {
    view_label: ">> Contracts"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_contracts.organization_id} = ${deel_hr.organization_id} ;;
  }
  join: dim_country {
    view_label: ">> HRIS Profiles - Country"
    relationship: many_to_one
    sql_on: ${dim_hris_profiles.country} = ${dim_country.alpha_2} ;;
  }
  join: dim_eor_contracts {
    view_label: ">> Contracts - EOR"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.eor_contract_id} = ${dim_eor_contracts.eor_contract_id} ;;
  }
  ##join: dim_legal_entity {
##    view_label: "Legal Entity"
##    type: left_outer
##    relationship: one_to_one
##    sql_on: ${dim_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  # check join
  join: dim_legal_entity {
    view_label: ">> Contracts - Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
  ######## 2. VIEWS JOINED AT ORGANIZATION LEVEL

  join: metrics_deelhr__bu_product_org_daily {

    view_label: ">> Deel HR - Daily KPIs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${metrics_deelhr__bu_product_org_daily.organization_id} = ${deel_hr.organization_id} ;;
  }
  join: metrics_deelhr__bu_product_org_monthly {

    view_label: ">> Deel HR - Monthly KPIs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${metrics_deelhr__bu_product_org_monthly.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_activation {

    view_label: "Activation"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_hr_activation.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: dim_organization_settings {

    view_label: "Organization Settings"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization_settings.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_user_segmentation {

    view_label: "Activation - User Segmentation"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_user_segmentation.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_usage {

    view_label: ">> Deel HR - Usage"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_usage.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: cs_tech_stack {
    from: cs_tech_stack
    view_label: ">> Organizations - Main HRIS"
    type: left_outer
    relationship: one_to_many
    fields: [organization_id,
        hris_provider_final_clean_aggregated,
        is_last_hris_provider_update_more_than_6_months_old_or_missing,
        is_hris_provider_deel,
        last_hris_provider_update_date,
        last_hris_provider_update_month,
        days_since_last_hris_provider_update,
        csm_journey]
    sql_on: ${cs_tech_stack.organization_id} = ${deel_hr.organization_id} AND ${cs_tech_stack.is_last_available_reporting_date} = true ;;
  }

  join: time_off_policies {

    view_label: "Time Off Policies"
    type: left_outer
    relationship: one_to_many
    sql_on: ${time_off_policies.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: time_off_requests {

    view_label: "Time Off Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${time_off_requests.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_custom_field_usage {

    view_label: "Custom Fields"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_custom_field_usage.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_tasks {

    view_label: "Tasks"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_tasks.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: fact_approval_requests {
    type: left_outer

    view_label: "Approvals - Requests"
    relationship: one_to_many
    sql_on: ${fact_approval_requests.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_workflows {
    type: left_outer

    view_label: "Workflows"
    relationship: one_to_many
    sql_on: ${deel_hr_workflows.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: deel_hr_mass_edit_usage {

    view_label: "Bulk Edit"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_mass_edit_usage.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: fact_deel_hr_plugins_connection_activity {

    view_label: "Plugins - Connection Activity"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_deel_hr_plugins_connection_activity.organization_id} = ${deel_hr.organization_id} ;;
  }


  join: dim_hris_organization_demographic_configs {

    view_label: "Demographic Fields - Enablement"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_organization_demographic_configs.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: dim_hris_data_change_policies {

    view_label: "Data Change Policies"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_data_change_policies.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: modification_reasons {

    view_label: "Modification Reasons"
    type: left_outer
    relationship: one_to_many
    sql_on: ${modification_reasons.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: dim_hris_job_positions {

    view_label: "Workforce Planning - Job Positions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_job_positions.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: dim_hris_job_profiles {

    view_label: "Workforce Planning - Job Profiles"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_job_profiles.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: dim_hris_job_requests {

    view_label: "Workforce Planning - Job Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_job_requests.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: dim_dynamic_groups {

    view_label: "Dynamic Groups"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_dynamic_groups.organization_id} = ${deel_hr.organization_id} ;;
  }

  join: fact_hiring_salary_insight_reports {

    view_label: "Hiring Salary Insight Reports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_hiring_salary_insight_reports.organization_id} = ${deel_hr.organization_id} ;;
  }

    join: fact_compensation_org_metrics {

    view_label: "Compensation Management - Org Metrics"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_compensation_org_metrics.organization_id} = ${deel_hr.organization_id} ;;
  }

    join: fact_compensation_cycles {

    view_label: "Compensation Management - Cycles"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_compensation_cycles.organization_id} = ${deel_hr.organization_id} ;;
  }

    join: fact_admin_tags {

    view_label: "Organization Admin Tags"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_admin_tags.organization_id} = ${deel_hr.organization_id} ;;
  }

    join: fact_organization_product_monthly {

    view_label: "Organization Product Monthly"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_organization_product_monthly.organization_id} = ${deel_hr.organization_id} ;;
  }


  ######## 3. VIEWS JOINED AT HRIS PROFILE LEVEL
  join: dim_hris_profile_demographics {

    view_label: "Demographic Fields - Filling"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_profile_demographics.hris_profile_id} = ${dim_hris_profiles.hris_profile_id} ;;
  }
  join: fact_time_off_managers_monthly_amplitude_events {

    view_label: "Time Off - Managers Monthly Usage"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_time_off_managers_monthly_amplitude_events.hris_profile_id} = ${dim_hris_profiles.hris_profile_id} ;;
  }

  join: fact_hris_profile_monthly {

    view_label: ">> HRIS Profiles - Monthly KPIs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_hris_profile_monthly.hris_profile_id} = ${dim_hris_profiles.hris_profile_id} ;;
  }
  ######## 4. VIEWS JOINED AT CONTRACT LEVEL
  join: fact_hris_termination_details {
    type: left_outer

    view_label: "Terminations - Details"
    relationship: one_to_many
    sql_on: ${fact_hris_termination_details.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: deel_time_tracking_new {

    view_label: "Time Tracking - Shifts"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_time_tracking_new.contract_oid} = ${dim_contracts.contract_oid} ;;
  }

  join: dim_contract_work_location_addresses {

    view_label: "Contract Work Location Addresses"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_contract_work_location_addresses.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: hris_and_gp_contract_amendments {

    view_label: "Contract Amendments (HRIS and GP)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${hris_and_gp_contract_amendments.contract_oid} = ${dim_contracts.contract_oid} ;;
  }

  join: fact_worker_contract_terminations {

    view_label: "Worker Terminations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_worker_contract_terminations.contract_id} = ${dim_contracts.contract_id} ;;
  }

  ####### 6. MISC: TABLES THAT ARE JOINED AT OTHER LEVELS
  # Approvals
  join: data_change_request_fields {

    view_label: "Approvals - Data Change Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_approval_requests.approval_request_id} = ${data_change_request_fields.approval_request_id} ;;
  }

  # Workflows
  join: deel_hr_workflow_executions {

    view_label: "Workflows - Executions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_workflow_executions.hris_workflow_id} = ${deel_hr_workflows.hris_workflow_id} ;;
  }
  join: deel_hr_workflow_triggers {

    view_label: "Workflows - Triggers"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_workflows.hris_workflow_id} =  ${deel_hr_workflow_triggers.hris_workflow_id};;
  }
  join: deel_hr_workflow_actions {

    view_label: "Workflows - Actions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_hr_workflows.hris_workflow_id} =  ${deel_hr_workflow_actions.hris_workflow_id};;
  }
  join: deel_hr_workflow_errors {

    view_label: "Workflows - Errors"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_hr_workflow_executions.hris_workflow_execution_id} =  ${deel_hr_workflow_errors.hris_workflow_execution_id};;
  }
  # Terminations
  join: fact_hris_termination_steps {
    type: left_outer

    view_label: "Terminations - Steps"
    relationship: one_to_many
    sql_on: ${fact_hris_termination_details.termination_id} = ${fact_hris_termination_steps.termination_details_id};;
  }

  # Demographic Fields
  join: dim_hris_organization_demographic_config_countries {

    view_label: "Demographic Fields - Enablement by Countries"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_organization_demographic_configs.hris_organization_demographic_config_id} = ${dim_hris_organization_demographic_config_countries.hris_organization_demographic_config_id} ;;
  }

  # Data Change Policies
  join: dim_hris_data_change_policy_countries {

    view_label: "Data Change Policies - Countries"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_data_change_policies.data_change_policy_field_id} = ${dim_hris_data_change_policy_countries.data_change_policy_field_id} ;;
  }
  # Deel HR Time Series
  join: dim_date {
    view_label: ">> Deel HR - Daily KPIs Date"
    type: left_outer
    relationship: many_to_one
    fields: [dim_date.is_month_last_day_or_now]
    sql_on: ${metrics_deelhr__bu_product_org_daily.reporting_date} = ${dim_date.date} ;;
  }
  join: cs_tech_stack_daily {
    from: cs_tech_stack
    view_label: ">> Deel HR - Daily KPIs - Main HRIS"
    type: left_outer
    relationship: one_to_one
    fields: [organization_id,
        hris_provider_final_clean_aggregated,
        is_last_hris_provider_update_more_than_6_months_old_or_missing,
        is_hris_provider_deel,
        last_hris_provider_update_date,
        last_hris_provider_update_month,
        days_since_last_hris_provider_update,
        csm_journey]
    sql_on: ${cs_tech_stack.organization_id} = ${metrics_deelhr__bu_product_org_daily.organization_id}
            and ${cs_tech_stack.reporting_date} = ${metrics_deelhr__bu_product_org_daily.reporting_date};;
  }

  join: fact_organization_monthly {
    view_label: ">> Deel HR - Monthly KPIs - Organization Monthly Facts"
    type: left_outer
    relationship: many_to_many
    sql_on: ${metrics_deelhr__bu_product_org_daily.organization_id} = ${fact_organization_monthly.organization_id} and ${metrics_deelhr__bu_product_org_daily.reporting_month} = ${fact_organization_monthly.reporting_month};;
  }
  # Time Off Requests
  join: time_off_request_policy {
    from: time_off_policies
    view_label: "Time Off Requests - Policy Details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_off_requests.policy_id} = ${time_off_policies.policy_id} ;;
  }
  join: time_off_request_eor_contract {
    from: dim_eor_contracts
    view_label: "Time Off Requests - EOR Contract Details"
    type: left_outer
    relationship: many_to_one
    fields: [time_off_request_eor_contract.employment_country, time_off_request_eor_contract.employment_state, time_off_request_eor_contract.employee_legal_name, time_off_request_eor_contract.termination_status, time_off_request_eor_contract.is_early_invoice_enabled]
    sql_on: ${time_off_requests.contract_oid} = ${dim_eor_contracts.contract_oid};;
  }
  join: time_off_request_dim_contract {
    from: dim_contracts
    view_label: "Time Off Requests - Contract Details"
    type: left_outer
    relationship: many_to_one
    fields: [time_off_request_dim_contract.contract_oid, time_off_request_dim_contract.contract_type, time_off_request_dim_contract.admin_dash_link, time_off_request_dim_contract.client_profile_id, time_off_request_dim_contract.contract_type_group, time_off_request_dim_contract.contract_type_main, time_off_request_dim_contract.country, time_off_request_dim_contract.effective_date, time_off_request_dim_contract.worker_name]
    sql_on: ${time_off_requests.contract_oid} = ${dim_contracts.contract_oid} ;;
  }

  join: dim_hris_job_position_integrations {

    view_label: "Workforce Planning - Job Position Integrations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_hris_job_positions.job_position_id} = ${dim_hris_job_position_integrations.hris_job_position_id} ;;
  }

  join: fact_api_requests {

    view_label: "API Tracking logs - Time Tracking"
    type: left_outer
    relationship: one_to_many
    sql_on: ${metrics_deelhr__bu_product_org_daily.reporting_date} = ${fact_api_requests.requested_at_date}
            and ${metrics_deelhr__bu_product_org_daily.organization_id} = ${fact_api_requests.organization_id}
            and ${metrics_deelhr__bu_product_org_daily.time_tracking_api_base_url} = ${fact_api_requests.api_base_url} ;;
  }

}








named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
