connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_hr/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_contracts/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_eor/base/dim_eor_contracts.view.lkml"
include: "../views/dbt_eor/refined/+dim_eor_contracts.view.lkml"
include: "../views/dbt_deel_hr/base/*.view.lkml"
include: "../views/dbt_deel_hr/refined/*.view.lkml"
include: "../views/dbt_deel_extra/base/*.view.lkml"
include: "../views/dbt_deel_extra/refined/*.view.lkml"
include: "../views/dbt_deel_time_tracking/base/*.view.lkml"
include: "../views/dbt_deel_time_tracking/refined/*.view.lkml"
include: "../views/dbt_contracts/base/*.view.lkml"
include: "../views/dbt_contracts/refined/*.view.lkml"
include: "../views/dbt_core/base/*.view.lkml"
include: "../views/dbt_core/refined/*.view.lkml"

################
#---EXPLORES---#
################

explore: deel_hr_daily {
  label: "Deel HR KPIs (Daily KPIs by Org)"
  from: metrics_deelhr__bu_product_org_daily
  view_label: "Deel HR Daily"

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
    relationship: one_to_one
    sql_on: case when ${time_off_policies.policy_country} is not null then ${time_off_requests.policy_id} = ${time_off_policies.policy_id}
          and ${time_off_requests.worker_type} = ${time_off_policies.policy_worker_type} and ${time_off_requests.policy_country} = ${time_off_policies.policy_country}
          else ${time_off_requests.policy_id} = ${time_off_policies.policy_id} and ${time_off_requests.worker_type} = ${time_off_policies.policy_worker_type} end;;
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
    sql_on: ${time_off_requests.requestor_profile_id} = ${dim_eor_contracts.employee_profile_id} and ${dim_eor_contracts.termination_status} is null;;
  }

  join: dim_contracts {
    type: left_outer
    relationship: one_to_one
    fields: [dim_contracts.contract_oid, dim_contracts.contract_type, dim_contracts.admin_dash_link, dim_contracts.client_profile_id, dim_contracts.contract_type_group, dim_contracts.country, dim_contracts.effective_date, dim_contracts.worker_name]
    #JOIN TO BE CHANGED
    sql_on: ${dim_eor_contracts.contract_id} = ${dim_contracts.contract_id} ;;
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

explore: hris_assignments {
  view_label: "Tasks"
  from: deel_hr_hris_assignments
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${hris_assignments.organization_id} = ${dim_organization.organization_id} ;;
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
    sql_on: ${hris_termination_details.termination_id} = ${hris_termination_steps.termination_details_id};;
  }
}

explore: hris_termination_details {
  from: fact_hris_termination_details
  join: dim_contracts {
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_id} = ${hris_termination_details.contract_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.organization_id} = ${organization.organization_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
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

explore: deel_hr_hris_profiles{
  label: "HRIS Profiles"

  join: equities {
    view_label: "Hris profiles with equities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${equities.hris_profile_id} = ${deel_hr_hris_profiles.hris_profile_id} ;;
  }

  join: dim_contracts {
    view_label: "Hris profiles contract details"
    type: left_outer
    sql_on: ${deel_hr_hris_profiles.hris_profile_id} = ${dim_contracts.hris_profile_id} ;;
    relationship: one_to_many
    fields: [dim_contracts.contract_id,
      dim_contracts.hris_profile_id,
      dim_contracts.contract_type_group,
      dim_contracts.status,
      dim_contracts.country,
      dim_contracts.client_profile_id,
      dim_contracts.admin_dash_link,
      dim_contracts.is_termination_executed,
      dim_contracts.end_date,
      dim_contracts.contract_oid
      ]
  }

  join: equities_count_per_hris_profile{
    view_label: "Average Equity Count per HRIS Profile"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${equities.hris_profile_id} = ${equities_count_per_hris_profile.equities_hris_profile_id} ;;
  }

  join: organizations {
    from:  dim_organization
    view_label: "Organizations"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${deel_hr_hris_profiles.organization_id} = ${organizations.organization_id} ;;
  }

  join: organization_country {
    from:  dim_country
    view_label: "Organizations Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${organizations.billing_country_code} = ${organization_country.alpha_2} ;;
  }

  join: contractor_country {
    from: dim_country
    view_label: "Contractor Country"
    relationship: many_to_one
    sql_on: ${dim_contracts.country} = ${contractor_country.alpha_2} ;;
  }

  join: client {
    from: dim_profile
    view_label: "Client"
    type: left_outer
    relationship: many_to_one
    fields: [client.profile_id , client.country]
    sql_on: ${dim_contracts.client_profile_id} = ${client.profile_id} ;;
  }

  join: client_country {
    from: dim_country
    view_label: "Client Country"
    type: left_outer
    sql_on: ${client.country} = ${client_country.alpha_2} ;;
    relationship: many_to_one
  }
}

explore: time_off_activity {
  label: "Time Off Activity"
  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${time_off_activity.organization_id} = ${dim_organization.organization_id};;
  }
}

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

explore: fact_zavvy_assignments {
  view_label: "Assignments"
  label: "Deel Engage - Zavvy"

  join: company_users{
    view_label: "Workers (Company Users)"
    from: dim_zavvy_company_users
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_zavvy_assignments.company_user_id} =  ${company_users.company_user_id} ;;
  }

  join: companies {
    view_label: "Organizations"
    from: dim_zavvy_companies
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_zavvy_assignments.company_id} = ${companies.company_id} ;;
  }
}

explore: dim_deel_engage_cs_onboarding_organizations {
  label: "Deel Engage Onboarding"
  view_label: "Deel Engage CS Onboarding"

  join: dim_organization {
    view_label: "Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_engage_cs_onboarding_organizations.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: fact_hris_profile_monthly {
  view_label: "» Fact HRIS profile monthly"
}

explore: dim_hris_profiles {}


named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}
