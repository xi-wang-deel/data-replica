connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

################
#---EXPLORES---#
################

explore: fact_eor_contracts {
  join: contract {
    from: fact_contracts
    type: left_outer
    sql_on: ${fact_eor_contracts.contract_id} = ${contract.contract_id} ;;
    relationship: many_to_one
  }
  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract.owner_id} = ${account_owner.user_id} ;;
  }
  join: employee_contract {
      from: fact_contracts
      type: left_outer
      sql_on: ${fact_eor_contracts.employee_contract_id} = ${employee_contract.contract_id} ;;
      relationship: many_to_one
  }
  join: dim_organization {
    type: left_outer
    sql_on: ${contract.organization_id} = ${dim_organization.id} ;;
    relationship: many_to_one
  }
  join: dim_contractor {
    from: dim_profile
    type: left_outer
    sql_on: ${fact_eor_contracts.employee_profile_id} = ${dim_contractor.profile_id} ;;
    relationship: many_to_one
  }
  join: dim_contract_creator {
    from: dim_profile
    type: left_outer
    sql_on: ${contract.creator_profile_id} = ${dim_contract_creator.profile_id} ;;
    relationship: many_to_one
  }
  join: resident_country {
    from: dim_country
    type: left_outer
    sql_on: ${fact_eor_contracts.residential_country} = ${resident_country.alpha_2} ;;
    relationship: many_to_one
  }
  join: derived_active_nondeel_country_count {
    type: left_outer
    sql_on: ${fact_eor_contracts.employment_country} = ${derived_active_nondeel_country_count.employment_country} ;;
    relationship: many_to_one
  }
  join: health_plan {
    from: dim_health_plan
    type: left_outer
    sql_on: ${fact_eor_contracts.health_plan_id} = ${health_plan.health_plan_id} ;;
    relationship: many_to_one
  }
  join: employee_selected_health_plan {
    from: dim_health_plan
    type: left_outer
    sql_on: ${fact_eor_contracts.employee_selected_health_plan_id} = ${employee_selected_health_plan.health_plan_id} ;;
    relationship: many_to_one
  }
  join: health_plan_group {
    from:  dim_health_plan_groups
    type: left_outer
    sql_on: ${health_plan.health_plan_group_id} = ${health_plan_group.health_plan_group_id} ;;
    relationship: many_to_one
  }
  join: health_provider {
    from: dim_health_provider
    type: left_outer
    sql_on: ${health_provider.health_provider_id} = ${health_plan_group.health_provider_id} ;;
    relationship: many_to_one
  }
  join: country {
    from: dim_country
    type: left_outer
    sql_on: ${fact_eor_contracts.employment_country} = ${country.alpha_2} ;;
    relationship: many_to_one
  }
  join: nationality_country {
    from: dim_country
    type: left_outer
    sql_on: ${fact_eor_contracts.employee_nationality} = ${country.alpha_2} ;;
    relationship: many_to_one
  }
  join: eor_contract_history {
    type: left_outer
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${eor_contract_history.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: contract_hourly_report {
    from: fact_hourly_report
    type: left_outer
    sql_on: ${fact_eor_contracts.contract_id} = ${contract_hourly_report.contract_id} ;;
    relationship: one_to_many
  }
  join: contract_invoice {
    from: fact_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${contract_hourly_report.invoice_id} = ${contract_invoice.invoice_id} ;;
  }
  join: fact_invoice {
    from: fact_invoices
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_eor_contracts.contract_id} = ${fact_invoice.contract_id} ;;
  }

  join: temp_fact_invoice_real {
    from: fact_invoices
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_invoice.parent_invoice_id} = ${temp_fact_invoice_real.invoice_id} ;;
  }

  join: fact_invoices_payment_cycles {
    type: left_outer
    sql_on: ${fact_invoice.invoice_id} = ${fact_invoices_payment_cycles.invoice_id} ;;
    relationship: one_to_many
  }
  join: fact_payment_cycle {
    type: left_outer
    sql_on: ${fact_invoices_payment_cycles.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
    relationship: one_to_many
  }
  join: fact_invoice_components {
    from: fact_invoices
    type: left_outer
    sql_on: ${fact_eor_contracts.contract_id} = ${fact_invoice_components.contract_id};;
    relationship: one_to_many
    }
  join: dim_team {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoice_components.team_id} = ${dim_team.team_id} ;;
  }
  join: fact_hourly_report {
    type: left_outer
    sql_on: ${fact_invoice.invoice_id} = ${fact_hourly_report.invoice_id} ;;
    relationship: one_to_many
  }
  join: payrolls {
    from: fact_eor_payrolls
    type: left_outer
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${payrolls.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: payroll_hourly_report  {
    from: fact_eor_payroll_hourly_report
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id}
      and ${payroll_hourly_report.hourly_report_id} = ${contract_hourly_report.hourly_report_id} ;;
  }
  join: fact_eor_sow {
    from: fact_eor_sow
    type: left_outer
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${fact_eor_sow.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: fact_eor_payslips {
    from: fact_eor_payslips
    type: left_outer
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${fact_eor_payslips.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: fact_invoice_real {
    from: fact_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoice_components.parent_invoice_id} = ${fact_invoice_real.invoice_id} ;;
  }
  join: fact_invoice_root {
    from: fact_invoices
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_eor_contracts.contract_id} = ${fact_invoice_root.contract_id} ;;
  }
  join: fact_eor_health_providers {
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_eor_health_providers.eor_id} = ${fact_eor_contracts.eor_id} ;;
  }
  join: eor_health_providers {
    from: dim_health_provider
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_health_providers.health_provider_id} = ${eor_health_providers.health_provider_id} ;;
  }
  join: eor_health_plan_groups {
    from: dim_health_plan_groups
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_health_providers.health_provider_id} = ${eor_health_plan_groups.health_provider_id} ;;
  }
  join: eor_health_plans {
    from: dim_health_plan
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_health_plan_groups.health_plan_group_id} = ${eor_health_plans.health_plan_group_id} ;;
  }
  join: eor_off_cycles {
    from: fact_eor_off_cycles
    type: inner
    relationship: one_to_many
    sql_on: ${fact_eor_contracts.contract_id} = ${eor_off_cycles.contract_id} ;;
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
  join: eor_time_offs {
    from: fact_eor_time_offs
    type: inner
    relationship: one_to_many
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${eor_time_offs.eor_contract_id} ;;
  }
  join: dim_employee_bank_info {
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_employee_bank_info.employee_profile_id} = ${fact_eor_contracts.employee_profile_id}
      and ${dim_employee_bank_info.status} = 'approved' ;;
  }
  join: employee_contract_statuses_history {
    from: fact_contract_statuses_history
    type: left_outer
    sql_on: ${employee_contract.contract_id} = ${employee_contract_statuses_history.contract_id} ;;
    relationship: one_to_many
  }
  join: employee_contract_additional_info {
    from: dim_employee_contract_additional_info
    type: left_outer
    sql_on: ${fact_eor_contracts.employee_contract_id} = ${employee_contract_additional_info.employee_contract_id} ;;
    relationship: one_to_one
  }

  join: fact_saas_fees {
    view_label: "Saas Fees"
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoice_components.team_id} = ${fact_saas_fees.team_id}
      and ${fact_invoice_components.created_date} >= ${fact_saas_fees.trial_end_date};;
  }

  join: refund_client_method {
    from:  dim_client_method
    type:  left_outer
    sql_on: ${fact_eor_contracts.refund_client_method_id} = ${refund_client_method.client_method_id} ;;
    relationship: many_to_one
  }
  join: eor_deposit_refunds {
    from: fact_eor_deposit_refunds
    type: left_outer
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${eor_deposit_refunds.eor_contract_id};;
    relationship: one_to_many
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${contract.organization_id} ;;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.profile_id} = ${contract.client_profile_id} ;;
  }

  join: fact_payroll_hourly_report  {
    from: fact_eor_payroll_hourly_report
    type: left_outer
    relationship: many_to_one
    sql_on: ${payrolls.payroll_id} = ${payroll_hourly_report.payroll_id}
      and ${fact_hourly_report.hourly_report_id} = ${payroll_hourly_report.hourly_report_id}  ;;
  }

  join: profile_notes {
    from: fact_profile_notes
    type: left_outer
    sql_on: ${fact_eor_contracts.employee_profile_id} = ${profile_notes.profile_id};;
    relationship: one_to_many
  }

  join: fact_eor_terminations {
    from: fact_eor_terminations
    type: left_outer
    sql_on: ${fact_eor_contracts.eor_contract_id} = ${fact_eor_terminations.eor_contract_id}
      and ${fact_eor_terminations.status} != 'CANCELLED' ;;
    relationship: one_to_many
  }

  join: changes_in_employee_contract_additional_info {
    from: fact_employee_contract_additional_info_changes
    type: left_outer
    sql_on: ${fact_eor_contracts.employee_contract_id} = ${changes_in_employee_contract_additional_info.contract_id} ;;
    relationship: one_to_many
  }

  join: eor_contract_statuses_history {
    from: fact_contract_statuses_history
    type: left_outer
    sql_on: ${fact_eor_contracts.contract_id} = ${eor_contract_statuses_history.contract_id} ;;
    relationship: one_to_many
  }

  join: eor_country_data {
    from: dim_eor_country_data
    type: left_outer
    sql_on: ${fact_eor_contracts.employment_country} = ${eor_country_data.country_code} ;;
    relationship: many_to_one
  }

  join: eor_termination_steps {
    from: fact_eor_termination_steps
    type: left_outer
    sql_on: ${eor_termination_steps.eor_termination_id} = ${fact_eor_terminations.termination_id} ;;
    relationship: one_to_one
  }

  join: eor_compliance_documents {
    from: fact_eor_compliance_documents
    type: left_outer
    sql_on: ${eor_compliance_documents.eor_contract_id} = ${fact_eor_contracts.eor_contract_id} ;;
    sql_where: ${eor_compliance_documents.title} not in ('Employee Agreement', 'Proof of employment eligibility') and ${eor_compliance_documents.is_obsolete} = 'No' ;;
    relationship: many_to_one
  }
  join: in_previous_payroll {
    type: left_outer
    relationship: one_to_one
    sql_on: ${in_previous_payroll.hourly_report_id} = ${contract_hourly_report.hourly_report_id}
      and ${in_previous_payroll.eor_contract_id} = ${fact_eor_contracts.eor_contract_id}
      and ${in_previous_payroll.start_raw} < ${payrolls.start_raw} ;;
  }
  join: country_employer_checks {
    from: fact_country_employer_checks
    type: left_outer
    sql_on:  ${country_employer_checks.eor_contract_id} =  ${fact_eor_contracts.eor_contract_id} ;;
    relationship: many_to_one
  }

}

explore: health_plans {
  from: dim_health_plan

  join: health_plan_group {
    from:  dim_health_plan_groups
    type: left_outer
    sql_on: ${health_plans.health_plan_group_id} = ${health_plan_group.health_plan_group_id} ;;
    relationship: many_to_one
  }
  join: health_provider {
    from: dim_health_provider
    type: left_outer
    sql_on: ${health_provider.health_provider_id} = ${health_plan_group.health_provider_id} ;;
    relationship: many_to_one
  }
  join: eor_contracts {
    from: fact_eor_contracts
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_contracts.health_plan_id} = ${health_plans.health_plan_id} ;;
  }
  join: contract {
    from: fact_contracts
    type: left_outer
    sql_on: ${eor_contracts.contract_id} = ${contract.contract_id} ;;
    relationship: many_to_one
  }
  join: contract_hourly_report {
    from: fact_hourly_report
    type: left_outer
    sql_on: ${eor_contracts.contract_id} = ${contract_hourly_report.contract_id} ;;
    relationship: one_to_many
  }
  join: employee_contract {
    from: fact_contracts
    type: left_outer
    sql_on: ${eor_contracts.employee_contract_id} = ${employee_contract.contract_id} ;;
    relationship: many_to_one
  }
  join: dim_contractor {
    from: dim_profile
    type: left_outer
    sql_on: ${eor_contracts.employee_profile_id} = ${dim_contractor.profile_id} ;;
    relationship: many_to_one
  }
  join: health_plan {
    from: dim_health_plan
    type: left_outer
    sql_on: ${eor_contracts.health_plan_id} = ${health_plan.health_plan_id} ;;
    relationship: many_to_one
  }
  join: eor_time_offs {
    from: fact_eor_time_offs
    type: inner
    relationship: one_to_many
    sql_on: ${eor_contracts.eor_contract_id} = ${eor_time_offs.eor_contract_id} ;;
  }
  join: fact_eor_sow {
    from: fact_eor_sow
    type: left_outer
    sql_on: ${eor_contracts.eor_contract_id} = ${fact_eor_sow.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: payrolls {
    from: fact_eor_payrolls
    type: left_outer
    sql_on: ${eor_contracts.eor_contract_id} = ${payrolls.eor_contract_id} ;;
    relationship: many_to_one
  }
  join: dim_organization {
    type: left_outer
    sql_on: ${contract.organization_id} = ${dim_organization.id} ;;
    relationship: many_to_one
  }
  join: country {
    from: dim_country
    type: left_outer
    relationship: one_to_many
    sql_on: ${country.alpha_2} = ${eor_contracts.employment_country} ;;
  }
  join: fact_eor_terminations {
    from: fact_eor_terminations
    type: left_outer
    sql_on: ${eor_contracts.eor_contract_id} = ${fact_eor_terminations.eor_contract_id} ;;
    relationship: one_to_many
  }
  join: payroll_hourly_report  {
    from: fact_eor_payroll_hourly_report
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id}
      and ${payroll_hourly_report.hourly_report_id} = ${contract_hourly_report.hourly_report_id} ;;
  }
}
