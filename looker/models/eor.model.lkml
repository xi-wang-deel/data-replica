connection: "snowflake_analytics"


# Source schema includes

include: "../views/contracts/eor/*/*.view.lkml"
include: "../views/contracts/eor/*/*/*.view.lkml"
include: "/looker/views/contracts/benefits/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/data/*/*master_country_teams.view.lkml"

include: "/looker/views/connectivity/ops_connect/*/*dim_admin_profile_eor_contracts.view.lkml"

include: "/looker/views/core/*/*fact_profile_notes.view.lkml"
include: "/looker/views/core/*/*contract_personal_information.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/*/*dim_user.view.lkml"
include: "/looker/views/core/*/*fact_contract_statuses_history.view.lkml"
include: "/looker/views/core/invoices/*/*fact_hourly_report.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_invoice_attributes.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/deel_hr/time_off/*/*time_off_requests.view.lkml"
include: "/looker/views/deel_hr/time_off/*/*time_off_policies.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/marketing/*/*dim_optimizely_experiments.view.lkml"

include: "/looker/views/fintech/finance/*/*contract_deposits.view.lkml"
include: "/looker/views/fintech/payments/invoices/*/*fact_invoices_payment_cycles.view.lkml"
include: "/looker/views/fintech/payments/invoices/*/*fact_invoice_payments_transactions.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_cycle.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_transactions.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payments_transaction_allocations.view.lkml"
include: "/looker/views/fintech/treasury/*/*fact_treasury_reconciliations.view.lkml"
include: "/looker/views/core/invoices/base/dim_child_invoices.view.lkml"
include: "/looker/views/core/invoices/base/dim_payment_statements.view.lkml"

include: "/looker/views/mobility/mobility_cases/*/*fact_mobility_contract_documents.view.lkml"
include: "/looker/views/mobility/mobility_cases/*/*dim_mobility_document_types.view.lkml"

include: "/looker/views/ops/simplesat/*/*simplesat_hrx_nps_surveys.view.lkml"

include: "/looker/views/payroll/core_payroll/*/*employee_tax_documents.view.lkml"
include: "/looker/views/payroll/global_payroll/*/*dim_gp_employments.view.lkml"
include: "/looker/views/payroll/payroll/*/*payroll_settings_and_schedules.view.lkml"
include: "/looker/views/payroll/payroll/*/*fact_payroll_cycles.view.lkml"
include: "/looker/views/payroll/payroll/*/*fact_payslips.view.lkml"

include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"

include: "/looker/views/onboarding/verifications/*/*fact_background_check_settings.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/salesforce_users.view.lkml"


################
#---EXPLORES---#
################

# BASE EXPLORE, USE FOR EXTENDS

explore: eor_contracts_base {
  from: dim_eor_contracts
  view_name: eor_contracts_base
  view_label: "» EOR Contracts"
  always_filter: {
    filters: [
              is_probable_fake_quote: "No",
              is_internal: "No",
              eor_type: "deel, affiliate",
              is_duplicate: "No"
            ]
  }

  # join: dim_eor_contracts {
  #   view_label: "EOR Contracts Consolidated"
  #   type: left_outer
  #   relationship: one_to_one
  #   sql_on: ${eor_contracts_base.contract_id} = ${dim_eor_contracts.contract_id} ;;
  # }
  join: account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract.account_owner_id} = ${account_owner.user_id} ;;
  }
  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.profile_id} = ${contract.client_profile_id} ;;
  }
  join: contract {
    from: dim_contracts
    type: left_outer
    sql_on: ${eor_contracts_base.contract_id} = ${contract.contract_id} ;;
    relationship: many_to_one
  }
  join: contract_hourly_report {
    from: fact_hourly_report
    type: left_outer
    sql_on: ${eor_contracts_base.contract_id} = ${contract_hourly_report.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_creator {
    from: dim_profile
    type: left_outer
    sql_on: ${contract.creator_profile_id} = ${contract_creator.profile_id} ;;
    relationship: many_to_one
  }
  join: contractor {
    from: dim_profile
    type: left_outer
    sql_on: ${eor_contracts_base.employee_profile_id} = ${contractor.profile_id} ;;
    relationship: many_to_one
  }
  join: country {
    from: dim_country
    type: left_outer
    sql_on: ${eor_contracts_base.eor_country_code} = ${country.alpha_2} ;;
    relationship: many_to_one
  }
  join: employee_contract {
    from: dim_contracts
    type: left_outer
    sql_on: ${eor_contracts_base.employee_contract_id} = ${employee_contract.contract_id} ;;
    relationship: many_to_one
  }
  join: eor_country_data {
    from: dim_eor_country_data
    type: left_outer
    sql_on: ${eor_contracts_base.employment_country} = ${eor_country_data.country_code} and ${eor_contracts_base.country_data_version_id} = ${eor_country_data.country_data_id};;
    relationship: many_to_one
  }

  join: time_off_requests {
    from: time_off_requests
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.employee_profile_id} = ${time_off_requests.requestor_profile_id} ;;
  }
  join: time_off_policies {
    from: time_off_policies
    type: left_outer
    relationship: many_to_many
    fields: [time_off_policies.policy_type]
    sql_on: ${time_off_policies.policy_id} = ${time_off_requests.policy_id} ;;
  }
  join: eor_sow {
    from: fact_eor_sow
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_sow.eor_contract_id} ;;
    relationship: one_to_many
  }
  # join: eor_sow_qes {
  #   from: eor_sow_qes
  #   view_label: "QES details"
  #   type: left_outer
  #   sql_on: ${eor_sow_qes.eor_sow_id} = ${eor_sow.eor_sow_id} ;;
  #   relationship: many_to_one
  # }
  join: eor_country {
    view_label: "Eor"
    from: dim_country
    type: left_outer
    sql_on: ${eor_contracts_base.eor_country_code} = ${eor_country.alpha_2} ;;
    fields: [country]
    relationship: one_to_one
  }
  join: in_previous_payroll {
    type: left_outer
    relationship: one_to_one
    sql_on: ${in_previous_payroll.hourly_report_id} = ${contract_hourly_report.hourly_report_id}
      and ${in_previous_payroll.eor_contract_id} = ${eor_contracts_base.eor_contract_id}
      and ${in_previous_payroll.start_raw} < ${payrolls.start_raw} ;;
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${contract.organization_id} ;;
  }
  join: payrolls {
    from: fact_eor_payrolls
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${payrolls.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: payroll_hourly_report  {
    from: fact_eor_payroll_hourly_report
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id}
      and ${payroll_hourly_report.hourly_report_id} = ${contract_hourly_report.hourly_report_id} ;;
  }
  join: payslips {
    from: fact_payslips
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${payslips.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: eor_adjustment_requests {
    from: eor_adjustment_requests
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_adjustment_requests.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: i9_sections_1 {
    from: i9_sections_1
    view_label: "I9 section 1"
    type: left_outer
    sql_on: ${eor_contracts_base.employee_contract_id} = ${i9_sections_1.contract_id} ;;
    relationship: one_to_many
  }
  join: i9_sections_2 {
    from: i9_sections_2
    view_label: "I9 section 2"
    type: left_outer
    sql_on: ${eor_contracts_base.employee_contract_id} = ${i9_sections_2.contract_id} ;;
    relationship: one_to_many
  }
  join: fact_ba_benefits {
    view_label: "Benefits Admin Contracts"
    type: left_outer
    sql_on: ${fact_ba_benefits.contract_id} = ${eor_contracts_base.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_personal_information {
    from: contract_personal_information
    view_label: "Contract Personal Information"
    type: left_outer
    sql_on: ${contract_personal_information.contract_id} = ${eor_contracts_base.contract_id}  ;;
    relationship: one_to_one
  }
  join: payroll_settings_and_schedules {
    view_label: "EOR Payroll settings and schedules"
    from: payroll_settings_and_schedules
    type: left_outer
    relationship: one_to_many
    sql_on: ${payroll_settings_and_schedules.payroll_legal_entity_id} = ${eor_contracts_base.eor_legal_entity_id}
      and  ${payroll_settings_and_schedules.icp_id} = ${eor_contracts_base.eor_icp_id} ;;
  }

}

# MAIN EXPLORE, USE FOR LOOKS/DASHBOARDS

explore: eor_contracts {
  extends: [eor_contracts_base]
  fields: [
    ALL_FIELDS*

    , -contract.contract_id
    , -deel_mobility_visas.contract_oid
    , -employee_contract.contract_id
    , -i9_sections_1.contract_id
    , -i9_sections_2.contract_id
    , -invoices.contract_id
    , -simplesat_hrx_nps_surveys.contract_id
    , -fact_ba_benefits.contract_id
    , -changes_in_employee_contract_additional_info.contract_id
    , -fact_compliance_docs_validation_logs.contract_id
    , -contract_hourly_report.contract_id
    , -contract_invoice.contract_id
    , -contract_personal_information.contract_id
    , -eor_contract_statuses_history.contract_id
    , -eor_off_cycle_hourly_report.contract_id
    , -eor_off_cycle_invoices.contract_id
    , -eor_off_cycles.contract_id
    , -invoice_hourly_report.contract_id
    , -organization_tags.contract_id
    , -parent_invoices.contract_id
    , -payment_cycles.contract_id
    , -payslips.contract_id

    , -eor_amendment_flows.eor_contract_id
    , -eor_sow.eor_contract_id
    , -employee_tax_documents.eor_contract_id
    , -eor_adjustment_requests.eor_contract_id
    , -eor_compliance_documents.eor_contract_id
    , -eor_contract_history.eor_contract_id
    , -eor_deposit_accruals.eor_contract_id
    , -eor_deposit_refunds.eor_contract_id
    , -eor_redline_requests.eor_contract_id
    , -in_previous_payroll.eor_contract_id
    , -payrolls.eor_contract_id
    , -payslips.eor_contract_id
    , -eor_employee_post_onboarding_tasks.eor_contract_id
    , -fact_eor_employee_onboarding_flows.eor_contract_id

    , -contract.organization_id
    , -contract_invoice.organization_id
    , -dim_legal_entity.organization_id
    , -employee_contract.organization_id
    , -eor_off_cycle_invoices.organization_id
    , -invoices.organization_id
    , -parent_invoices.organization_id
    , -team.organization_id
    , -time_off_requests.organization_id
    , -organization.organization_id
    , -organization_tags.organization_id
    , -simplesat_hrx_nps_surveys.organization_id

    , -eor_off_cycles.invoice_id
    , -contract_hourly_report.invoice_id
    , -contract_invoice.invoice_id
    , -eor_off_cycle_hourly_report.invoice_id
    , -eor_off_cycle_invoices.invoice_id
    , -invoice_hourly_report.invoice_id
    , -invoice_payment_cycles.invoice_id
    , -invoice_payments_transactions.invoice_id
    , -parent_invoices.invoice_id

    , -contract_invoice.team_id
    , -employee_contract.team_id
    , -eor_off_cycle_invoices.team_id
    , -invoices.team_id
    , -parent_invoices.team_id
    , -team.team_id

    , -employee_contract.client_profile_id
    , -contract_invoice.profile_id
    , -eor_off_cycle_invoices.profile_id
    , -invoices.profile_id
    , -parent_invoices.profile_id

    , -invoices.eor_team_id
    , -contract_invoice.eor_team_id
    , -employee_contract.eor_team_id
    , -eor_off_cycle_invoices.eor_team_id
    , -parent_invoices.eor_team_id

    , -in_previous_payroll.hourly_report_id
    , -eor_adjustment_requests.hourly_report_id
    , -eor_off_cycle_hourly_report.hourly_report_id
    , -invoice_hourly_report.hourly_report_id
    , -payroll_hourly_report.hourly_report_id

    , -eor_off_cycle_hourly_report.payment_cycle_id
    , -invoice_hourly_report.payment_cycle_id
    , -invoice_payment_cycles.payment_cycle_id
    , -payment_cycles.payment_cycle_id
    , -payrolls.payment_cycle_id

    , -contract_invoice.contractor_profile_id
    , -employee_tax_documents.contractor_profile_id
    , -eor_off_cycle_invoices.contractor_profile_id
    , -invoices.contractor_profile_id
    , -parent_invoices.contractor_profile_id

    , -employee_contract.account_id
    , -organization.account_id
    , -employee_contract.account_owner_id
    , -eor_amendment_flows.active_eor_sow_id
    , -contract_invoice.automation_rule_id
    , -eor_off_cycle_invoices.automation_rule_id
    , -invoices.automation_rule_id
    , -parent_invoices.automation_rule_id
    , -contract_invoice.autopay_rule_id
    , -eor_off_cycle_invoices.autopay_rule_id
    , -invoices.autopay_rule_id
    , -parent_invoices.autopay_rule_id
    , -client.card_user_id
    , -contract_creator.card_user_id
    , -contractor.card_user_id
    , -contract.client_country_id
    , -employee_contract.client_country_id
    , -contract.client_legal_entity_id
    , -employee_contract.client_legal_entity_id
    , -employee_tax_documents.client_legal_entity_id
    , -eor_contracts_base.client_legal_entity_id
    , -eor_deposit_refunds.client_method_id
    , -fact_ba_benefits.client_selected_plan_id
    , -fact_ba_benefits.client_selected_provider_id
    , -contract.client_user_id
    , -employee_contract.client_user_id
    , -contract_invoice.contractor_tx_id
    , -eor_off_cycle_invoices.contractor_tx_id
    , -invoices.contractor_tx_id
    , -parent_invoices.contractor_tx_id
    , -nationality_country.country_id
    , -organization_country.country_id
    , -resident_country.country_id
    , -employee_contract.creator_profile_id
    , -eor_redline_requests.creator_profile_id
    , -contract.custom_template_id
    , -employee_contract.custom_template_id
    , -contract_hourly_report.deposit_id
    , -eor_off_cycle_hourly_report.deposit_id
    , -invoice_hourly_report.deposit_id
    , -employee_contract_additional_info.employee_contract_id
    , -eor_sow.employee_personal_id
    , -employee_bank_info.employee_profile_id
    , -employee_tax_documents.employee_profile_id
    , -eor_compliance_documents.employee_profile_id
    , -payslips.employee_profile_id
    , -fact_ba_benefits.employee_selected_provider_id
    , -eor_amendment_flows.eor_sow_id
    , -contract_invoice.external_transaction_id
    , -eor_off_cycle_invoices.external_transaction_id
    , -invoices.external_transaction_id
    , -parent_invoices.external_transaction_id
    , -employee_tax_documents.hris_contract_id
    , -contract.hris_profile_id
    , -employee_contract.hris_profile_id
    , -contract.job_title_id
    , -employee_contract.job_title_id
    , -contract_creator.last_organization_id
    , -contractor.last_organization_id
    , -client.last_sf_contact_id
    , -contract_creator.last_sf_contact_id
    , -contractor.last_sf_contact_id
    , -eor_employee_onboarding_logs.onboarding_flow_id
    , -contract.org_country_id
    , -employee_contract.org_country_id
    , -contract_invoice.organization_payment_terms_id
    , -eor_off_cycle_invoices.organization_payment_terms_id
    , -invoices.organization_payment_terms_id
    , -organization.organization_payment_terms_id
    , -parent_invoices.organization_payment_terms_id
    , -team.owner_id
    , -contract_invoice.parent_invoice_id
    , -eor_off_cycle_invoices.parent_invoice_id
    , -invoices.parent_invoice_id
    , -parent_invoices.parent_invoice_id
    , -contract_invoice.payment_method_id
    , -eor_off_cycle_invoices.payment_method_id
    , -invoices.payment_method_id
    , -parent_invoices.payment_method_id
    , -eor_adjustment_requests.payroll_event_id
    , -eor_amendment_flows.payroll_event_id
    , -payroll_hourly_report.payroll_id
    , -payrolls.payroll_id
    , -employee_tax_documents.peo_contract_id
    , -contract_invoice.reactivated_invoice_id
    , -eor_off_cycle_invoices.reactivated_invoice_id
    , -invoices.reactivated_invoice_id
    , -parent_invoices.reactivated_invoice_id
    , -contract_invoice.recipient_legal_entity_id
    , -eor_off_cycle_invoices.recipient_legal_entity_id
    , -invoices.recipient_legal_entity_id
    , -parent_invoices.recipient_legal_entity_id
    , -contract_hourly_report.recurring_report_id
    , -eor_off_cycle_hourly_report.recurring_report_id
    , -invoice_hourly_report.recurring_report_id
    , -contract_hourly_report.remover_profile_id
    , -eor_off_cycle_hourly_report.remover_profile_id
    , -invoice_hourly_report.remover_profile_id
    , -contract_hourly_report.reporter_profile_id
    , -eor_off_cycle_hourly_report.reporter_profile_id
    , -invoice_hourly_report.reporter_profile_id
    , -i9_sections_1.reviewer_id
    , -i9_sections_2.reviewer_id
    , -contract_hourly_report.reviewer_profile_id
    , -eor_adjustment_requests.reviewer_profile_id
    , -eor_off_cycle_hourly_report.reviewer_profile_id
    , -invoice_hourly_report.reviewer_profile_id
    , -contract_invoice.sender_legal_entity_id
    , -eor_off_cycle_invoices.sender_legal_entity_id
    , -invoices.sender_legal_entity_id
    , -parent_invoices.sender_legal_entity_id
    , -contract.seniority_id
    , -employee_contract.seniority_id
    , -eor_amendment_flows.seniority_id
    , -eor_sow.seniority_id
    , -contract_hourly_report.service_report_id
    , -eor_off_cycle_hourly_report.service_report_id
    , -invoice_hourly_report.service_report_id
    , -contract.shield_msa_contract_id
    , -employee_contract.shield_msa_contract_id
    , -contract_invoice.shield_msa_invoice_id
    , -eor_off_cycle_invoices.shield_msa_invoice_id
    , -invoices.shield_msa_invoice_id
    , -parent_invoices.shield_msa_invoice_id
    , -contract.template_id
    , -employee_contract.template_id
    , -contract.termination_id
    , -employee_contract.termination_id
    , -contract.termination_reason_id
    , -employee_contract.termination_reason_id
    , -contract_invoice.transaction_id
    , -eor_off_cycle_invoices.transaction_id
    , -invoices.transaction_id
    , -parent_invoices.transaction_id
    , -client.users_id
    , -contract_creator.users_id
    , -contract.worker_country_id
    , -employee_contract.worker_country_id
    , -employee_contract.worker_profile_id
    , -contract.worker_user_id
    , -employee_contract.worker_user_id
    , -eor_tax_reduction.eor_contract_id
    , -client.poc_type
    , -client.poc_level
    , -client.poc_notes
    , -eor_perfect_onboarding_metric_calculations.contract_oid
  ]

  join: changes_in_employee_contract_additional_info {
    from: fact_employee_contract_additional_info_changes
    type: left_outer
    sql_on: ${eor_contracts_base.employee_contract_id} = ${changes_in_employee_contract_additional_info.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_invoice {
    from: dim_child_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract_hourly_report.invoice_id} = ${contract_invoice.invoice_id} ;;
  }
  join: invoice_attributes {
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract_invoice.invoice_id} = ${invoice_attributes.invoice_id} ;;
  }
  join: employee_bank_info {
    from: dim_employee_bank_info
    type: left_outer
    relationship: one_to_one
    sql_on: ${employee_bank_info.employee_profile_id} = ${eor_contracts_base.employee_profile_id}
      and ${employee_bank_info.status} = 'approved' ;;
  }
  join: employee_contract_additional_info {
    from: dim_employee_contract_additional_info
    type: left_outer
    sql_on: ${eor_contracts_base.employee_contract_id} = ${employee_contract_additional_info.employee_contract_id} ;;
    relationship: one_to_one
  }
  join: eor_compliance_documents {
    from: fact_eor_compliance_documents
    type: left_outer
    sql_on: ${eor_compliance_documents.eor_contract_id} = ${eor_contracts_base.eor_contract_id} ;;
    sql_where: ${eor_compliance_documents.title} not in ('Employee Agreement', 'Proof of employment eligibility') ;;
    relationship: many_to_one
  }
  join: eor_contract_history {
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_contract_history.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: eor_contract_statuses_history {
    from: fact_contract_statuses_history
    type: left_outer
    sql_on: ${eor_contracts_base.contract_id} = ${eor_contract_statuses_history.contract_id} ;;
    relationship: one_to_many
  }
  join: eor_deposit_accruals {
    from: fact_eor_deposit_accruals
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_deposit_accruals.eor_contract_id};;
    relationship: one_to_many
  }
  join: eor_deposit_refunds {
    from: fact_eor_deposit_refunds
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_deposit_refunds.eor_contract_id};;
    relationship: one_to_many
  }
  join: eor_off_cycles {
    from: fact_eor_off_cycles
    type: inner
    relationship: one_to_many
    sql_on: ${eor_contracts_base.contract_id} = ${eor_off_cycles.contract_id} ;;
  }
  join: eor_off_cycle_invoices {
    from: dim_child_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_off_cycles.invoice_id} = ${eor_off_cycle_invoices.invoice_id} ;;
  }
  join: eor_off_cycle_hourly_report {
    from: fact_hourly_report
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_off_cycle_invoices.invoice_id} = ${eor_off_cycle_hourly_report.invoice_id} ;;
  }
  join: invoices {
    from: dim_child_invoices
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.contract_id} = ${invoices.contract_id} ;;
  }
  join: invoice_hourly_report {
    from: fact_hourly_report
    type: left_outer
    sql_on: ${invoices.invoice_id} = ${invoice_hourly_report.invoice_id} ;;
    relationship: one_to_many
  }
  join: invoice_payment_cycles {
    from: fact_invoices_payment_cycles
    type: left_outer
    sql_on: ${invoices.invoice_id} = ${invoice_payment_cycles.invoice_id} ;;
    relationship: one_to_many
  }
  join: nationality_country {
    from: dim_country
    type: left_outer
    sql_on: ${eor_contracts_base.employee_nationality} = ${nationality_country.alpha_2} ;;
    relationship: many_to_one
  }
  join: parent_invoices {
    from: dim_payment_statements
    type: left_outer
    relationship: one_to_many
    sql_on: ${invoices.parent_invoice_id} = ${parent_invoices.invoice_id} ;;
  }
  join: payment_cycles {
    from: fact_payment_cycle
    type: left_outer
    sql_on: ${invoice_payment_cycles.payment_cycle_id} = ${payment_cycles.payment_cycle_id} ;;
    relationship: one_to_many
  }
  join: profile_notes {
    from: fact_profile_notes
    type: left_outer
    sql_on: ${eor_contracts_base.employee_profile_id} = ${profile_notes.profile_id};;
    relationship: one_to_many
  }
  join: profiles {
    from: dim_profile
    type: left_outer
    sql_on: ${eor_contracts_base.organization_id} = ${profiles.last_organization_id};;
    relationship: one_to_many
  }
  join: resident_country {
    from: dim_country
    type: left_outer
    sql_on: ${eor_contracts_base.residential_country} = ${resident_country.alpha_2} ;;
    relationship: many_to_one
  }
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoices.team_id} = ${team.team_id} ;;
  }

  join: reconciliations {
    from: fact_treasury_reconciliations
    view_label: "Treasury Reconciliations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${parent_invoices.invoice_id} = ${reconciliations.deel_platform_id}  ;;
  }

  join: invoice_payments_transactions {
    fields: [] # hiding all fields as view is only useful for joining payment_transactions below
    from: fact_invoice_payments_transactions
    type: left_outer
    relationship: one_to_many
    sql_on: ${parent_invoices.invoice_id} = ${invoice_payments_transactions.invoice_id} ;;
  }

  join: payment_transactions {
    from: fact_payment_transactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoice_payments_transactions.payments_transaction_id} = ${payment_transactions.payment_transaction_id} ;;
  }

  join: fact_payments_transaction_allocations {
      from: fact_payments_transaction_allocations
      type: left_outer
      relationship: one_to_many
      sql_on: ${payment_transactions.payment_transaction_id} = ${fact_payments_transaction_allocations.payments_transaction_id};;
  }

  join: eor_employee_onboarding_logs {
    from: fact_eor_employee_onboarding_logs
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_employee_onboarding_logs.onboarding_flow_id} = ${eor_contracts_base.onboarding_onboarding_id} ;;
  }
  join: eor_employee_onboarding_escalations {
    from: eor_employee_onboarding_escalations
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_employee_onboarding_escalations.resolution_event_id} = ${eor_employee_onboarding_logs.unique_key} ;;
  }
  join: organization_country {
    from: dim_country
    type: left_outer
    sql_on: coalesce(${organization.billing_country_code}, ${organization.legal_entity_country_code}) = ${organization_country.alpha_2};;
    relationship: many_to_one
  }
  join: organization_tags {
    from: fact_admin_tags
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${organization_tags.organization_id} ;;
  }
  join: contract_deposits {
    from: contract_deposits
    type: left_outer
    sql_on:
      ${eor_contracts_base.contract_id} = ${contract_deposits.contract_id}
      and ${contract_deposits.type} = 'eor' ;;
    relationship: one_to_one
  }
  join: simplesat_hrx_nps_surveys {
    from: simplesat_hrx_nps_surveys
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.customer_email} = ${contractor.email} ;;
    relationship: many_to_one
  }
  join: master_country_teams {
    from: master_country_teams
    type: left_outer
    sql_on: ${eor_contracts_base.employment_country}::text = ${master_country_teams.country_code}::text ;;
    relationship: many_to_one
  }
  join: employee_tax_documents {
    from: employee_tax_documents
    view_label: "Employee Tax Document Info"
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${employee_tax_documents.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: eor_employee_post_onboarding_tasks {
    from: eor_employee_post_onboarding_tasks
    view_label: "Post onboarding tasks"
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_employee_post_onboarding_tasks.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: dim_legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
  join: deel_mobility_visas {
    from: fact_mobility_contract_documents
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.contract_oid} = ${deel_mobility_visas.contract_oid} ;;
  }
  join: dim_mobility_document_types {
    from: dim_mobility_document_types
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visas.document_type_id} = ${dim_mobility_document_types.document_type_id} ;;
  }
  join: eor_amendment_flows {
    from: eor_amendment_flows
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_sow.eor_sow_id} = ${eor_amendment_flows.eor_sow_id} ;;
  }
  join: eor_amendment_flow_items {
    from: eor_amendment_flow_items
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_amendment_flows.amendment_id} = ${eor_amendment_flow_items.amendment_flow_id} ;;
  }
  join: eor_redline_requests {
    from: eor_redline_requests
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_redline_requests.eor_contract_id} ;;
  }
  join: salesforce_accounts {
    from: salesforce_accounts
    type: left_outer
    fields: [account_mobility_solutions_consultant_id]
    relationship: one_to_one
    sql_on: ${salesforce_accounts.organization_id} = ${eor_contracts_base.organization_id} ;;
  }
  join: salesforce_opportunities {
    from: salesforce_opportunities
    view_label: "Salesforce Opportunities"
    type: left_outer
    fields: [opportunity_lead_source]
    relationship: one_to_many
    sql_on: ${salesforce_accounts.account_id} = ${salesforce_opportunities.account_id} ;;
  }
  join: fact_compliance_docs_validation_logs {
    view_label: "Compliance Docs Validation Logs"
    relationship: one_to_many
    sql_on: ${fact_compliance_docs_validation_logs.contract_id} = ${eor_contracts_base.employee_contract_id} ;;
  }
  join: fact_eor_sow_start_date_changes {
    view_label: "Start Date changes"
    relationship: one_to_many
    sql_on: ${fact_eor_sow_start_date_changes.eor_contract_id} = ${eor_contracts_base.eor_contract_id} ;;
  }
  join: eor_tax_reduction {
    view_label: "EOR Tax Reduction"
    relationship: one_to_one
    sql_on: ${eor_tax_reduction.eor_contract_id} = ${eor_contracts_base.eor_contract_id} ;;
  }
  join: eor_employment_verification_letter_requests {
    view_label: "EOR Employment Verification Letter requests"
    relationship: one_to_many
    sql_on: ${eor_employment_verification_letter_requests.eor_contract_id} = ${eor_contracts_base.eor_contract_id} ;;
  }
  join: eor_contract_templates {
    view_label: "EOR Contract Templates"
    relationship: one_to_one
    sql_on: ${eor_contract_templates.template_id} = ${eor_contracts_base.ea_template_id} ;;
  }
  join: eor_termination_next_employer_trackers {
    view_label: "EOR Take Deel to Your Next Employer"
    relationship: one_to_one
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_termination_next_employer_trackers.eor_contract_id} ;;
  }
  join: fact_background_check_settings {
    view_label: "BGC Settings"
    relationship: many_to_many
    sql_on: ${eor_contracts_base.organization_id} = ${fact_background_check_settings.organization_id} and ${eor_contracts_base.created_at_date} > ${fact_background_check_settings.created_at_date};;
  }
  join: dim_ba_benefit_providers_per_country {
    view_label: "Benefits providers per country"
    relationship: one_to_many
    sql_on: ${dim_ba_benefit_providers_per_country.legal_entity_id} = ${eor_contracts_base.eor_legal_entity_id} ;;
  }
  join: dim_ba_benefit_providers {
    view_label: "Benefit providers (employee selected)"
    relationship: one_to_many
    sql_on: ${dim_ba_benefit_providers.ba_benefit_provider_id} = ${fact_ba_benefits.employee_selected_provider_id} ;;
  }
  join: csm {
    view_label: "CSM"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${csm.user_id} ;;
  }
  join: csm_manager {
    view_label: "CSM Manager"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${csm.manager_id} = ${csm_manager.user_id} ;;
  }
  join: fact_eor_offboarding_cost_calculations {
    from: fact_eor_offboarding_cost_calculations
    view_label: "EOR Offboarding Cost Calculations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${fact_eor_offboarding_cost_calculations.eor_contract_id} ;;
  }
  join: dim_admin_profile_eor_contracts {
    from: dim_admin_profile_eor_contracts
    view_label: "EOR Admin Profiles Contracts"
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${dim_admin_profile_eor_contracts.eor_contract_id} ;;
  }
  join: dim_optimizely_experiments_worker {
    from: dim_optimizely_experiments
    view_label: "Optimizely Experiments - Workers"
    type: left_outer
    sql_on: ${contract.worker_profile_id} = ${dim_optimizely_experiments_worker.profile_id} and ${dim_optimizely_experiments_worker.profile_category} = 'worker';;
    relationship: one_to_one
  }
  join: dim_optimizely_experiments_clients {
    from: dim_optimizely_experiments
    view_label: "Optimizely Experiments - Clients"
    type: left_outer
    sql_on: ${contract.client_profile_id} = ${dim_optimizely_experiments_clients.profile_id} and ${dim_optimizely_experiments_clients.profile_category} = 'client' ;;
    relationship: one_to_one
  }
  join: fact_eor_employee_onboarding_flows {
    from: fact_eor_employee_onboarding_flows
    view_label: "EOR Employee Onboarding Flows"
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_contracts_base.eor_contract_id} = ${fact_eor_employee_onboarding_flows.eor_contract_id} ;;
  }
  join: eor_perfect_onboarding_metric_calculations {
    from: eor_perfect_onboarding_metric_calculations
    view_label: "EOR Employee Perfect Onboarding"
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_contracts_base.contract_oid} = ${eor_perfect_onboarding_metric_calculations.contract_oid} ;;
  }
  join: dim_eor_contract_copyright_tax_relief_documents {
    from: dim_eor_contract_copyright_tax_relief_documents
    view_label: "EOR Copyright Tax Relief Documents"
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_contracts_base.eor_contract_id} = ${dim_eor_contract_copyright_tax_relief_documents.eor_contract_id} ;;
  }
  join: dim_dfsworkplace_arrangements {
    from:  dim_dfsworkplace_arrangements
    view_label: "DFS Workfplace Arrangements"
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.contract_id} = ${dim_dfsworkplace_arrangements.contract_id} ;;
  }
}

explore: eor_contracts_expected_to_start_aggregated {
  from: agg_eor_contracts_expected_to_start
  view_label: "» EOR Contracts Expected to Start Aggregated"
}

explore: eor_employee_data_management_templates{
  from: dim_employee_data_management_templates
  label: "Templates and Data Points"
  view_label: "» Templates and Data Points"
}

explore: eor_quote_validation_logs {
  from: eor_quote_validation_logs
  label: "EOR Quote Validation logs"

  join: eor_quote_validation_logs_cte {
    view_label: "Eor Quote Validation Logs"
    from: eor_quote_validation_logs_cte
    type: left_outer
    sql_on: ${eor_quote_validation_logs.concat} = ${eor_quote_validation_logs_cte.concat} ;;
    relationship: one_to_one
  }
}

explore: eor_incorrect_quote_validation_reports {
  from: eor_incorrect_quote_validation_reports
  label: "EOR Quote feedback from clients"
}

explore: eor_overlapping_contracts {
  from: eor_overlapping_contracts
  view_label: "» EOR Overlapping contracts"

  join: eor_contracts_first {
    view_label: "EOR First Contracts"
    from: dim_eor_contracts
    fields: [
      organization_name,
      organization_id,
      employee_contract_admin_dash_link,
      employment_country_name,
      employment_country,
      employee_legal_name,
      employee_email
    ]
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_overlapping_contracts.first_contract_id} = ${eor_contracts_first.contract_id} ;;
  }

  join: eor_contracts_second {
    view_label: "EOR Second Contracts"
    from: dim_eor_contracts
    fields: [
      organization_name,
      organization_id,
      employee_contract_admin_dash_link,
      employment_country_name,
      employment_country,
      employee_legal_name,
      employee_email
    ]
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_overlapping_contracts.second_contract_id} = ${eor_contracts_second.contract_id} ;;
  }

  join: organization_first {
    view_label: "EOR First Contracts"
    from: dim_organization
    type: left_outer
    fields: [
      billing_country_code,
      legal_entity_country_code,
      industry
    ]
    relationship: many_to_one
    sql_on: ${organization_first.id} = ${eor_contracts_first.organization_id} ;;
  }

  join: organization_second {
    view_label: "EOR Second Contracts"
    from: dim_organization
    type: left_outer
    fields: [
      billing_country_code,
      legal_entity_country_code,
      industry
    ]
    relationship: many_to_one
    sql_on: ${organization_second.id} = ${eor_contracts_second.organization_id} ;;
  }
}

explore: eor_contract_templates {
  from: eor_contract_templates
  label: "EOR Template Manager"
  description: "This explore contains information about the Template Manager, an internal system that Legal/HRX team use to draft and publish internal templates like EOR EA and MSA."
}

explore: eor_amendment_settings {
  from: eor_amendment_settings
  label: "EOR Amendment Settings"
}

explore: eor_amendment_settings_changelog_snapshot {
  label: "EOR Amendment Settings Log"
  view_label: "» EOR Amendment Settings Log"
}

explore: eor_template_redline_requests {
  label: "EOR Template Redline Requests"
  view_label: "» Template Redline Requests"

  join: dim_organization {
    view_label: "Creator Organization"
    relationship: many_to_one
    sql_on: ${eor_template_redline_requests.creator_organization_id} = ${dim_organization.organization_id};;
    fields: [dim_organization.company_name, dim_organization.admin_org_link, dim_organization.eor_contracts_active,
            dim_organization.total_eor_contracts_ever]
  }
}

explore: eor_contract_entity_movements {
  fields: [
    ALL_FIELDS*
    , -dim_eor_contracts.count_onboardings_with_delayed_start_date
  ]
  label: "EOR Contract Entity Movements"
  view_label: "» Contract Entity Movements"
  join: dim_organization {
    view_label: "Organization"
    relationship: many_to_one
    sql_on: ${eor_contract_entity_movements.organization_id} = ${dim_organization.organization_id};;
    fields: [dim_organization.company_name, dim_organization.admin_org_link, dim_organization.eor_contracts_active,
      dim_organization.total_eor_contracts_ever]
  }
  join: dim_eor_contracts {
    view_label: "EOR Contract"
    relationship: many_to_one
    sql_on: ${eor_contract_entity_movements.eor_contract_id} = ${dim_eor_contracts.eor_contract_id};;
    # fields: [dim_organization.company_name, dim_organization.admin_org_link, dim_organization.eor_contracts_active,
    #   dim_organization.total_eor_contracts_ever]
  }
}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}

named_value_format: million_thousand_value_format {
  value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
}

named_value_format: negative_million_thousand_value_format {
  value_format: "[<=1000000]0.00,,\"M\";[<=1000]0,\"K\";0"
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
