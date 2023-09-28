connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_deel_employment/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_mobility/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../models/eor.model.lkml"
include: "../views/dbt_treasury/*.view.lkml"
include: "../views/dbt_treasury/*/*.view.lkml"
include: "../views/dbt_payments/*.view.lkml"
include: "../views/dbt_product/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_product/core_payroll/base/*.view.lkml"


################
#---EXPLORES---#
################

# BASE EXPLORE, USE FOR EXTENDS

explore: eor_contracts_base {
  from: fact_eor_contracts
  view_name: eor_contracts_base
  view_label: "EOR Contracts"

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract.owner_id} = ${account_owner.user_id} ;;
  }
  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.profile_id} = ${contract.client_profile_id} ;;
  }
  join: contract {
    from: fact_contracts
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
    sql_on: ${eor_contracts_base.employment_country} = ${country.alpha_2} ;;
    relationship: many_to_one
  }
  join: country_employer_checks {
    from: fact_country_employer_checks
    type: left_outer
    sql_on: ${country_employer_checks.eor_contract_id} =  ${eor_contracts_base.eor_contract_id} ;;
    relationship: many_to_one
  }
  join: employee_contract {
      from: fact_contracts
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
  join: eor_termination_flows {
    from: eor_termination_flows
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_termination_flows.eor_contract_id}
      and ${eor_termination_flows.status} != 'CANCELLED' ;;
    relationship: one_to_many
  }
  join: eor_time_offs {
    from: fact_eor_time_offs
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_time_offs.eor_contract_id} or ${contract.contract_id} = ${eor_time_offs.contract_id};;
  }
  join: eor_sow {
    from: fact_eor_sow
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_sow.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: eor_sow_qes {
    from: eor_sow_qes
    view_label: "QES details"
    type: left_outer
    sql_on: ${eor_sow_qes.eor_sow_id} = ${eor_sow.eor_sow_id} ;;
    relationship: many_to_one
  }
  join: eor_amendment_timestamps {
    from: eor_amendment_timestamps
    type: left_outer
    sql_on:  ${eor_sow.eor_sow_id} = ${eor_amendment_timestamps.eor_sow_id} ;;
    relationship: one_to_one
  }
  join: eor {
    from: dim_eors
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_contracts_base.eor_id} = ${eor.eor_id} ;;
  }
  join: eor_contract_benefits {
    from:  fact_eor_contract_benefits
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_contract_benefits.eor_contract_id} ;;
    relationship: many_to_one
  }
  join: benefit_provider {
    from: dim_benefit_providers
    type: left_outer
    sql_on: ${benefit_provider.benefit_provider_id} = ${eor_contract_benefits.client_selected_provider_id} ;;
    relationship: many_to_one
  }
  join: provider_plan {
    from: dim_provider_plans
    type: left_outer
    sql_on: ${eor_contract_benefits.client_selected_plan_id} = ${provider_plan.provider_plan_id} ;;
    relationship: many_to_one
  }
  join: benefit {
    from: dim_benefits
    type: left_outer
    sql_on: ${benefit.benefit_id} = ${benefit_provider.benefit_id} ;;
    relationship: many_to_one
  }
  join: provider_plan_employee_selection {
    from: dim_provider_plans
    type: left_outer
    sql_on: ${eor_contract_benefits.employee_selected_plan_id} = ${provider_plan_employee_selection.provider_plan_id} ;;
    relationship: many_to_one
  }
  join: benefit_provider_employee_selection {
    from: dim_benefit_providers
    type: left_outer
    sql_on: ${provider_plan_employee_selection.benefit_provider_id} = ${benefit_provider_employee_selection.benefit_provider_id} ;;
    relationship: many_to_one
  }
  join: benefit_employee_selection {
    from: dim_benefits
    type: left_outer
    sql_on: ${benefit_employee_selection.benefit_id} = ${benefit_provider_employee_selection.benefit_id} ;;
    relationship: many_to_one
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
  join: eor_termination_upsell {
    from: fact_eor_termination_upsell
    type: left_outer
    sql_on: ${eor_termination_upsell.contract_oid} =  ${contract.contract_oid} ;;
    relationship: many_to_one
  }
  join: fact_ba_benefits {
    view_label: "Benefits Admin Contracts"
    type: left_outer
    sql_on: ${fact_ba_benefits.contract_id} = ${eor_contracts_base.contract_id} ;;
    relationship: one_to_many
  }

}

# MAIN EXPLORE, USE FOR LOOKS/DASHBOARDS

explore: eor_contracts {
  extends: [eor_contracts_base]

  join: changes_in_employee_contract_additional_info {
    from: fact_employee_contract_additional_info_changes
    type: left_outer
    sql_on: ${eor_contracts_base.employee_contract_id} = ${changes_in_employee_contract_additional_info.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_invoice {
    from: fact_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract_hourly_report.invoice_id} = ${contract_invoice.invoice_id} ;;
  }
  join: derived_active_nondeel_country_count {
    type: left_outer
    sql_on: ${eor_contracts_base.employment_country} = ${derived_active_nondeel_country_count.employment_country} ;;
    relationship: many_to_one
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
  join: employee_contract_statuses_history {
    from: fact_contract_statuses_history
    type: left_outer
    sql_on: ${employee_contract.contract_id} = ${employee_contract_statuses_history.contract_id} ;;
    relationship: one_to_many
  }
  join: eor_compliance_documents {
    from: fact_eor_compliance_documents
    type: left_outer
    sql_on: ${eor_compliance_documents.eor_contract_id} = ${eor_contracts_base.eor_contract_id} ;;
    sql_where: ${eor_compliance_documents.title} not in ('Employee Agreement', 'Proof of employment eligibility') and ${eor_compliance_documents.is_obsolete} = 'No' ;;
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
  join: eor_deposit_refund_invoice_status {
    from: fact_invoices
    type: left_outer
    relationship: one_to_one
    fields: [status]
    sql_on: ${eor_deposit_refund_invoice_status.invoice_id} = ${eor_deposit_refunds.refund_invoice_id} ;;
  }
  join: eor_off_cycles {
    from: fact_eor_off_cycles
    type: inner
    relationship: one_to_many
    sql_on: ${eor_contracts_base.contract_id} = ${eor_off_cycles.contract_id} ;;
  }
  join: eor_off_cycle_invoices {
    from: fact_invoices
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
    from: fact_invoices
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
  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoices.team_id} = ${saas_fees_details.team_id}
      and ${invoices.created_date} >= ${saas_fees_details.trial_end_date};;
  }
  join: nationality_country {
    from: dim_country
    type: left_outer
    sql_on: ${eor_contracts_base.employee_nationality} = ${nationality_country.alpha_2} ;;
    relationship: many_to_one
  }
  join: parent_invoices {
    from: fact_invoices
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
  join: refund_client_method {
    from:  dim_client_method
    type:  left_outer
    sql_on: ${eor_contracts_base.refund_client_method_id} = ${refund_client_method.client_method_id} ;;
    relationship: many_to_one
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

  join: transactions {
    from: fact_treasury_transactions
    view_label: "Treasury Transactions"
    relationship: one_to_many
    type: left_outer
    sql_on: ${transactions.reconciliation_id} = ${reconciliations.reconciliation_id};;
  }

  join: invoice_payments_transactions {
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

  join: eor_employee_onboarding_flows {
    from: fact_eor_employee_onboarding_flows
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_employee_onboarding_flows.eor_contract_id} ;;
  }
  join: eor_employee_onboarding_funnel_and_cohorts {
    from: eor_employee_onboarding_funnel_and_cohorts
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_employee_onboarding_funnel_and_cohorts.onboarding_id} = ${eor_employee_onboarding_flows.onboarding_id} ;;
  }
  join: eor_employee_onboarding_logs {
    from: fact_eor_employee_onboarding_logs
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_employee_onboarding_logs.onboarding_flow_id} = ${eor_employee_onboarding_flows.onboarding_id} ;;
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
  join: customer_success_manager {
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }
  join: healthcare_events {
    from: fact_eor_healthcare_events
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${healthcare_events.eor_contract_id} ;;
  }
  join: eor_benefit_revenues {
    from: fact_eor_benefit_revenues
    type: left_outer
    sql_on: ${eor_contracts_base.contract_id} = ${eor_benefit_revenues.contract_id} ;;
    relationship: one_to_many
  }
  join: deposits {
    from: deposits
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${deposits.eor_contract_id} ;;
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
  join: eor_tax_reduction {
    from: eor_tax_reduction
    view_label: "EOR tax reduction"
    type: left_outer
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_tax_reduction.eor_contract_id} ;;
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
    from: deel_mobility_visas
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.contract_id} = ${deel_mobility_visas.contract_id} ;;
  }

}

explore: provider_plans {
  from: dim_provider_plans

  join: benefit_provider {
    from: dim_benefit_providers
    type: left_outer
    sql_on: ${provider_plans.benefit_provider_id} = ${benefit_provider.benefit_provider_id} ;;
    relationship: many_to_one
  }
  join: benefit {
    from: dim_benefits
    type: left_outer
    sql_on: ${benefit.benefit_id} = ${benefit_provider.benefit_id} ;;
    relationship: many_to_one
  }
  join: eor_contract_benefits {
    from:  fact_eor_contract_benefits
    type: left_outer
    sql_on: ${eor_contract_benefits.employee_selected_plan_id} = ${provider_plans.provider_plan_id} ;;
    relationship: many_to_one
  }
  join: eor_contracts_base {
    view_label: "EOR Contracts"
    from: fact_eor_contracts
    fields: [eor_contracts_base.employment_country]
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_contract_id} = ${eor_contract_benefits.eor_contract_id} ;;
  }
}

explore: eors {
  from: dim_eors
  view_name: eors
  extends: [eor_contracts_base]

  join: benefit_provider {
    from: dim_benefit_providers
    type: left_outer
    relationship: many_to_one
    sql_on: ${eors.eor_id} = ${benefit_provider.eor_id} ;;
  }
  join: benefit {
    from: dim_benefits
    type: left_outer
    sql_on: ${benefit.benefit_id} = ${benefit_provider.benefit_id} ;;
    relationship: many_to_one
  }
  join: provider_plans {
    from: dim_provider_plans
    type: left_outer
    relationship: many_to_one
    sql_on: ${benefit_provider.benefit_provider_id} = ${provider_plans.benefit_provider_id} ;;
  }
  join: eor_contracts_base {
    view_label: "EOR Contracts"
    from: fact_eor_contracts
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts_base.eor_id} = ${eors.eor_id} ;;
  }
  join: payroll_settings_and_schedules {
    view_label: "EOR Payroll settings and schedules"
    from: payroll_settings_and_schedules
    type: left_outer
    relationship: one_to_many
    sql_on: ${payroll_settings_and_schedules.payroll_legal_entity_id} = ${eors.legal_entity_id}
            and  ${payroll_settings_and_schedules.icp_id} = ${eors.icp_id} ;;
  }
}

explore: eor_payslip_approvals {
  from: fact_eor_payslip_approvals
  join: users {
    from: dim_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_payslip_approvals.approver_user_id} = ${users.user_id} ;;
  }
  join: payslips {
    from: fact_payslips
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_payslip_approvals.payslip_id} = ${payslips.payslip_id} ;;
  }
  join: eor_contracts {
    view_label: "EOR Contracts"
    from: fact_eor_contracts
    fields: [eor_contracts.employment_country, eor_contracts.eor_id]
    type: left_outer
    relationship: many_to_one
    sql_on: ${payslips.eor_contract_id} = ${eor_contracts.eor_contract_id} ;;
  }
  join: eor {
    from: dim_eors
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_contracts.eor_id} = ${eor.eor_id} ;;
  }
  join: gp_contracts {
    from: fact_contracts
    fields: [gp_contracts.country, gp_contracts.contract_id]
    type: left_outer
    relationship: many_to_one
    sql_on: ${payslips.global_payroll_contract_id} = ${gp_contracts.contract_id} ;;
  }
  join: gp_legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${gp_contracts.client_legal_entity_id} = ${gp_legal_entity.legal_entity_id} ;;
  }
}

#explore: pit_operational_tracking {
#  from: dim_pit_operational_tracking}

explore: eor_active_contracts_aggregated {
  from: agg_eor_active_contracts

  join: employment_country {
    from: dim_country
    type: left_outer
    sql_on: ${eor_active_contracts_aggregated.employment_country} = ${employment_country.country} ;;
    relationship: many_to_one
  }
}

explore: eor_contracts_expected_to_start_aggregated {
  from: agg_eor_contracts_expected_to_start}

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
