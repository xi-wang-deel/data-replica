connection: "snowflake_analytics"

# Source schema includes



# Specific other schemas includes, order alphabetically
# Direct contracts views:
include: "/looker/views/contracts/base/contract_movements_monthly.view.lkml"
include: "/looker/views/contracts/refined/+contract_movements_monthly.view.lkml"
include: "/looker/views/contracts/base/deel_service_reports.view.lkml"
include: "/looker/views/contracts/base/dim_contract_draft_quotes.view.lkml"
include: "/looker/views/contracts/base/dim_contract_transitions.view.lkml"
include: "/looker/views/contracts/contractors/base/dim_ai_sow_generation.view.lkml"
include: "/looker/views/contracts/contractors/base/dim_ic_contracts.view.lkml"
include: "/looker/views/contracts/contractors/base/fact_retention_ic_contracts_monthly.view.lkml"
include: "/looker/views/contracts/contractors/base/ic_contract_terminations.view.lkml"
include: "/looker/views/core/base/dim_contracts.view.lkml"
include: "/looker/views/core/base/fact_contracts_activity.view.lkml"
include: "/looker/views/core/refined/+dim_contracts.view.lkml"
include: "/looker/views/core/refined/+fact_contracts_activity.view.lkml"
include: "/looker/views/contracts/contractors/base/ic_invoicing_policies.view.lkml"

# Supporting views for joins:
include: "/looker/views/contracts/benefits/base/fact_ba_change_report.view.lkml"
include: "/looker/views/contracts/eor/base/dim_eor_contracts.view.lkml"
include: "/looker/views/contracts/eor/countries/base/dim_core_ops_country_owner.view.lkml"
include: "/looker/views/contracts/eor/documents/base/i9_sections_1.view.lkml"
include: "/looker/views/contracts/eor/documents/base/i9_sections_2.view.lkml"
include: "/looker/views/contracts/eor/refined/+dim_eor_contracts.view.lkml"
include: "/looker/views/contracts/eor/misc/base/dim_dfsworkplace_arrangements.view.lkml"
include: "/looker/views/core/base/contract_personal_information.view.lkml"
include: "/looker/views/core/base/dim_hris_profiles.view.lkml"
include: "/looker/views/core/base/dim_legal_entity.view.lkml"
include: "/looker/views/core/refined/+dim_legal_entity.view.lkml"
include: "/looker/views/core/base/dim_organization.view.lkml"
include: "/looker/views/core/base/dim_profile.view.lkml"
include: "/looker/views/core/invoices/base/fact_hourly_report.view.lkml"
include: "/looker/views/core/invoices/base/fact_invoices.view.lkml"
include: "/looker/views/core/base/fact_saas_fees.view.lkml"
include: "/looker/views/core/base/fact_work_statements.view.lkml"
include: "/looker/views/core/utilities/base/dim_country.view.lkml"
include: "/looker/views/deel_growth/marketing/base/dim_optimizely_experiments.view.lkml"
include: "/looker/views/fintech/finance/base/contract_deposits.view.lkml"
include: "/looker/views/fintech/payments/base/fact_payment_cycle.view.lkml"
include: "/looker/views/ops/admin/base/dim_country_assignments.view.lkml"
include: "/looker/views/ops/admin/refined/+dim_country_assignments.view.lkml"
include: "/looker/views/ops/admin/base/dim_entity_assignments.view.lkml"
include: "/looker/views/ops/admin/refined/+dim_entity_assignments.view.lkml"
include: "/looker/views/payroll/global_payroll/base/dim_gp_entities.view.lkml"
include: "/looker/views/payroll/payroll/base/dim_payroll_employments.view.lkml"
include: "/looker/views/payroll/payroll/base/dim_payroll_entities.view.lkml"
include: "/looker/views/payroll/payroll/derived/derived_prms_capacity.view.lkml"
include: "/looker/views/platform/base/fact_admin_tags.view.lkml"
include: "/looker/views/core/invoices/base/dim_child_invoices.view.lkml"


################
#---EXPLORES---#
################

explore: contract_movements_monthly {
  label: "» Contract movements"
  join: organization {
    from: dim_organization
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract_movements_monthly.organization_id} = ${organization.id} ;;
  }
}

explore: deel_service_reports {
  label: "Service Reports"
  view_label: "Service Reports"

  join: fact_hourly_report {
    view_label: "Hourly Report"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_service_reports.servicereports_id} = ${fact_hourly_report.service_report_id} ;;
  }

  join: fact_payment_cycle {
    view_label: "Payment Cycle"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_hourly_report.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
  }

  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_service_reports.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_invoices {
    from: dim_child_invoices
    view_label: "Invoices"
    fields: [fact_invoices.conversion_rate]
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_service_reports.invoice_id} = ${fact_invoices.invoice_id} ;;
  }
}

explore: dim_contract_transitions {
  view_label: "» Contract Transitions"
}

explore: dim_contract_draft_quotes {
  view_label: "» Draft Quotes"
}

explore: dim_ic_contracts {
  view_label: "» IC Contracts"
  always_filter: {
    filters: [
      is_likely_fake_contract: "No"
    ]
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_ic_contracts.organization_id} = ${organization.id} ;;
    fields: [
      organization.first_contract_activated_at_date,
      organization.first_contract_activated_at_month,
      organization.first_contract_activated_at_quarter,
      organization.first_contract_activated_at_time,
      organization.first_contract_activated_at_week,
      organization.first_contract_activated_at_year,
      organization.created_at_date,
      organization.created_at_month,
      organization.created_at_quarter,
      organization.created_at_week,
      organization.created_at_year,
      organization.is_whitelabel_enabled,
      organization.has_reseller_tag
      ]
  }
  join: profiles_via_invited_client_email {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_ic_contracts.invited_client_email} = ${profiles_via_invited_client_email.email} ;;
    fields: [
      profiles_via_invited_client_email.profile_type,
      profiles_via_invited_client_email.created_raw,
      profiles_via_invited_client_email.created_date
    ]
  }
  join: dim_hris_profiles {
    from:  dim_hris_profiles
    type: left_outer
    fields: [has_active_manager, has_active_direct_reports, is_department_filled, external_id]
    relationship: one_to_many
    sql_on: ${dim_ic_contracts.hris_profile_id} = ${dim_hris_profiles.hris_profile_id} ;;
  }
  join: fact_retention_ic_contracts_monthly {
    from: fact_retention_ic_contracts_monthly
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_ic_contracts.contract_id} = ${fact_retention_ic_contracts_monthly.contract_id} ;;
  }

}

explore: ic_contract_terminations {
  view_label: "» IC Contract Terminations"
}

explore: dim_contracts {
  view_label: "» Dim Contracts"
  always_filter: {
    filters: [
      is_likely_fake_contract: "No"
    ]
  }
  fields: [
    ALL_FIELDS*,
    -client.job_title,
    -client.legal_company_name,
    -contract_hourly_report_reporter_profile.job_title,
    -contract_hourly_report_reporter_profile.legal_company_name,
    -contract_hourly_report.contract_id,
    -contract_personal_information.contract_id,
    -contract_personal_information.contract_type,
    -contract_personal_information.job_title,
    -fact_ba_change_report.contract_id,
    -fact_ba_change_report.contract_oid,
    -fact_ba_change_report.contract_type,
    -fact_ba_change_report.job_title,
    -fact_saas_fees.contract_id,
    -fact_saas_fees.organization_id,
    -i9_sections_1.contract_id,
    -i9_sections_2.contract_id,
    -organization.account_csm_segment,
    -organization.account_id,
    -organization.account_name,
    -organization.company_segment,
    -organization.csm_email,
    -organization.industry,
    -organization.legal_company_name_clean,
    -organization.legal_company_name,
    -organization.legal_entity_country_code,
    -organization.organization_id,
    -work_statements.client_signature,
    -work_statements.contract_id,
    -worker.job_title,
    -worker.legal_company_name
  ]
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${organization.id} ;;
  }
  join: client {
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.client_profile_id} = ${client.profile_id} ;;
  }
  join: worker {
    view_label: "Worker Profile"
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.worker_profile_id} = ${worker.profile_id};;
  }
  join: client_profile {
    from:  dim_profile
    type: left_outer
    fields: [email, first_client_invoice_date, last_email_login_date, email_onboarded_date]
    relationship: many_to_one
    sql_on: ${dim_contracts.client_profile_id} = ${client_profile.profile_id} ;;
  }
  join: contract_hourly_report {
    from: fact_hourly_report
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${contract_hourly_report.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_hourly_report_reporter_profile {
    from: dim_profile
    type: left_outer
    sql_on: ${contract_hourly_report.reporter_profile_id} = ${contract_hourly_report_reporter_profile.profile_id} ;;
    relationship: many_to_one
  }
  join: work_statements {
    from: fact_work_statements
    sql_on: ${dim_contracts.contract_id} = ${work_statements.contract_id} ;;
    relationship: one_to_many
  }
  join: fact_saas_fees {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} =  ${fact_saas_fees.organization_id}
      or ${dim_contracts.team_id} =  ${fact_saas_fees.team_id};;
  }
  join: contract_deposits {
    from: contract_deposits
    type: left_outer
    sql_on:
      ${dim_contracts.contract_id} = ${contract_deposits.contract_id};;
    relationship: one_to_one
  }
  join: i9_sections_1 {
    from: i9_sections_1
    view_label: "I9 section 1"
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${i9_sections_1.contract_id} ;;
    relationship: one_to_many
  }
  join: i9_sections_2 {
    from: i9_sections_2
    view_label: "I9 section 2"
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${i9_sections_2.contract_id} ;;
    relationship: one_to_many
  }
  join: fact_ba_change_report {
    from: fact_ba_change_report
    view_label: "BA Change Report"
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${fact_ba_change_report.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_personal_information {
    from: contract_personal_information
    view_label: "Contract Personal Information"
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${contract_personal_information.contract_id} ;;
    relationship: one_to_one
  }
  join: dim_optimizely_experiments_worker {
    from: dim_optimizely_experiments
    view_label: "Optimizely Experiments - Workers"
    type: left_outer
    sql_on: ${dim_contracts.worker_profile_id} = ${dim_optimizely_experiments_worker.profile_id} and ${dim_optimizely_experiments_worker.profile_category} = 'worker';;
    relationship: one_to_one
  }
  join: dim_optimizely_experiments_clients {
    from: dim_optimizely_experiments
    view_label: "Optimizely Experiments - Clients"
    type: left_outer
    sql_on: ${dim_contracts.client_profile_id} = ${dim_optimizely_experiments_clients.profile_id} and ${dim_optimizely_experiments_clients.profile_category} = 'client' ;;
    relationship: one_to_one
  }
  join: dim_hris_profiles {
    from:  dim_hris_profiles
    type: left_outer
    fields: [has_active_manager, has_active_direct_reports, is_department_filled, external_id]
    relationship: one_to_many
    sql_on: ${dim_contracts.hris_profile_id} = ${dim_hris_profiles.hris_profile_id} ;;
  }
  join: dim_dfsworkplace_arrangements {
    from:  dim_dfsworkplace_arrangements
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_contracts.contract_id} = ${dim_dfsworkplace_arrangements.contract_id} ;;
  }
}

explore: contracts_activity {

# default to having internal deel eors excluded.
  sql_always_where: ${contracts_activity.eor_is_internal} is null or ${contracts_activity.eor_is_internal} = false;;
  always_filter: {
    filters: [
      contracts_activity.is_active_on_date: "yes",
      is_likely_fake_contract: "No"
    ]
  }
  from: fact_contracts_activity
  view_label: "» Contracts Activity"

  join: employment_country {
    from: dim_country
    type: left_outer
    sql_on: ${contracts_activity.eor_employment_country} = ${employment_country.alpha_2} ;;
    relationship: many_to_one
  }
  join: organization {
    from: dim_organization
    type: left_outer
    sql_on: ${contracts_activity.organization_id} = ${organization.id} ;;
    relationship: many_to_one
  }
  join: country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.country} = ${country.alpha_2} ;;
  }
  join: hiring_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.hiring_country} = ${hiring_country.alpha_2} ;;
  }
  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.client_profile_id} = ${client.profile_id} ;;
  }
  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.worker_profile_id} = ${contractor.profile_id} ;;
  }
  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [contract_id, actual_start_date, sum_revenue_usd, employment_country, employee_legal_name, employee_email, eor_contract_id, employment_type]
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }
  join: contract {
    from: dim_contracts
    type: left_outer
    sql_on: ${contracts_activity.contract_id} = ${contract.contract_id} ;;
    relationship: one_to_one
  }
  join: employee_contract {
    from: dim_contracts
    type: left_outer
    sql_on: ${dim_eor_contracts.employee_contract_id} = ${employee_contract.contract_id} ;;
    relationship: one_to_one
  }
  join: core_ops_country_owner {
    from: dim_core_ops_country_owner
    type: left_outer
    sql_on: ${core_ops_country_owner.country_code}::text = ${dim_eor_contracts.employment_country} ;;
    relationship: one_to_many
  }

  join: dim_country_assignments {
    from: dim_country_assignments
    view_label: "Country Teams"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_country_assignments.country_code} = ${contracts_activity.country} ;;
  }

  join: dim_entity_assignments {
    from: dim_entity_assignments
    view_label: "Entity Teams"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${dim_payroll_employments.payroll_legal_entity_id} ;;
  }

  join: dim_payroll_employments {
    from: dim_payroll_employments
    view_label: "Payroll Employments"
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.contract_oid} = ${dim_payroll_employments.contract_oid} ;;
  }

  join: dim_legal_entity {
    from: dim_legal_entity
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.legal_entity_id} = ${dim_payroll_employments.payroll_legal_entity_id} ;;
  }

  join: dim_gp_entities {
    from: dim_gp_entities
    view_label: "Global Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_payroll_employments.payroll_legal_entity_id} ;;
  }

  join: prm_capacity {
    from: derived_prms_capacity
    view_label: "PRM Capacity"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_country_assignments.admin_profile_id} = ${prm_capacity.admin_profile_id} ;;
  }

  join: fact_admin_tags {
    from: fact_admin_tags
    view_label: "Organizations Tags"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: dim_payroll_entities {
    from: dim_payroll_entities
    view_label: "Payroll Settings"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payroll_employments.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id}  ;;
    fields: [payroll_region, payroll_subregion, payroll_region_tier]
  }

  join: dim_hris_profiles {
    from: dim_hris_profiles
    view_label: "HRIS Profiles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts_activity.hris_profile_id} = ${dim_hris_profiles.hris_profile_id}  ;;
  }

  join: credit_scores {
    from: dim_legal_entity
    view_label: "Legal Entities Credit Scores"
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_scores.legal_entity_id} = ${contracts_activity.client_legal_entity_id} ;;
    fields: [credit_scores.credit_score, credit_scores.credit_score_cleaned, credit_scores.credit_limit, credit_scores.credit_limit_currency, credit_scores.credit_score_created_date, credit_scores.credit_score_created_month, credit_scores.credit_score_updated_date, credit_scores.credit_score_updated_month]
  }
}

explore: dim_ai_sow_generation {
  label: "AI SOW Generation"
  view_label: "» AI SOW Generation"
  join: dim_ic_contracts {
    type: left_outer
    sql_on: ${dim_ai_sow_generation.contract_id} = ${dim_ic_contracts.contract_id} ;;
    relationship: many_to_one
    fields: [dim_ic_contracts.contract_oid]
  }
  join: organization {
    from: dim_organization
    type: left_outer
    sql_on: ${dim_ic_contracts.organization_id} = ${organization.id} ;;
    relationship: many_to_one
    fields: [organization.company_name]
  }
}

explore: ic_invoicing_policies {
  label: "IC Invoicing Policies"
  view_label: "» IC Invoicing Policies"
  join: organization {
    from: dim_organization
    type: left_outer
    sql_on: ${ic_invoicing_policies.organization_id} = ${organization.id} ;;
    relationship: many_to_one
    fields: [organization.company_name]
  }
}


#####################
#---VALUE FORMATS---#
#####################

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
