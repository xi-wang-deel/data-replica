connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/contracts/peo/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/emails/*/*fact_emails.view.lkml"
include: "/looker/views/payroll/payroll/base/fact_us_tax_registrations.view.lkml"
include: "/looker/views/core/base/dim_legal_entity.view.lkml"


include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"



################
#---EXPLORES---#
################

explore: peo_contracts {
  view_label: "» PEO contracts"

  join: dim_organization {
    from: dim_organization
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${peo_contracts.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_profile {
    from: dim_profile
    fields: []
    type: left_outer
    relationship: many_to_many
    sql_on: ${peo_contracts.organization_id} = ${dim_profile.last_organization_id} ;;
  }

  join: dim_contracts {
    from: dim_contracts
    view_label: "Contract"
    type: left_outer
    relationship: one_to_one
    sql_on: ${peo_contracts.deel_contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: fact_emails {
    from: fact_emails
    view_label: "Emails"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_emails.email_address} = ${peo_contracts.employee_email} ;;
  }

  join: peo_benefit_groups {
    from: peo_benefit_groups
    view_label: "PEO Benefit Groups"
    type: left_outer
    relationship: many_to_many
    sql_on: ${peo_benefit_groups.peo_client_id} = ${peo_contracts.peo_client_id} ;;
  }

  join: peo_organization_applications {
    from: peo_organization_applications
    view_label: "PEO Organization Applications"
    type: left_outer
    relationship: many_to_one
    sql_on: ${peo_organization_applications.organization_id} = ${peo_contracts.organization_id} ;;
  }

  join: prism_resource_requests {
    from: prism_resource_requests
    view_label: "Prism Resource Requests "
    type: left_outer
    relationship: one_to_many
    sql_on: ARRAY_CONTAINS(${peo_contracts.deel_contract_id}::VARIANT,${prism_resource_requests.contract_id}) = true ;;
  }

  join: peo_contract_events {
    from: fact_peo_user_events_pivoted
    view_label: "PEO Contract events"
    fields: [
      resource_id,
      prism_resource_request_id,
      position_requested_timestamp_date,
      position_approved_timestamp_date,
      work_location_requested_timestamp_date,
      work_location_approved_timestamp_date,
    ]
    type: left_outer
    relationship: one_to_many
    sql_on: ${peo_contract_events.deel_contract_id} = ${peo_contracts.deel_contract_id} ;;
  }

  join: peo_client_events {
    from: fact_peo_user_events_pivoted
    view_label: "PEO Client events"
    fields: [
      resource_id,
      prism_resource_request_id,
      ru_started_timestamp_date,
      ru_submitted_timestamp_date,
      ghq_started_timestamp_date,
      ghq_submitted_timestamp_date,
      services_selected_timestamp_date,
      entity_created_timestamp_date,
    ]
    type: left_outer
    relationship: one_to_many
    sql_on: ${peo_client_events.deel_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: salesforce_accounts {
    from: salesforce_accounts
    fields: []
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.organization_id} = ${peo_contracts.organization_id} ;;
  }

  join: salesforce_opportunities {
    from: salesforce_opportunities
    fields: []
    type: left_outer
    relationship: one_to_many
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: account_peo_onboarding_manager {
    from: salesforce_users
    fields: [name]
    view_label: "PEO Onboarding Manager"
    relationship: many_to_one
    sql_on: ${salesforce_accounts.peo_obm_id} = ${account_peo_onboarding_manager.user_id} ;;
  }

  join: peo_contract_changelog {
    from: fact_peo_contract_changelog
    relationship: one_to_many
    sql_on: ${peo_contracts.deel_contract_id} = ${peo_contract_changelog.contract_id} ;;
  }

  join: peo_pricing {
    from: peo_pricing
    view_label: "PEO Pricing Fees"
    type: left_outer
    relationship: many_to_one
    sql_on: ${peo_contracts.organization_id} = ${peo_pricing.organization_id} ;;
  }

  join: peo_benefit_windows {
    from: peo_benefit_windows
    relationship: one_to_many
    sql_on: ${peo_contracts.peo_client_id} = ${peo_benefit_windows.peo_client_id} ;;
  }

  join: fact_peo_compliance_document_submissions {
    from: fact_peo_compliance_document_submissions
    relationship: one_to_many
    sql_on: ${peo_contracts.deel_contract_id} = ${fact_peo_compliance_document_submissions.contract_id} ;;
  }

  join: fact_peo_payslip_generation_requests {
    from: fact_peo_payslip_generation_requests
    relationship: one_to_many
    sql_on: ${peo_contracts.peo_contract_id} = ${fact_peo_payslip_generation_requests.peo_contract_id} ;;
  }

  join: peo_variable_compensation {
    from: peo_variable_compensation
    view_label: "PEO Variable Compensation"
    relationship: one_to_many
    sql_on: ${peo_contracts.peo_contract_id} = ${peo_variable_compensation.peo_contract_id} ;;
  }

  join: dim_legal_entity {
    from: dim_legal_entity
    fields: [
      dim_legal_entity.postal_address_city,
      dim_legal_entity.postal_address_province,
      dim_legal_entity.postal_address_province,
      dim_legal_entity.postal_address_street,
      dim_legal_entity.postal_address_zip]
    relationship: one_to_many
    sql_on: ${dim_organization.id} = ${dim_legal_entity.organization_id} ;;
  }

  join: fact_us_tax_registrations {
    from: fact_us_tax_registrations
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${fact_us_tax_registrations.legal_entity_id} ;;
  }

  join: fact_peo_garnishments {
    from: fact_peo_garnishments
    relationship: one_to_many
    sql_on: ${peo_contracts.peo_contract_id} = ${fact_peo_garnishments.peo_contract_id} ;;
  }

}
