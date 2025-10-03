connection: "snowflake_analytics"


# Source schema includes
include: "/looker/views/payroll/*/*/*.view.lkml"

# Specific other schemas includes, order alphabetically


include: "/looker/views/data/*/*dim_deel_org_chart_relationships.view.lkml"


include: "/looker/views/contracts/eor/personal_information/*/*dim_employee_contract_additional_info.view.lkml"
include: "/looker/views/contracts/eor/payroll/*/*eor_adjustment_requests.view.lkml"

include: "/looker/views/contracts/eor/base/*dim_eor_contracts.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_invoice_attributes.view.lkml"
include: "/looker/views/core/base/dim_user.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country_extended.view.lkml"
include: "/looker/views/core/utilities/*/*dim_date.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/salesforce_users.view.lkml"

include: "/looker/views/deel_hr/time_off/*/*.view.lkml"
include: "/looker/views/deel_hr/*/*fact_hris_termination_details.view.lkml"

include: "/looker/views/fintech/payments/*/*fact_payment_requests.view.lkml"


include: "/looker/views/onboarding/documents/*/*fact_legal_entity_document_requests.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_entities.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_compliance_documents.view.lkml"
include: "/looker/views/onboarding/*/*dim_public_files.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd2_screenings.view.lkml"

include: "/looker/views/ops/admin/*/*dim_country_assignments.view.lkml"
include: "/looker/views/ops/admin/*/*dim_entity_assignments.view.lkml"
include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"
include: "/looker/views/ops/ops/*/*fact_ops_support_cases.view.lkml"
include: "/looker/views/ops/simplesat/*/*simplesat_hrx_nps_surveys.view.lkml"
include: "/looker/views/ops/zendesk/base/tickets.view.lkml"
include: "/looker/views/ops/zendesk/*/*zendesk_support_deel__events_history.view.lkml"

include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"


include: "/looker/views/reporting/payroll/*/*rpt_eor_payroll_cycle_quality.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_general_ledger_churn.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_invoice_and_credit_score.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_eor_reconciliation.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_recurring_items_potential_adopters.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_recurring_items_category.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_cycle_quality_framework.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_efficiency.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_efficiency_detail.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_gp_scorecard.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_quality_by_contract.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_pcc_by_payroll_cycle.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_pcc_by_payroll_cycle.view.lkml"
include: "/looker/views/reporting/payroll/derived/derived_payroll_quality_by_cycle_v2.view.lkml"
include: "/looker/views/reporting/payroll/*/*rpt_payroll_settings_aggregation_daily.view.lkml"


include: "/looker/views/success/*/*gainsight_success_plan.view.lkml"


include: "/looker/views/deel_growth/salesforce/*/salesforce_users.view.lkml"
include: "/looker/views/deel_growth/sales/*/*.view.lkml"

include: "/looker/views/reporting/payroll/*/*"

include: "/looker/views/fintech/payments/*/*template_mappings.view.lkml"


################
#---EXPLORES---#
################

explore: payroll_support_messages {
  label: "Payroll Communication Center"
  view_label: "» Payroll Communication Center"
  description: "This explore highlights data from the Payroll Communication Center, offering insights into the combined data of messages and support requests"


  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_support_messages.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_support_messages.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_support_messages.affected_employee_contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: zendesk_support_deel__events_history {
    view_label: "Ticket Handling Time"
    type: left_outer
    relationship: one_to_one
    sql_on: ${payroll_support_messages.zendesk_ticket_id} = ${zendesk_support_deel__events_history.ticket_id}
      and ${zendesk_support_deel__events_history.event_category} = 'handling';;
    fields: [zendesk_support_deel__events_history.avg_hs_to_response, zendesk_support_deel__events_history.median_hs_to_response]

  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [dim_organization.legal_company_name, dim_organization.legal_company_name_clean, dim_organization.tag_name_list]

  }

  join: tickets {
    view_label: "Zendesk Tickets"
    type: left_outer
    relationship: many_to_one
    sql_on: ${tickets.id} = ${payroll_support_messages.zendesk_ticket_id} ;;
  }


}

explore: data_changes_management_logs {
  label: "Employment Data Changes"
  view_label: "» Employment Data Changes"
  description: "This explore enables you to highlight and monitor changes in values for employee and contract personal information, as well as terms of employment data when updates occur. The data source for this dashboard is the deel_payroll_change_logs database."

  join: dim_contracts {
    view_label: "Contract Types & Status"
    type: left_outer
    relationship: many_to_one
    sql_on: ${data_changes_management_logs.employee_contract_oid} = ${dim_contracts.contract_oid} ;;
    fields: [dim_contracts.contract_type, dim_contracts.contract_type_group, dim_contracts.is_active_now]
  }

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${data_changes_management_logs.employment_country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

}


explore: eor_offcycle_payroll_requests {
  label: "EOR On-Demand Payroll Requests"
  view_label: "» EOR On-Demand Payroll Requests"
  description: "This explore contains data related to all off-cycle payroll requests for EOR."

  join: fact_invoices {
    from: dim_child_invoices
    view_label: "Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_offcycle_payroll_requests.invoice_id} = ${fact_invoices.invoice_id} ;;
    fields: [fact_invoices.invoice_id, fact_invoices.admin_dash_link,  fact_invoices.created_date,
      fact_invoices.issued_date, fact_invoices.issued_week, fact_invoices.issued_month , fact_invoices.issued_quarter, fact_invoices.paid_date]
  }

  join: eor_adjustment_requests {
    view_label: "Adjustment Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_offcycle_payroll_requests.one_off_payment_id} = ${eor_adjustment_requests.one_off_payment_id} ;;
  }

  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.contract_oid} = ${dim_contracts.contract_oid} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entity Names"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: gross_to_net_payroll_reports {
    view_label: "G2N Report Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.payroll_event_id} = ${gross_to_net_payroll_reports.payroll_event_external_id} ;;
  }

  join: dim_user {
    view_label: "G2N Updater User"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gross_to_net_payroll_reports.updater_id} = ${dim_user.user_id} ;;
    fields: [dim_user.email]
  }

  join: fact_payout_packages {
    view_label: "Payout Package Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.payroll_event_id} = ${fact_payout_packages.payroll_event_id} ;;
  }

  join: fact_payout_requests {
    view_label: "Payout Request"
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.contract_oid} = ${fact_payout_requests.contract_oid} and ${eor_offcycle_payroll_requests.payroll_event_id} = ${fact_payout_requests.payroll_event_id} ;;
  }

}


explore: employee_tax_documents {
  label: "Employee Tax Documents"
  view_label: "» Employee Tax Documents"
  description: "Employees tax documents and their related data on client and approval profiles"

  join: dim_legal_entity {
    view_label: "Client Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${employee_tax_documents.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: last_approver_profile {
    from: dim_profile
    view_label: "Last Approver Profile Info"
    type: left_outer
    relationship: many_to_one
    sql_on: ${employee_tax_documents.last_approval_user_id} = ${last_approver_profile.users_id} ;;
    fields: [last_approver_profile.email, last_approver_profile.name]
  }

  join: first_approver_profile {
    from: dim_profile
    view_label: "First Approver Profile Info"
    type: left_outer
    relationship: many_to_one
    sql_on: ${employee_tax_documents.first_approval_user_id} = ${first_approver_profile.users_id} ;;
    fields: [first_approver_profile.email, first_approver_profile.name]
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

}

explore: fact_mastertax_company_tax {
  label: "Mastertax Report Data"
  view_label: "» Mastertax Report Data"
  description: "Explore with Mastertax tax report data"

  join: dim_legal_entity {
    view_label: "Dim Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_mastertax_company_tax.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Dim Organizaton"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_taxes {
    view_label: "Dim Taxes"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_mastertax_company_tax.tax_id} = ${dim_taxes.tax_id} ;;
  }

}

explore: gross_to_net_payroll_reports {
  label: "G2N Reports"
  view_label: "» G2N Reports"
  description: "Explore on Gross to Net payroll reports and their items"

  join: gross_to_net_payroll_report_items {
    view_label: "G2N Report Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gross_to_net_payroll_reports.g2n_report_id} = ${gross_to_net_payroll_report_items.g2n_report_id} ;;
  }

  join: dim_deel_employment_entities {
    view_label: "Employment Entities"
    type: left_outer
    relationship: many_to_many
    sql_on: ${gross_to_net_payroll_reports.client_legal_entity_id} = ${dim_deel_employment_entities.payroll_legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gross_to_net_payroll_reports.client_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
    fields: [dim_gp_entities.is_soft_gp_enabled]
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycle"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gross_to_net_payroll_reports.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_gp_entities.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

}

explore: fact_payslips {
  label: "Payslips"
  view_label: "» Payslips"
  description: "This explore is designed to display payslips for EOR, GP, PEO, and HRIS contracts."

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payslips.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: fact_payslip_approvals {
    view_label: "Payslip Approvals"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payslips.payslip_id} = ${fact_payslip_approvals.payslip_id} ;;
  }

  join: dim_user {
    view_label: "Payslip Approval User Email"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payslip_approvals.approver_user_id} = ${dim_user.user_id} ;;
    fields: [dim_user.email]
  }

  join: fact_payroll_processing {
    view_label: "Payroll Processing"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payslips.payslip_id} = ${fact_payroll_processing.payslip_id} ;;
  }

  join: dim_contracts {
    view_label: "Contracts"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payslips.contract_oid} = ${dim_contracts.contract_oid} ;;
  }

  join: dim_eor_contracts {
    view_label: "EOR Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payslips.eor_contract_id} = ${dim_eor_contracts.eor_contract_id} ;;
  }

  join: dim_legal_entity {
    view_label: "All Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.client_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: dim_entity_assignments {
    view_label: "Current PRM Entity Assignment"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_entity_assignments.legal_entity_id} ;;
    sql_where:  ${dim_entity_assignments.assigned_role} = 'PRM' ;;

    fields: [
      dim_entity_assignments.assigned_email,
      dim_entity_assignments.assigned_full_name,
      dim_entity_assignments.assigned_role,
      dim_entity_assignments.is_assigned_profile_active,
      dim_entity_assignments.entity_assignment_updated_at_date,
      dim_entity_assignments.entity_assignment_updated_at_month]
  }

  join: dim_payroll_entities {
    view_label: "Payroll Settings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_settings_id} = ${dim_payroll_entities.payroll_settings_id}  ;;
    fields: [payroll_region, payroll_subregion, payroll_region_tier]
  }

  join: derived_payslips_per_prm_by_entity {
    view_label: "Payslips per PRM per entity by month"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${derived_payslips_per_prm_by_entity.payroll_legal_entity_id}  ;;
  }

  join: payroll_packages {
    view_label: "Payslip Payroll Packages"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payslips.payroll_package_id} = ${payroll_packages.payroll_package_id} ;;
  }

  join: fact_gp_payroll_event_versions {
    view_label: "Payroll Event Version"
    type: left_outer
    relationship: one_to_one
    sql_on: ${payroll_packages.payroll_event_external_id} = ${fact_gp_payroll_event_versions.payroll_event_id} and ${payroll_packages.payroll_event_external_version} = ${fact_gp_payroll_event_versions.version} ;;
  }

  join: dim_organization {
    view_label: "Payroll Organization Dim"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: rpt_payroll_quality_by_contract {
    view_label: "Payroll Quality by Contract"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payroll_processing.employment_payroll_event_id} = ${rpt_payroll_quality_by_contract.employment_payroll_event_id} ;;
  }

  join: payroll_qa_flags {
    view_label: "Payslip QA Flags"
    type: left_outer
    relationship: one_to_many
    sql_on:
    ${fact_payslips.payroll_event_external_id} = ${payroll_qa_flags.payroll_event_id}
    AND ${fact_payslips.contract_oid} = ${payroll_qa_flags.contract_oid}
    AND ${payroll_qa_flags.qa_type} IN ('gp_payslips','eor_payslips') ;;
  }

  join: derived_payroll_payslips_per_prm {
    view_label: "PRM Payslips and Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payslips.payroll_event_external_id} = ${derived_payroll_payslips_per_prm.payroll_event_id} ;;
  }
}

explore: payroll_packages {
  label: "Payroll Packages"
  view_label: "» Payroll Packages"
  description: "This explore is designed to display payroll packages and related data on their entities"

  join: entity {
    from: dim_legal_entity
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_packages.legal_entity_id} = ${entity.legal_entity_id} ;;
    fields: [
      entity.organization_id,
      entity.legal_entity_name,
      entity.is_deel_shield,
      entity.is_gp_expenses_enabled,
      entity.is_gp_plugin_enabled]
  }

  join: gp_entity {
    from: dim_gp_entities
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on:${payroll_packages.legal_entity_id} = ${gp_entity.payroll_legal_entity_id} ;;
    fields: [
      gp_entity.payroll_legal_entity_id,
      gp_entity.has_embedded_payroll_enabled,
      gp_entity.count
    ]
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [dim_organization.legal_company_name, dim_organization.company_name]
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${payroll_packages.payroll_event_external_id} ;;
  }

}

explore: payroll_qa_flags {
  label: "Payroll QA Flags"
  view_label: "» Payroll QA Flags"
  description: "This table holds the source records for the Deel Payroll QA Flags database."

  join: entity {
    from: dim_legal_entity
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_qa_flags.legal_entity_id} = ${entity.legal_entity_id} ;;
    fields: [
      entity.legal_entity_id,
      entity.organization_id,
      entity.legal_entity_name]
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [
      dim_organization.organization_id,
      dim_organization.legal_company_name,
      dim_organization.company_name]
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_qa_flags.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id}  ;;
  }

  join: fact_payroll_qa_runs {
    view_label: "Payroll QA Runs"
    type: left_outer
    relationship: many_to_many
    sql_on: ${payroll_qa_flags.runs_id} = ${fact_payroll_qa_runs.payroll_qa_run_id}  ;;
  }

  # # default to having internal deel eors excluded.
  # always_filter: {
  #   filters: [all_contracts_activity.is_internal: "NULL", all_contracts_activity.is_internal: "false"]
  # }
  # sql_always_where: ${all_contracts_activity.is_internal} is null or ${all_contracts_activity.is_internal} = false;;
  # join: all_contracts_activity  {
  #   view_label: "All Contracts Activity"
  #   type: left_outer
  #   relationship: many_to_many
  #   sql_on: ${all_contracts_activity.date_date} = ${payroll_qa_flags.created_at_date} ;;
  # }

}

explore: fact_employee_payroll_cycles {
  label: "Employees in Payroll Cycle"
  view_label: "» Employees in Payroll Cycle"
  description: "Active employees in each payroll cycle along with timestamps detailing their payment funnel"


  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_payroll_cycles.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: fact_payroll_entities_activity  {
  label: "Payroll Entities Activity"
  view_label: "» Payroll Entities Activity"
  description: "This explore holds count of entities and organization with a payroll per day"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_entities_activity.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_entities_activity.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_entities_activity.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [
      dim_organization.organization_id,
      dim_organization.legal_company_name,
      dim_organization.company_name,
      dim_organization.company_segment,
      dim_organization.company_type,
      dim_organization.billing_country_code,
      dim_organization.legal_entity_country_code,
      dim_organization.company_size,
      dim_organization.account_csm_segment,
      dim_organization.industry,
      dim_organization.csm_id,
      dim_organization.csm,
      dim_organization.csm_email,
      dim_organization.tag_name_list,
      dim_organization.has_paygroup_tag,
      dim_organization.poc_email,
      dim_organization.poc_emails_list,
      dim_organization.poc_first_name,
      dim_organization.poc_last_name,
      dim_organization.poc_full_names_list,
      dim_organization.sf_onboarding_manager_id,
      dim_organization.sf_onboarding_manager_name,
      dim_organization.account_id,
      dim_organization.account_name,
      dim_organization.account_owner,
      dim_organization.account_owner_email
    ]
  }

  join: dim_payroll_employments {
    view_label: "Employments"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_entities_activity.payroll_legal_entity_id} = ${dim_payroll_employments.payroll_legal_entity_id} and  ${fact_payroll_entities_activity.date_date} =  ${dim_payroll_employments.employment_created_date} ;;
    fields: [dim_payroll_employments.payroll_legal_entity_id, dim_payroll_employments.vendor, dim_payroll_employments.contract_oid, dim_payroll_employments.contract_status]
  }

  join: data_changes_management_logs {
    view_label: "Employments Data Change"
    type: left_outer
    relationship: many_to_many
    sql_on:  ${fact_payroll_entities_activity.payroll_legal_entity_id} = ${data_changes_management_logs.legal_entity_id} and  ${fact_payroll_entities_activity.date_date} =  ${data_changes_management_logs.created_date};;
    fields: [data_changes_management_logs.created_date, data_changes_management_logs.employee_contract_oid, data_changes_management_logs.vendor, data_changes_management_logs.legal_entity_id]
  }

  join: payroll_packages {
    view_label: "Payroll Packages"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_entities_activity.payroll_event_id} = ${payroll_packages.payroll_event_external_id} and  ${fact_payroll_entities_activity.date_date} = ${payroll_packages.created_date};;
    fields: [payroll_packages.legal_entity_id, payroll_packages.created_date, payroll_packages.vendor]
  }

  join: derived_pyg_migration_tags {
    view_label: "PYG Migration Tags"
    type: left_outer
    relationship: many_to_many
    sql_on: ${derived_pyg_migration_tags.organization_id} = ${dim_legal_entity.organization_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_payroll_entities.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_payroll_entities.has_regular_cycle_closed]
  }
  join: gainsight_success_plan {
    view_label: "Gainsight Success Plan"
    type: left_outer
    relationship: many_to_one
    sql_on: ${gainsight_success_plan.organization_id} = ${dim_organization.organization_id} ;;
    fields: [gainsight_success_plan.success_plan_id, gainsight_success_plan.success_plan_name, gainsight_success_plan.success_plan_status, gainsight_success_plan.success_plan_type, gainsight_success_plan.success_plan_url]
  }

}

explore: fact_g2n_generation {
  label: "EOR Deel G2N Generation"
  view_label: "» EOR Deel G2N Generation"
  description: "This explore holds all the EOR Deel G2N generation attempts which could be completed or failed per payroll cycle"

  join: gross_to_net_payroll_reports  {
    view_label: "G2N Report"
    type: inner
    relationship: one_to_many
    sql_on: ${fact_g2n_generation.payroll_event_id} = ${gross_to_net_payroll_reports.payroll_event_external_id} ;;
    sql_where: ${gross_to_net_payroll_reports.deleted_at_raw} IS NULL ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_g2n_generation.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Settings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_settings_id} = ${dim_payroll_entities.payroll_settings_id} ;;
  }

}

explore: fact_sync_contracts {
  label: "Contract (Employee) Syncs"
  view_label: "» Contract (Employee) Syncs"
  description: "Explore with the resources and status a single employment synchronization (employee sync) with PAYSPACE vendor."

  join: dim_legal_entity {
    view_label: "Dim Legal Entity Data"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_sync_contracts.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

}




################
#---GLOBAL PAYROLL EXPLORES---#
################

explore: dim_gp_employments {
  label: "Global Payroll Base"
  view_label: "» Global Payroll Base"
  description: "This explore stores the current state of all global payroll employments at the level of employment granularity"

  join: dim_gp_entities {
    view_label: "Global Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Global Payroll Cycles"
    type: left_outer
    relationship: one_to_many
    sql_on:${dim_gp_entities.payroll_legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
  }

  join: fact_gp_organization {
    view_label: "Global Payroll Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_organization.organization_id} = ${dim_gp_entities.organization_id} ;;
  }

  join: dim_organization {
    view_label: "Global Payroll Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_organization.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_profile {
    view_label: "Profiles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${dim_gp_employments.contractor_profile_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: dim_country {
    view_label: "Dim Country"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_country.alpha_2} = ${dim_gp_entities.country_code} ;;
  }

  join: simplesat_hrx_nps_surveys {
    from: simplesat_hrx_nps_surveys
    view_label: "Customer NPS Surveys"
    type: left_outer
    sql_on: ${simplesat_hrx_nps_surveys.customer_email} = ${dim_profile.email} ;;
    relationship: many_to_one
  }

  join: fact_hris_termination_details {
    view_label: "Global Payroll Terminations"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_hris_termination_details.contract_id} = ${dim_gp_employments.gp_contract_id} ;;
    sql_where:  ${fact_hris_termination_details.type} = 'GLOBAL_PAYROLL' ;;
  }

  join: agent_profile {
    from: dim_profile
    view_label: "Agent Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${agent_profile.profile_id} = ${fact_hris_termination_details.agent_profile_id} ;;
    fields: [agent_profile.profile_id, agent_profile.email]
  }

  join: gross_to_net_payroll_reports {
    view_label: "G2N"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${gross_to_net_payroll_reports.payroll_event_external_id} ;;
  }

  join: gross_to_net_payroll_report_items {
    view_label: "G2N Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gross_to_net_payroll_reports.g2n_report_id} = ${gross_to_net_payroll_report_items.g2n_report_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_gp_employments.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: fact_compliance_documents {
    view_label: "Compliance Documents"
    type: left_outer
    relationship: one_to_many
    sql_on:  ${dim_gp_employments.gp_contract_id} = ${fact_compliance_documents.contract_id} ;;
    sql_where: ${fact_compliance_documents.contract_type_main} = 'gp' ;;
  }

  join: dim_employee_contract_additional_info {
    view_label: "Employee Contract Additional Info"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_employments.gp_contract_id} = ${dim_employee_contract_additional_info.employee_contract_id} ;;
  }

  join: fact_cdd2_screenings {
    view_label: "Entity Cdd2 Screenings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${fact_cdd2_screenings.legal_entity_id} ;;
  }

  join: dim_entity_assignments {
    view_label: "Entity Assignement"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_employments.payroll_legal_entity_id} = ${dim_entity_assignments.legal_entity_id} ;;
    fields: [
      dim_entity_assignments.assigned_email,
      dim_entity_assignments.assigned_full_name,
      dim_entity_assignments.assigned_role,
      dim_entity_assignments.assigned_role_team,
      dim_entity_assignments.entity_assignment_created_at_date
    ]
  }

  join: dim_deel_org_chart_relationships {
    view_label: "Deel Org Chart Relationships"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_entity_assignments.assigned_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
    fields: [
      dim_deel_org_chart_relationships.parent_profile_work_email,
      dim_deel_org_chart_relationships.custom_label_manager_name
    ]
  }

  join: time_off_requests {
    view_label: "Time Off Requests"
    type: left_outer
    relationship: many_to_many
    sql_on: ${time_off_requests.recipient_profile_id} = ${dim_gp_employments.contractor_profile_id};;
  }

  join: dim_contracts {
    view_label: "Dim Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_oid} = ${dim_gp_employments.contract_oid} ;;
  }

  join: dim_payroll_settings {
    view_label: "Payroll Settings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.payroll_settings_id} = ${dim_payroll_settings.payroll_settings_id};;
  }

  join: template_mappings {
    view_label: "Template Mappings"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${template_mappings.legal_entity_id} ;;
  }


  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_employments.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.has_embedded_managed_experience_enabled]
  }
}

explore: dim_gp_entities {
  label: "Global Payroll Entities"
  view_label: "» Global Payroll Entities"
  description: "This explore is the SOT to get all the gp entities and their detailed information"

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id}  ;;
  }

  join: fact_gp_organization {
    view_label: "Global Payroll Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${fact_gp_organization.organization_id}  ;;
  }

  join: dim_organization {
    view_label: "Global Payroll Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_organization.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_country {
    view_label: "Go-Live Status by Country"
    type: full_outer
    relationship: many_to_one
    sql_on: ${dim_country.alpha_2} = ${dim_gp_entities.country_code} ;;
    fields: [dim_country.country, dim_country.count]
  }

  join: dim_gp_general_ledger {
    view_label: "General Ledge Report"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_gp_general_ledger.payroll_legal_entity_id} ;;
  }

  join: payroll_packages {
    view_label: "Payroll Package"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${payroll_packages.legal_entity_id} ;;
    fields: [
      payroll_packages.payroll_package_id,
      payroll_packages.legal_entity_id,
      payroll_packages.package_type,
      payroll_packages.count]
  }

  join: fact_payroll_cycles {
    view_label: "Global Payroll cycle"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
    sql_where: ${fact_payroll_cycles.experience_type} = 'GP' ;;
  }

  join:  fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_gp_entities.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: fact_legal_entity_document_requests {
    view_label: "Entity All Documents Status"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${fact_legal_entity_document_requests.legal_entity_id} ;;
  }

  join: dim_signup_and_onboarding_entities {
    view_label: "Entity Onboarding Steps"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_signup_and_onboarding_entities.legal_entity_id} ;;
  }

  join: dim_third_parties {
    view_label: "Third Parties"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_third_parties.legal_entity_id} ;;
  }

  join: dim_payroll_settings {
    view_label: "Payroll Settings"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_payroll_settings.payroll_legal_entity_id} ;;
  }

  join:  fact_entity_implementation_boards {
    view_label: "Payroll Implementation Tracker Monday Tasks"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_implementation_tracker_board_id} = ${fact_entity_implementation_boards.board_id} ;;

  }

  join:  fact_entity_implementation_tasks {
    view_label: "Payroll Implementation Tracker Basic Tasks"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${fact_entity_implementation_tasks.legal_entity_id} ;;

  }

  join:  dim_gp_employments {
    view_label: "» Global Payroll Entities"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_gp_employments.payroll_legal_entity_id} ;;
    fields: [dim_gp_employments.count_contracts]
  }

  join: rpt_payroll_okrs_time_to_value {
    view_label: "Entity Time to Value"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${rpt_payroll_okrs_time_to_value.payroll_legal_entity_id};;
  }

  join: fact_salary_formula_configurations {
    view_label: "Salary Formula Configurations"
    type: left_outer
    relationship: many_to_one
    sql_on:
    ${dim_gp_entities.icp_id} = ${fact_salary_formula_configurations.icp_id}
    AND ${dim_gp_entities.country_code} = ${fact_salary_formula_configurations.country}
    AND ${fact_salary_formula_configurations.experience_type} = 'GP' ;;
  }
}

explore: fact_gp_employments_activity {
  label: "Global Payroll Employments Activity"
  view_label: "» Global Payroll Employments Activity"
  description: "This explore contains data on active global payroll contracts at a daily granularity, including dimensions such as organizations, entities, profiles, MSA files, payroll cycles, and payslips."
  join: dim_gp_employments {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.contract_oid} = ${dim_gp_employments.contract_oid} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_organization_id} = ${dim_organization.organization_id} ;;
  }

  join: payslips {
    view_label: "Payslips of Active Contracts"
    from: fact_payslips
    type: left_outer
    sql_on: ${fact_gp_employments_activity.contract_oid} = ${payslips.contract_oid} ;;
    relationship: many_to_many
  }

  join: dim_public_files {
    view_label: "GP MSAs"
    from: dim_public_files
    type: left_outer
    sql_on: ${fact_gp_employments_activity.payroll_organization_id} = ${dim_public_files.organization_id} and ${dim_public_files.public_file_key} like '%_msa.pdf%';;
    relationship: many_to_many
  }

  join: dim_profile {
    view_label: "Employee Profile Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.contractor_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id};;
  }

  join: fact_screenings {
    view_label: "Screenings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_employments.contractor_profile_id} = ${fact_screenings.entity_id} ;;
  }

  join:  fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_gp_employments_activity.payroll_organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: contracts {
    view_label: "GP Contracts"
    from: dim_contracts
    type: left_outer
    sql_on: ${fact_gp_employments_activity.contract_oid} = ${contracts.contract_oid} ;;
    sql_where: ${contracts.contract_type_main} = 'gp' ;;
    relationship: many_to_one
  }

  join: dim_payroll_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
    fields: [
      dim_payroll_entities.payroll_region,
      dim_payroll_entities.payroll_subregion,
      dim_payroll_entities.payroll_region_tier
    ]
  }

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.has_embedded_managed_experience_enabled]
  }

  join: customer_success_manager {
    from: salesforce_users
    view_label: "Customer Success Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id};;
    fields: [
      customer_success_manager.name,
      customer_success_manager.manager_name
    ]
  }

  join: rpt_prm_country_assignment_by_month {
    view_label: "PRM Country Assignment by Month"
    type: left_outer
    relationship: one_to_many
    sql_on: DATE_TRUNC('month', ${fact_gp_employments_activity.activity_date_raw}) = ${rpt_prm_country_assignment_by_month.month_of};;
    fields: [
      rpt_prm_country_assignment_by_month.month_of,
      rpt_prm_country_assignment_by_month.assigned_email,
      rpt_prm_country_assignment_by_month.assigned_role
    ]
  }
}

explore: fact_gp_offcycle_payroll_requests {
  label: "Offcycle Payroll Requests"
  view_label: "» Offcycle Payroll Requests"
  description: "This explore stores data on GP and PEO off-cycle payroll requests along with their related dimension data on contracts and entities"

  join: dim_deel_employment_employments {
    view_label: "Employments"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_offcycle_payroll_requests.contract_oid} = ${dim_deel_employment_employments.contract_oid} ;;
  }

  join: dim_deel_employment_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_offcycle_payroll_requests.payroll_legal_entity_id} = ${dim_deel_employment_entities.payroll_legal_entity_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_offcycle_payroll_requests.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }
}

explore: dim_gp_expenses {
  label: "Global Payroll Expense Requests"
  view_label: "» Global Payroll Expense Requests"
  description: "This explore stores attribution data for GP expense requests along with related information on organizations, entities, and employees."

  join: dim_deel_employment_entities {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_employment_entities.payroll_legal_entity_id} = ${dim_gp_expenses.client_legal_entity_id} ;;
  }

  join: dim_deel_employment_employments {
    view_label: "GP Employments"
    type: full_outer
    relationship: many_to_one
    sql_on: ${dim_deel_employment_employments.contract_oid} = ${dim_gp_expenses.contract_oid} ;;
    sql_where: ${dim_deel_employment_employments.gp_contract_id} is not null ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.organization_id} = ${dim_deel_employment_employments.organization_id} ;;
  }
}

explore: fact_payroll_cycles {
  label: "Payroll Cycles"
  view_label: "» Payroll Cycles"
  description: "Payroll event level table storing expected dates and actual dates of each payroll cycle for all experience types, along with their related data on G2N , entities and organization"

  join: payroll_packages {
    view_label: "Payroll Packages"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${payroll_packages.payroll_event_external_id} ;;
  }

  join: gross_to_net_payroll_reports {
    view_label: "Deel G2N Reports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${gross_to_net_payroll_reports.payroll_event_external_id} ;;
  }

  join: fact_g2n_input_variances {
    view_label: "G2N Input Variances"
    type: left_outer
    relationship: one_to_many
    sql_on: ${gross_to_net_payroll_reports.g2n_report_id} = ${fact_g2n_input_variances.g2n_report_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_users {
    view_label: "CSM"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_organization.csm_email} = ${salesforce_users.email} ;;
  }

  join: fact_payment_requests {
    view_label: "Payment Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payment_requests.payroll_event_id} ;;
  }

  join: fact_payout_requests {
    view_label: "Payout Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payout_requests.payroll_event_id} ;;
  }

  join: dim_gp_client_input_files {
    view_label: "GP Client Upload Files"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${dim_gp_client_input_files.payroll_event_external_id} ;;
  }

  join: rpt_payroll_recurring_items_category {
    view_label: "Recurring Items Category"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${rpt_payroll_recurring_items_category.payroll_event_id} ;;
  }

  join: fact_g2n_report_item_variances {
    view_label: "G2N Report Item Variances"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_g2n_report_item_variances.payroll_event_id} ;;
  }

  join: fact_payslips {
    view_label: "Payslips"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payslips.payroll_event_external_id} ;;
  }

  join: fact_g2n_generation {
    view_label: "G2N Generation"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_g2n_generation.payroll_event_id} ;;
  }

  join: fact_gp_payroll_event_bulk_update {
    view_label: "Payroll Event Bulk Update"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_gp_payroll_event_bulk_update.payroll_event_id} ;;
  }

  join:  fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join:  fact_invoices {
    from: dim_child_invoices
    view_label: "Payroll Invoices"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.invoice_id} = ${fact_invoices.invoice_id}  ;;
    fields: [
      fact_invoices.issued_date,
      fact_invoices.status,
      fact_invoices.receivable_status,
      fact_invoices.payment_amount_usd,
      fact_invoices.paid_date
    ]
  }

  join: invoice_attributes {
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.invoice_id} = ${invoice_attributes.invoice_id}  ;;
    fields: [invoice_attributes.receivable_status]
  }

  join: gainsight_success_plan {
    view_label: "Payroll Entities Onboarding"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_legal_entity.legal_entity_id} = TRY_CAST(${gainsight_success_plan.entity_id} as INTEGER)  ;;
  }

  join: dim_entity_assignments {
    view_label: "Current PRM Entity Assignment"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_entity_assignments.legal_entity_id} ;;
    sql_where:  ${dim_entity_assignments.assigned_role} = 'PRM' ;;
  }

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

  join: dim_gp_countries {
    view_label: "Payroll Countries Flags"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.country_code} = ${dim_gp_countries.alpha_2} ;;
  }

  join: fact_gp_payroll_event_versions {
    view_label: "GP Payroll Event Version"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_gp_payroll_event_versions.payroll_event_id} ;;
  }

  join: fact_gp_reruns {
    view_label: "GP Payroll Event Rerun"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_gp_reruns.payroll_event_id} ;;
  }

  join: fact_parallel_run {
    view_label: "Parallel Run Comparison"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_parallel_run.payroll_event_id} ;;
    fields: [fact_parallel_run.is_parallel_run_comparison_used]
  }

  join: fact_payroll_processing {
    view_label: "Payroll Processing Base"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payroll_processing.payroll_event_id} ;;
    fields: [fact_payroll_processing.client_organization_id, fact_payroll_processing.client_organization_name]
  }

  join: dim_organization_client {
    from: dim_organization
    view_label: "Payroll Processing Base"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.client_organization_id} = ${dim_organization_client.organization_id} ;;
    fields: [company_segment,legal_entity_country_code, mrr]
  }

  join: fact_ops_support_cases {
    view_label: "Support Cases"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_ops_support_cases.payroll_event_id}
      and ${dim_organization_client.organization_id} = ${fact_ops_support_cases.organization_id};;
  }

  join: fact_payroll_cycle_documents {
    view_label: "Payroll Cycle Documents"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payroll_cycle_documents.payroll_event_external_id} ;;
  }

  join: dim_payroll_settings {
    view_label: "Payroll Settings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_settings_id} = ${dim_payroll_settings.payroll_settings_id} ;;
    fields: [dim_payroll_settings.payroll_settings_id, dim_payroll_settings.payroll_settings_name, dim_payroll_settings.is_submission_documents_enabled, dim_payroll_settings.submission_documents_feature_created_at_date, dim_payroll_settings.submission_documents_feature_updated_at_date]
  }

  join: fact_payroll_entry_sync_results {
    view_label: "Payroll Entry Sync Results"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payroll_entry_sync_results.payroll_event_id} ;;
  }

  join: fact_payroll_tax_report_job_items {
    view_label: "Payroll Tax Report Job Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payroll_tax_report_job_items.payroll_event_id} ;;
    fields: [
      fact_payroll_tax_report_job_items.tax_report_status,
      fact_payroll_tax_report_job_items.vendor,
      fact_payroll_tax_report_job_items.created_raw,
      fact_payroll_tax_report_job_items.created_date,
      fact_payroll_tax_report_job_items.created_week,
      fact_payroll_tax_report_job_items.created_month,
      fact_payroll_tax_report_job_items.created_quarter,
      fact_payroll_tax_report_job_items.created_year,
      fact_payroll_tax_report_job_items.updated_raw,
      fact_payroll_tax_report_job_items.updated_date,
      fact_payroll_tax_report_job_items.updated_week,
      fact_payroll_tax_report_job_items.updated_month,
      fact_payroll_tax_report_job_items.updated_quarter,
      fact_payroll_tax_report_job_items.updated_year
      ]
  }

  join: dim_payroll_entities {
    view_label: "Dim Payroll Entities"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

  join: derived_payroll_quality_by_cycle_v2 {
    view_label: "Payroll Quality"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${derived_payroll_quality_by_cycle_v2.payroll_event_id} ;;
    fields: [derived_payroll_quality_by_cycle_v2.payroll_cycle_quality]
  }

  join: fact_pms_cycle_state_summary {
    view_label: "PMS Cycle State Summary"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_pms_cycle_state_summary.cycle_id} ;;
  }

  join: fact_global_ledger_logs {
    view_label: "Global Ledger Logs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_global_ledger_logs.payroll_event_id} ;;
  }

  join: dim_third_parties {
    view_label: "Dim Third Parties"
    type: left_outer
    relationship: many_to_one
    sql_on:
          ${fact_payment_requests.method_client_ref}  = ${dim_third_parties.third_party_id}
          and ${fact_payment_requests.legal_entity_id} = ${dim_third_parties.legal_entity_id} ;;
  }

  join: fact_deel_liability_report_items {
    view_label: "Deel Liability Report Items"
    type: left_outer
    relationship: one_to_many
    sql_on:
        ${fact_payroll_cycles.payroll_event_id} = ${fact_deel_liability_report_items.payroll_event_id}
        and ${fact_payment_requests.method_client_ref} = ${fact_deel_liability_report_items.third_party_id}
        ;;
  }

  join: fact_auto_publish_errors {
    view_label: "Auto Publishing Errors"
    type: left_outer
    relationship: one_to_many
    sql_on:
        ${fact_payroll_cycles.payroll_event_id} = ${fact_auto_publish_errors.payroll_event_id}
        ;;
  }
}

explore: dim_gp_countries {
  label: "GP Country Metrics"
  view_label: "» GP Country Metrics"
  description: "Country level dimension data for Global Payroll"

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_gp_entities.country_code} = ${dim_gp_countries.alpha_2};;
  }
}

explore: dim_gp_general_ledger {
  label: "GP General Ledger"
  view_label: "» GP General Ledger"
  description: "Explorer to deep dive in GP GL templates created and published by entities"

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_general_ledger.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${dim_organization.organization_id} ;;
  }

  join:  fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_gp_entities.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }


}

explore: gp_zendesk_tickets_per_gp_contract_in_onboarding {
  label: "GP Zendesk Ticket Inbound"
  description: "Global Payroll tickets created per contracts in onboarding by month"
}

explore: rpt_payroll_gp_scorecard {
  label: "Global Payroll Executive Scorecard"
  description: "Executive Scorecard for Global Payroll, featuring key business metrics tracked on a monthly basis"

}

explore: rpt_payroll_cycle_quality_framework {
  label: "Payroll Cycle Quality Framework"
  view_label: "» Payroll Cycle Quality Framework"
  description: "V0 framework to assess the quality of payroll cycles and provide insights into why a cycle was bad | neutral | perfect."

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_cycle_quality_framework.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join:  fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_payroll_cycle_quality_framework.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_cycle_quality_framework.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
    fields: [
      dim_gp_entities.entity_prm,
      dim_gp_entities.entity_pim,
      dim_gp_entities.country_cfm
    ]
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [
      dim_organization.csm_id,
      dim_organization.csm_email
    ]
  }

}

explore: fact_pcc_tasks {
  label: "PCC Tasks by Payroll Cycles"
  view_label: "» PCC Tasks by Payroll Cycles"
  description: "Payroll Control Center's tasks and their status"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_pcc_tasks.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: rpt_payroll_efficiency {
  label: "Core Payroll Efficiency"
  view_label: "Core Payroll Efficiency"
  description: "Core Payroll efficiency metrics tracked on a monthly basis"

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

explore: rpt_pcc_by_payroll_cycle {
  label: "PCC Payroll Cycles"
  view_label: "» PCC Payroll Cycles"
  description: "Payroll Control Center's payroll cycle and their metrics"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_pcc_by_payroll_cycle.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

}

explore: fact_gp_customer_deliverables {
  label: "Global Payroll Customer Deliverables"
  view_label: "» GP Documents"
  description: "Explore with detailed information for all payroll customer deliverables for each country and entity"

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_customer_deliverables.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.legal_entity_name, dim_legal_entity.country_code, dim_legal_entity.organization_id]
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [dim_organization.company_name]
  }

}

explore: dim_gp_pricing {
  label: "GP Pricing"
  view_label: "» GP Pricing"
  description: "Explore with detailed GP pricing information for gp entities"

  join: dim_gp_treasury_pricing {
    view_label: "GP Treasury Pricing"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_gp_pricing.pricing_id} = ${dim_gp_treasury_pricing.pricing_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_pricing.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.country_code, dim_legal_entity.legal_entity_name, dim_legal_entity.organization_id]
  }

  join: fact_gp_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${fact_gp_organization.organization_id} ;;
    fields: [fact_gp_organization.admin_link_to_org_overview]
  }
}

explore: rpt_payroll_efficiency_detail {
  label: "Core Payroll Efficiency country detail"
  view_label: "» Core Payroll Efficiency country detail"
  description: "Core Payroll efficiency metrics tracked by month and country"

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_efficiency_detail.country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

}

explore: rpt_recurring_items_potential_adopters {
  label: "Recurring Items Feature Potential Adopters"
  view_label: "» Recurring Items Feature Potential Adopters"
  description: "Recurring Items Feature Potential Adopters"

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_recurring_items_potential_adopters.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

}

explore: dim_third_parties {
  label: "Third Party Liabilities and Salaries"
  view_label: "» Third Party"
  description: "Explore with third party definitions based country and entity"

  join: dim_legal_entity {
    view_label: "Entities information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_third_parties.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: fact_third_party_liabilities_calendar {
    view_label: "Third Party Liabitities Calendar"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_third_parties.third_party_id} = ${fact_third_party_liabilities_calendar.third_party_id} ;;
  }

  join: derived_third_parties_calendar_by_country {
    view_label: "Countries Adopted Liabitities Calendar"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_third_parties.third_party_country} = ${derived_third_parties_calendar_by_country.third_party_country} ;;
  }

  join: fact_third_party_entity_mappings {
    view_label: "Third Parties Entities Mapping"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_third_parties.third_party_id} = ${fact_third_party_entity_mappings.third_party_id} ;;
  }

  join: fact_payment_requests {
      view_label: "Payment Requests"
      type: left_outer
      relationship: many_to_many
      sql_on: ${dim_third_parties.third_party_id} = ${fact_payment_requests.method_client_ref}
              and ${dim_third_parties.legal_entity_id} = ${fact_payment_requests.legal_entity_id};;
  }

}

explore: fact_employee_payroll_taxes {
  label: "Employee Payroll Taxes"
  view_label: "» Employee Payroll Taxes"
  description: "This exploration provides an overview of payroll taxes by employee along with their associated tax information."

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_payroll_taxes.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_payroll_taxes.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

}

explore: fact_prm_pcc_activity {
  label: "PRMs Activities in PCC"
  view_label: "» PRMs Activities in PCC"
  description: "This table records PRMs' daily activity of task completions in the PCC."
}

explore: rpt_invoice_and_credit_score {
  label: "EOR invoice and credit score"
  view_label: "» EOR invoice and credit score"
  description: "This report have some EOR invoice, payment and payroll measures per entity and client level for Sarah R. and Nathalia W."

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: inner
    relationship: one_to_one
    sql_on: ${rpt_invoice_and_credit_score.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: dim_gp_report_template_rows {
  label: "GP Custom Template Payroll Submission"
  view_label: "» GP Custom Template Payroll Submission"
  description: "Explore with global payroll report CUSTOM template created by client to bulk edit payroll report"

  join: dim_payroll_report_columns {
    view_label: "Payroll Report Columns"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_report_template_rows.payroll_report_column_id} = ${dim_payroll_report_columns.payroll_report_column_id} ;;
  }

}

explore: fact_gp_payroll_event_bulk_update {
  label: "GP Bulk Edit"
  view_label: "» GP Bulk Edit"
  description: "Explore with global payroll events with payroll report EDITED by client using the bulk update flow"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_gp_payroll_event_bulk_update.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_gp_report_template_rows {
    view_label: "GP report template"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_gp_report_template_rows.payroll_legal_entity_id} ;;
  }
}

explore: rpt_general_ledger_churn {
  label: "Deel General Ledger Churn"
  view_label: "» Deel General Ledger Churn"
  description: "Report to analyze the adoption of the general ledger payroll document generated by deel gl builder by GP entity and GP payroll cycle"

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_general_ledger_churn.organization_id} = ${dim_organization.organization_id} ;;
  }

}

explore: fact_employee_us_saving_contributions {
  label: "US Payroll Employees Saving Accounts Contributions"
  view_label: "» USP Employees Saving Accounts Contributions"
  description: "This explore stores all records on USP employees contributions from their payrolls to saving accounts"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_us_saving_contributions.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_gp_employments {
    view_label: "GP Employees"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_us_saving_contributions.employment_id} = ${dim_gp_employments.employment_id} ;;
  }

  join: dim_profile {
    view_label: "Profiles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_employments.contractor_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_us_saving_contributions.legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }
}

explore: fact_payroll_features_adoption {
  label: "Payroll Features Adoption"
  view_label: "» Payroll Features Adoption"
  description: "This explore stores calculated adoption rate for the payroll features"

  join: fact_jira_issues {
    view_label: "Issues - Epic Info"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_features_adoption.gtm_epic_code} = ${fact_jira_issues.issue_key} ;;
    fields: [fact_jira_issues.assignee_name, fact_jira_issues.gtm_product_vertical,
      fact_jira_issues.gtm_product_team, fact_jira_issues.gtm_product_director,
      fact_jira_issues.gtm_product_ops_manager,fact_jira_issues.gtm_success_metric,
      fact_jira_issues.gtm_release_friendly_name, fact_jira_issues.release_tier,
      fact_jira_issues.current_release_date, fact_jira_issues.issue_summary,
      fact_jira_issues.status_name, fact_jira_issues.current_release_quarter,
      fact_jira_issues.days_since_release, fact_jira_issues.customfield_20409_feature_adoption_baseline,
      fact_jira_issues.customfield_20410_feature_adoption_target]
  }
}

explore: fact_payroll_implement_quality_score {
  label: "Payroll Implement Quality Score"
  view_label: "» Payroll Implement Quality Score"
  description: "This explore stores the first payroll cycles and implement quality scores of new entities"

  join: dim_gp_entities {
    view_label: "GP Legal Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payroll_implement_quality_score.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_country_assignments {
    view_label: "Country Teams"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_country_assignments.country_code} = ${dim_gp_entities.country_code} ;;
    sql_where: ${dim_country_assignments.assigned_role} = 'Payroll Team Lead' ;;

  }

}

explore: derived_g2n_report_item_variances {
  label: "Employees with Variances"
  view_label: "» Employees with Variances"
  description: "This explore stores aggregated variances metrics by contract by month"
}

explore: rpt_eor_payroll_cycle_quality {
  label: "EOR Cycle Quality Framework"
  view_label: "» EOR Cycle Quality Framework"
  description: "V0 framework to assess the quality of EOR cycles and provide insights into why a cycle was bad | neutral | perfect."

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_eor_payroll_cycle_quality.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_eor_payroll_cycle_quality.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.country_code} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

  join: rpt_payroll_quality_by_contract {
    view_label: "Quality by Contract"
    type: left_outer
    relationship: one_to_many
    sql_on: ${rpt_eor_payroll_cycle_quality.payroll_event_id} = ${rpt_payroll_quality_by_contract.payroll_event_id} ;;
  }
}

explore: fact_payout_packages {
  label: "Employments Payout Packages"
  view_label: "» Fact Payout Packages"
  description: "This explore stores employments payout packages and related metrics and information"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payout_packages.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payout_packages.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: fact_payment_requests {
    view_label: "Payment Requests"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payout_packages.payroll_event_id} = ${fact_payment_requests.payroll_event_id} ;;
  }
}

explore: derived_usp_new_state_per_entity {
  label: "US Payroll States by Entity"
  view_label: "» US Payroll States by Entity"
  description: "This explore stores states by clients for US Payroll"

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${derived_usp_new_state_per_entity.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${derived_usp_new_state_per_entity.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }
}

explore: fact_payout_request_changelogs {
  label: "Payout Request Changelogs"
  view_label: "» Payout Request Changelogs"
  description: "This explore stores all the actions for each payout request"

  join: fact_payout_requests {
    view_label: "Payout Requests"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payout_request_changelogs.payout_request_id} = ${fact_payout_requests.payout_request_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payout_requests.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: fact_payout_packages {
    view_label: "Payout Packages"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payout_requests.payout_package_id} = ${fact_payout_packages.payout_package_id} ;;
  }

  join: dim_third_parties {
    view_label: "Third Party Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payout_requests.third_party_id} = ${dim_third_parties.third_party_id} ;;
  }

}

explore: dim_payroll_settings {
  label: "Payroll Settings"
  view_label: "» Payroll Settings"
  description: "Explore with payroll settings also know as pay group"

  join: dim_legal_entity {
    view_label: "Dim Entities"
    type: inner
    relationship: many_to_one
    sql_on: ${dim_payroll_settings.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization  {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_settings.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_payroll_settings.payroll_settings_id} = ${fact_payroll_cycles.payroll_settings_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${fact_admin_tags.organization_id} ;;
  }

  join: dim_third_parties {
    view_label: "Dim Third Parties"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payroll_settings.payroll_legal_entity_id} = ${dim_third_parties.legal_entity_id} ;;
  }

  join: dim_payroll_entities_v2 {
    view_label: "Payroll Entities Fields"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_settings.payroll_legal_entity_id} = ${dim_payroll_entities_v2.payroll_legal_entity_id} ;;
  }

}

explore: fact_payroll_settings_activity_daily {
  label: "Payroll Settings Activity Daily"
  view_label: "» Payroll Settings Activity Daily"
  description: "Explore with payroll settings activity per day"

  join: dim_payroll_settings {
    view_label: "Payroll Setting Dimensions"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payroll_settings_activity_daily.payroll_settings_id} = ${dim_payroll_settings.payroll_settings_id} ;;
  }

  join: dim_organization  {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_settings.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: rpt_payroll_settings_aggregation_daily {
    view_label: "Payroll Settings Metrics"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_settings_activity_daily.calendar_date} = ${rpt_payroll_settings_aggregation_daily.calendar_date} ;;
  }
}

explore: fact_deel_liability_report_items {
  label: "Deel Liability Reports"
  view_label: "» Deel Liability Reports"
  description: "Explore with information about Deel Liability Report and their items"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_deel_liability_report_items.payroll_event_id} ;;
  }
}

explore: derived_third_parties_missing_by_entity {
  label: "Third Parties Missing by Entity"
  view_label: "» Third Parties Missing by Entity"
  description: "Explore with information about missing third parties by entity by country"

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${derived_third_parties_missing_by_entity.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization  {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Settings"
    type: left_outer
    relationship: one_to_many
    sql_on: ${derived_third_parties_missing_by_entity.legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

}

explore: fact_us_tax_registrations {
  label: "US Tax Registrations"
  view_label: "» US Tax Registrations"
  description: "Explore with information about US tax registration and the data associated with each field of each registration."

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_us_tax_registrations.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization  {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_us_tax_registrations.legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }


}

explore: fact_payroll_processing {
  label: "Payroll Processing Base"
  view_label: "» Payroll Processing Base"
  description: "This table centralizes the main information related to the payroll cycle at contract level from various data sources. The table contains data on gross to net (G2N) reports, payment requests, payslips and payroll cycle dimensions."


  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization  {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join:  fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_processing.payroll_organization_id} = ${fact_admin_tags.organization_id}  ;;
  }

  join:  employee_tax_documents {
    view_label: "Employment Tax Documents"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_processing.contract_oid} = ${employee_tax_documents.contract_oid}  ;;
  }

  join:  dim_contracts {
    view_label: "Dim Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.contract_oid} = ${dim_contracts.contract_oid}  ;;
    fields: [dim_contracts.contract_oid, dim_contracts.is_active_now, dim_contracts.activated_at_date, dim_contracts.deactivated_at_date, dim_contracts.compensation_currency, dim_contracts.employment_country, dim_contracts.name, dim_contracts.client_job_title, dim_contracts.compensation_rate, dim_contracts.compensation_scale, dim_contracts.compensation_currency]
  }

  join:  fact_payroll_adjustments {
    view_label: "Payroll Adjustments Integrations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_processing.contract_id} = ${fact_payroll_adjustments.contract_id} and  ${fact_payroll_processing.payroll_event_id} = ${fact_payroll_adjustments.payroll_event_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
    fields: [fact_payroll_cycles.has_payroll_vendor_integration, fact_payroll_cycles.is_payspace_active, fact_payroll_cycles.vendor, fact_payroll_cycles.has_rtp_enabled, fact_payroll_cycles.rtp_integration_created_date, fact_payroll_cycles.rtp_integration_created_month, fact_payroll_cycles.vendor_entity_created_date, fact_payroll_cycles.vendor_entity_created_month, fact_payroll_cycles.vendor_entity_created_week, fact_payroll_cycles.expected_pay_date, fact_payroll_cycles.expected_payroll_approval_date, fact_payroll_cycles.expected_payroll_funding_date, fact_payroll_cycles.expected_payroll_publishing_date, fact_payroll_cycles.expected_payslips_published_date, fact_payroll_cycles.expected_payroll_submission_date, fact_payroll_cycles.expected_payroll_publishing_date, fact_payroll_cycles.icp_id, fact_payroll_cycles.icp_name, fact_payroll_cycles.is_payroll_approved, fact_payroll_cycles.is_first_parallel_cycle, fact_payroll_cycles.is_first_regular_cycle, fact_payroll_cycles.is_first_regular_cycle_approved]
  }

  join: dim_payroll_employments {
    view_label: "Employment"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.contract_oid} = ${dim_payroll_employments.contract_oid} ;;
    fields: [dim_payroll_employments.vendor, dim_payroll_employments.contract_oid, dim_payroll_employments.is_migrated_from_previous_payroll_provider, dim_payroll_employments.employment_created_date, dim_payroll_employments.employment_created_month, dim_payroll_employments.is_onboarding_integrated_api, dim_payroll_employments.is_payspace_active, dim_payroll_employments.max_created_date, dim_payroll_employments.payroll_legal_entity_id, dim_payroll_employments.max_dl_created_date, dim_payroll_employments.country]
  }

  join: data_changes_management_logs {
    view_label: "Employment Data Changes"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_processing.contract_oid} = ${data_changes_management_logs.employee_contract_oid} ;;
  }

  join: payroll_packages {
    view_label: "Payroll Packages"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${payroll_packages.payroll_event_external_id} ;;
  }

  join: dim_country_extended {
    view_label: "Payroll Legal Entity Country Dim"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.payroll_legal_entity_country_code} = ${dim_country_extended.alpha_2} ;;
  }

  join: derived_custom_statuses_unified_definitions {
    view_label: "Categories Payroll Custom Statuses"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payroll_processing.payroll_event_id} = ${derived_custom_statuses_unified_definitions.payroll_event_id} and  ${fact_payroll_processing.contract_oid} = ${derived_custom_statuses_unified_definitions.contract_oid} ;;
  }

  join: fact_payout_packages {
    view_label: "Payout Packages"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.payout_package_id} = ${fact_payout_packages.payout_package_id} ;;
  }

}

explore: fact_payspace_entity_metrics {
  label: "Payspace Metrics by Entity / Country / Month / Revenue Type"
}

explore: fact_payroll_calendar_change_log {
  label: "Payroll Calendar Change Log"
  view_label: "» Payroll Calendar Change Log"
  description: "Explore with all payroll calendar change per entity and payroll settings"

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_calendar_change_log.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.country_code, dim_legal_entity.organization_id, dim_legal_entity.legal_entity_name]
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
    fields: [dim_organization.company_name, dim_organization.company_name, dim_organization.company_size]
  }
}

explore: rpt_all_payroll_companies_base {
  label: "Payroll Acquired Companies Measures"
  view_label: "» Payroll Acquired Companies Measures"
  description: "Explore with high-level metrics for payroll aquired companies like PayGroup or PaySpace"
}

explore: rpt_eor_reconciliation {
  label: " Reconciliation EOR"
  view_label: "» Reconciliation EOR"
  description: "Explore with amount reconciliation for EORs using G2N report data and invoice data"
}

explore: dim_payroll_employments {
  label: "Employments"
  view_label: "» Employments"
  description: "This explore stores the current state of allpayroll employments (GP, PEO and EOR) at the level of employment granularity"

  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_employments.country} = ${dim_country.alpha_2} ;;
    fields: [dim_country.country]
  }

}

explore: rpt_payroll_quality_by_contract {
  label: "Payroll Quality V2 - By Contract"
  view_label: "» Payroll Quality V2 - By Contract"
  description: "V2 framework to assess the quality of payroll processing by each contract in a payroll cycle"

  join: derived_payroll_quality_by_cycle_v2 {
    view_label: "V2 Payroll Quality by Cycle"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_quality_by_contract.payroll_event_id} = ${derived_payroll_quality_by_cycle_v2.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_quality_by_contract.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_payroll_entities{
    view_label: "Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_quality_by_contract.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

  join: fact_payroll_cycles{
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_quality_by_contract.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_entity_assignments {
    view_label: "Current PRM Entity Assignment"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_cycles.payroll_legal_entity_id} = ${dim_entity_assignments.legal_entity_id} ;;
    sql_where:  ${dim_entity_assignments.assigned_role} = 'PRM' ;;
  }

  join: dim_country_assignments {
    view_label: "Current Payroll Regional Lead"
    type: left_outer
    relationship: many_to_many
    sql_on: ${rpt_payroll_quality_by_contract.payroll_legal_entity_country_code} = ${dim_country_assignments.country_code} ;;
    sql_where:  ${dim_country_assignments.assigned_role} = 'Payroll Regional Lead' ;;
    fields: [dim_country_assignments.assigned_user_id, dim_country_assignments.assigned_email, dim_country_assignments.assigned_full_name]
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
    fields: [is_pay_group, fact_admin_tags.is_tlc_client, fact_admin_tags.tag_name, fact_admin_tags.tag_id, fact_admin_tags.admin_org_link]
  }

  join: fact_ops_support_cases {
    view_label: "Support Cases"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_ops_support_cases.payroll_event_id}
      and ${dim_organization.organization_id} = ${fact_ops_support_cases.organization_id};;
  }

  join: salesforce_users {
    view_label: "CSM"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_organization.csm_email} = ${salesforce_users.email} ;;
  }

}

explore: fact_paygroup_entity_data {
  label: "Paygroup Entity Data"
  view_label: "» Paygroup Entity Data"
  description: "This explore stores the entity level of paygroup data. Data injested from google sheets provided by Paygroup"
}


explore: fact_payroll_components {
  label: "Payroll Components"
  view_label: "» Payroll Components"
  description: "This explore stores the payroll components data on component granularity"

  join: fact_payroll_cycles{
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_components.payroll_legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
    fields: [experience_type, has_embedded_payroll_enabled]
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_components.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_country {
    view_label: "Country Dimensions"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_components.country_code} = ${dim_country.alpha_2} ;;
  }

}

explore: dim_payroll_entities {
  label: "Payroll Entities"
  view_label: "» Payroll Entities"
  description: "Explore with all entities running payroll, in other words, with at least one payroll seeting active"

  join: fact_organization_christmas_early_payout {
    view_label: "Christmas Early Payout"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payroll_entities.organization_id} = ${fact_organization_christmas_early_payout.organization_id} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_entities.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_entities.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id}  ;;
  }

  join: dim_profile {
    view_label: "Profile Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_christmas_early_payout.profile_id} = ${dim_profile.profile_id} ;;
  }

}

explore: dim_organization {
  label: "Christmas Early Payout"
  view_label: "» Dim Organizations"
  description: "Explore with all organizations (clients) and the Christmas Early Payout data"

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${dim_legal_entity.organization_id} ;;
  }

  join: fact_organization_christmas_early_payout {
    view_label: "Christmas Early Payout"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${fact_organization_christmas_early_payout.organization_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

  join: dim_profile {
    view_label: "Profile Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_christmas_early_payout.profile_id} = ${dim_profile.profile_id} ;;
  }

  join: dim_account_enriched {
    view_label: "Enriched: Account"
    relationship: many_to_one
    sql_on: ${dim_organization.account_id} = ${dim_account_enriched.account_id} ;;
  }

}

explore: derived_third_party_g2n_mappings {
  label: "Third Parties and G2N Mappings"
  view_label: "» Third Parties and G2N Mappings"
  description: "This explore stores third parties and their mapping to G2N groups"
}

explore: derived_payroll_inputs_coverage_for_native_engine {
  label: "Payroll Inputs Coverage for Native Engine"
  view_label: "» Payroll Inputs Coverage for Native Engine"
  description: "This explore provides the understanding of country coverage for payroll inputs if we automate them with integration"
}

explore: derived_jira_issues_for_native_engine {
  label: "Jira Issues Native Engine"
  view_label: "» Jira Issues Native Engine"
  description: "This explore consists custom data about jira issues for Native Engine project"
}


explore: fact_gp_anomaly_detection_triggers {
  label: "GP Anomaly Detection Triggers"
  view_label: "» GP Anomaly Detection Triggers"
  description: "This explore stores anomaly detection and reporting triggers for GP clients, along with related details about each trigger"

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_anomaly_detection_triggers.organization_id} = ${dim_gp_entities.organization_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_anomaly_detection_triggers.organization_id} = ${dim_organization.organization_id} ;;

  }

}

explore: rpt_payroll_forecast {
  label: "GP&EOR Payroll Forecast"
  view_label: "» GP&EOR payroll forecast"
  description: "This explore stores predict for payroll values for the GP and EOR contracts for the 6 month ahead"

  join: dim_legal_entity {
    view_label: "Dim Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.legal_entity_id}  = ${rpt_payroll_forecast.legal_entity_id};;
  }

  join: dim_organization {
    view_label: "Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.organization_id} = ${rpt_payroll_forecast.organization_id};;
  }
}

explore: rpt_payroll_processing_time_efficiency {
  label: "Payroll Processing Time Efficiency"
  view_label: "» GP&Payroll Processing TIme Efficiency"
  description: "This is a reporting table aggregated at the payroll cycle level to measure efficiency in payroll processing, specifically in terms of time and PRM assignments"

  join: dim_payroll_entities {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_entities.payroll_legal_entity_id}  = ${rpt_payroll_processing_time_efficiency.payroll_legal_entity_id};;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payroll_cycles.payroll_event_id}  = ${rpt_payroll_processing_time_efficiency.payroll_event_id};;
  }
}

explore: rpt_prm_country_assignment_by_month {
  label: "PRM Country Assignment by Month"
  view_label: "» PRM Country Assignment by Month"
  description: "This is a reporting table aggregated at the monthly PRM level, showing country assignments for each PRM"
  }

explore: fact_payroll_parsing_engine_batches {
  label: "Payroll Parsing Engine Batches"
  view_label: "» Payroll Parsing Engine Batches"
  description: "Table to register usage of the feature with payroll parsing engine.
Feature description: https://docs.google.com/document/d/1JgEBsqexpcb9KfY4ryIxR2jpylpPEQBCht_b1MaBB_8/edit?tab=t.0#heading=h.nmtts8ti32wk"

  join: dim_gp_entities {
    view_label: "GP Entities Details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_parsing_engine_batches.legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.organization_id} = ${dim_organization.organization_id} ;;
  }

}

explore: rpt_payroll_processing_time_spent_per_cycle {
  label: "Payroll Processing Efficiency Metrics"
  view_label: "» Payroll Processing Efficiency Metrics"
  description: "The reporting table displays the time spent on each milestone task within a given payroll cycle"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_processing_time_spent_per_cycle.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "All Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_processing_time_spent_per_cycle.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_processing_time_spent_per_cycle.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payroll_entities.organization_id} = ${fact_admin_tags.organization_id}  ;;
    fields: [is_pay_group, fact_admin_tags.is_tlc_client, fact_admin_tags.tag_name, fact_admin_tags.tag_id, fact_admin_tags.admin_org_link]
  }
}

explore: derived_gp_contract_movements_sankey {
  label: "GP Active Contracts Movements"
  view_label: "» GP Active Contracts Movements"
  description: "The reporting table dispays the contract movements for the last two complete month. Build to support sankey diagram in reporting"
}

explore: derived_gp_msa_sla_by_clients {
  label: "GP MSA SLA by CLients"
  view_label: "» GP MSA SLA by Clients"
  description: "The reporting table calculate whether the client had their MSA SLAs breached"
}

explore: derived_payroll_payslips_per_prm {
  label: "Published Payslips and Completed Payroll Cycles per PRM"
  view_label: "» Published Payslips and Completed Payroll Cycles per PRM"
  description: "The reporting table calculates the number of completed payroll cycles and published payslips attributed to each assigned PRM"

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${derived_payroll_payslips_per_prm.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id}  ;;
    fields: [is_pay_group, fact_admin_tags.is_tlc_client, fact_admin_tags.tag_name, fact_admin_tags.tag_id, fact_admin_tags.admin_org_link]
  }

  join: rpt_payroll_entities_complexity_score {
    view_label: "Payroll Complexity by Entity"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${derived_payroll_payslips_per_prm.payroll_legal_entity_id} = ${rpt_payroll_entities_complexity_score.legal_entity_id};;
  }

  join: rpt_payroll_country_complexity_score {
    view_label: "Payroll Complexity by Country"
    type: left_outer
    relationship: one_to_one
    sql_on:  ${rpt_payroll_entities_complexity_score.country_code} = ${rpt_payroll_country_complexity_score.country_code};;
  }
}

explore: fact_third_party_entity_mappings {
  label: "Third Party Mapping to Entity and G2N"
  view_label: "» Third Party Mapping to Entity"
  description: "This fact table stores information on the mapping between third parties and entities, with each row representing a unique third party-to-entity relationship."

  join: fact_third_party_g2n_mapping_groups {
    view_label: "Third Party Mapping to G2N"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_third_party_entity_mappings.third_party_id} = ${fact_third_party_g2n_mapping_groups.third_party_id} ;;
  }

  join: dim_third_parties {
    view_label: "Third Parties"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_third_party_entity_mappings.third_party_id} = ${dim_third_parties.third_party_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_third_party_g2n_mapping_groups.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_third_party_entity_mappings.legal_entity_country_code} = ${dim_payroll_entities.country_code} ;;
    fields: [dim_payroll_entities.country_code, dim_payroll_entities.count_payroll_entities]
  }

}

explore: fact_parallel_run {
  label: "Parallel Run Comparison"
  view_label: "» Parallel Run Comparison"
  description: "This table contains the details of a parallel comparison run, including information about the comparison mapping, legal entity, payroll events, success or failure status, threshold values, and timestamps for completion and data upload"

  join: fact_parallel_run_comparison_details {
    view_label: "Parallel Run Comparison Details"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_parallel_run.comparison_run_id} = ${fact_parallel_run_comparison_details.comparison_run_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_parallel_run.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.legal_entity_id, dim_legal_entity.legal_entity_name, dim_legal_entity.organization_id, dim_legal_entity.payroll_type, dim_legal_entity.country_code]
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_parallel_run.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
    fields: [fact_payroll_cycles.payroll_event_id, fact_payroll_cycles.payroll_settings_id,
      fact_payroll_cycles.cycle_type, fact_payroll_cycles.is_parallel_payroll,
      fact_payroll_cycles.payroll_event_created_raw, fact_payroll_cycles.payroll_event_created_time, fact_payroll_cycles.payroll_event_created_date, fact_payroll_cycles.payroll_event_created_week, fact_payroll_cycles.payroll_event_created_month, fact_payroll_cycles.payroll_event_created_quarter,
      fact_payroll_cycles.payroll_event_created_year, fact_payroll_cycles.cycle_start_raw,
      fact_payroll_cycles.cycle_start_date, fact_payroll_cycles.cycle_start_week,
      fact_payroll_cycles.cycle_start_month, fact_payroll_cycles.cycle_start_quarter,
      fact_payroll_cycles.cycle_start_year, fact_payroll_cycles.cycle_end_raw,
      fact_payroll_cycles.cycle_end_date, fact_payroll_cycles.cycle_end_week,
      fact_payroll_cycles.cycle_end_month, fact_payroll_cycles.cycle_end_quarter,
      fact_payroll_cycles.cycle_end_year, fact_payroll_cycles.payroll_event_type,
      fact_payroll_cycles.experience_type, fact_payroll_cycles.count]
  }

  join: dim_user {
    view_label: "PIM Fields"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_parallel_run.created_by_user_id} = ${dim_user.user_id} ;;
    fields: [dim_user.email]
  }
}

explore: rpt_payroll_pricing_and_billing_by_contract {
  label: "Payroll Pricing and Billing per Cycle"
  view_label: "» Payroll Pricing and Billing per Cycle"
  description: "This table provides interim reporting on the comparison between fee pricing and actual invoiced billing per GP cycle"

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_pricing_and_billing_by_contract.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_payroll_pricing_and_billing_by_contract.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join:  fact_invoices {
    from: dim_child_invoices
    view_label: "Payroll Invoices"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_payroll_pricing_and_billing_by_contract.invoice_id} = ${fact_invoices.invoice_id}  ;;
    fields: [
      fact_invoices.issued_date,
      fact_invoices.status,
      fact_invoices.payment_amount_usd,
      fact_invoices.paid_date,
      fact_invoices.paid_month
    ]
  }

  join: invoice_attributes {
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.invoice_id} = ${invoice_attributes.invoice_id}  ;;
    fields: [invoice_attributes.receivable_status]
  }

}

explore: fact_us_registrations {
  label: "US Registrations"
  view_label: "» US Registrations"
  description: "This table provides reporting to US registrations product. Relevant for PEO and USP clients."

  join: fact_us_registrations_communications {
    view_label: "US Registration Communications"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_us_registrations.middesk_registration_oid} = ${fact_us_registrations_communications.middesk_registration_oid} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_us_registrations.legal_entity_id} = ${dim_legal_entity.legal_entity_id};;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_us_registrations.organization_id} = ${dim_organization.organization_id};;
  }
}

explore: fact_payroll_report_items {
  label: "Payroll Report Items"
  view_label: "» Payroll Report Items"
  description: "Explore with payroll report items used to input and calculate employee compensation.
      Available items depend on whether Payroll Components are set up for the entity
       and it can include various components like bonuses, allowances, expenses, etc."

  join: dim_payroll_report_columns {
    view_label: "Payroll Report Columns Data"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payroll_report_items.payroll_report_column_id} = ${dim_payroll_report_columns.payroll_report_column_id} ;;
  }

  join: fact_payroll_processing {
    view_label: "Payroll Cycle and Contracts Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_report_items.employment_payroll_event_id} = ${fact_payroll_processing.employment_payroll_event_id} ;;
  }

  join: dim_user {
    view_label: "Payroll Report Item Last Changer"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_report_items.last_change_by} = ${dim_user.user_id} ;;
    fields: [dim_user.email]
  }

  join: dim_organization {
    view_label: "Payroll Organization - Dim Org Data" # adding it to get account_id to join dim_account_enriched
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_processing.payroll_organization_id} = ${dim_organization.organization_id} ;;
    }

  join: dim_account_enriched {
    view_label: "Dim Account Enriched"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_organization.account_id} = ${dim_account_enriched.account_id} ;;
  }

}

explore: rpt_payroll_okrs_incorrect_profiles_created {
  label: "Incorrect Contracts Created to Payroll Connect Entities"
  view_label: "» Incorrect Contracts Created to Payroll Connect Entities"
  description: "Explore with HRIS contracts, both deleted and not deleted, that are linked to Payroll Connect entities. This helps identify potentially mistaken HRIS contracts that were likely intended to be Payroll Connect contracts."

  join: dim_date {
    view_label: "Dates"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_date.date} = ${rpt_payroll_okrs_incorrect_profiles_created.contract_created_date} ;;
    fields: [
      dim_date.date_time_date,
      dim_date.date_time_day_of_week,
      dim_date.date_time_month,
      dim_date.date_time_quarter,
      dim_date.date_time_time,
      dim_date.date_time_week,
      dim_date.date_time_year
      ]
  }

}

explore: fact_g2n_retrieval {
  label: "G2N Retrieval"
  view_label: "» G2N Retrieval"
  description: "Temporary table to query G2N retrieval events created after the G2N report has been uploaded to Deel's system in S3.The events includes all vendors (third party and deel software)."

  join: dim_legal_entity {
    view_label: "Legal Entity Data"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_g2n_retrieval.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_profile {
    view_label: "G2N Retrieval Trigger Email"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_g2n_retrieval.triggered_by_profile_id} = ${dim_profile.profile_id} ;;
    fields: [dim_profile.email]
  }

  join: fact_payroll_cycles {
    view_label: "Payroll cycle dimensions"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_g2n_retrieval.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: fact_payroll_entry_sync_results {
    view_label: "Payroll sync results"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payroll_cycles.payroll_event_id} = ${fact_payroll_entry_sync_results.payroll_event_id} ;;
  }

}

explore: rpt_native_engine_usage {
  label: "Deel Local Reporting"
  view_label: "» Deel Local Reporting"
  description: "Reporting table to calculate Deel Local usage and adoption"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_native_engine_usage.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_native_engine_usage.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }
}

explore: dim_payroll_calendar_change_requests {
  label: "Self-Serve Calendar Change Requests"
  view_label: "» Self-Serve Calendar Change Requests"
  description: "Explore with requests submitted and changes on the self-serve payroll calendars"

  join: fact_payroll_calendar_change_differences {
    view_label: "Calendar Changes Details"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_payroll_calendar_change_requests.payroll_calendar_change_request_id} = ${fact_payroll_calendar_change_differences.payroll_calendar_change_request_id} ;;
  }

  join: dim_gp_entities {
    view_label: "Entities Details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_calendar_change_requests.legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles Details"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_payroll_calendar_change_differences.payroll_calendar_id} = ${fact_payroll_cycles.payroll_calendar_id} ;;
  }

  join: requested_by_user {
    from: dim_user
    view_label: "Requested by User"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payroll_calendar_change_requests.requested_by_user_id} = ${requested_by_user.user_id} ;;
    fields: [requested_by_user.email]
  }

  join: reviewed_by_user {
    from: dim_user
    view_label: "Reviewed by User"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payroll_calendar_change_differences.reviewed_by_user_id} = ${reviewed_by_user.user_id} ;;
    fields: [reviewed_by_user.email]
  }
}

explore: dim_usp_addresses {
  label: "Dim USP Addresses"
  view_label: "» Dim USP Addresses"

  join: dim_legal_entity {
    view_label: "Dim Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_usp_addresses.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_organization {
    view_label: "Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
  }

}

explore: derived_lifecycle_quality_framework {
  label: "Lifecycle Quality Framework"
  view_label: "» Lifecycle Quality Framework"
  description: "This explore contains the lifecycle quality score. It's a temporary resource for data exploration during development. It will be removed once the final output is implemented"

  join: derived_lifecycle_quality_framework_unaggregated {
    view_label: "Unaggregated Data"
    type: left_outer
    relationship: one_to_many
    sql_on: ${derived_lifecycle_quality_framework.payroll_legal_entity_id} = ${derived_lifecycle_quality_framework_unaggregated.payroll_legal_entity_id} ;;
  }

}

explore: fact_us_registrations_communications {
  view_label: "» US Registration Communications"
  label: "US Registration Communications"
}

explore: rpt_payroll_complexity_by_entity {
  view_label: "» Payroll Complexity by Entity"
  label: "Payroll Complexity by Entity"

  join: dim_gp_entities {
    view_label: "Dim GP Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${rpt_payroll_complexity_by_entity.legal_entity_id} ;;
  }

    join: derived_payroll_payslips_per_prm {
      view_label: "PRM Payslips and Cycles"
      type: left_outer
      relationship: one_to_many
      sql_on: ${rpt_payroll_complexity_by_entity.legal_entity_id} = ${derived_payroll_payslips_per_prm.payroll_legal_entity_id}
        and ${rpt_payroll_complexity_by_entity.activity_month} = ${derived_payroll_payslips_per_prm.cycle_start_month} ;;
  }

}

explore: fact_admin_tags {
  view_label: "» PYG Organization Tags"
  label: "PYG Migration Reporting"
  sql_always_where: ${fact_admin_tags.tag_id} in ('1732', '2565', '2564', '2566') and  ${fact_admin_tags.organization_id} is not null;;

  join: derived_pyg_migration_tags {
    view_label: "PYG Statuses Tags"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_admin_tags.organization_id} =  ${derived_pyg_migration_tags.organization_id};;
  }

  join: dim_legal_entity {
    view_label: "Legal Entities"
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_admin_tags.organization_id} = ${dim_legal_entity.organization_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_admin_tags.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
  }

  join: derived_payroll_quality_by_cycle_v2 {
    view_label: "Payroll Cycles Quality"
    type: left_outer
    relationship: one_to_one
    sql_on:  ${fact_payroll_cycles.payroll_event_id} = ${derived_payroll_quality_by_cycle_v2.payroll_event_id};;
  }

  join: gainsight_success_plan {
    view_label: "GS Success Plan"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${gainsight_success_plan.organization_id} ;;
  }

  join: dim_entity_assignments {
    view_label: "Entitiy Assigments"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${dim_entity_assignments.legal_entity_id} ;;
  }

  join: dim_third_parties {
    view_label: "Third Party Liabilities and Salaries"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_third_parties.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

}

explore: fact_usp_omitted_payroll_cycles {
  view_label: "» US Payroll Omitted Payroll Events"
  label: "US Payroll Omitted Payroll Events"

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_usp_omitted_payroll_cycles.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id};;
  }

  join: dim_gp_entities {
    view_label: "Dim GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
  }
}

  explore: fact_payroll_data_sync_hub {
    view_label: "» Payroll Data Sync Hub"
    label: "Payroll Data Sync Hub"

    join: dim_contracts {
      type: left_outer
      relationship: many_to_one
      sql_on: ${fact_payroll_data_sync_hub.contract_oid} = ${dim_contracts.contract_oid};;
    }

    join: contract_owning_legal_entities {
      from: dim_legal_entity
      view_label: "Contract Owning Legal Entity Info"
      type: left_outer
      relationship: many_to_one
      sql_on: ${dim_contracts.contract_owning_legal_entity_id} = ${contract_owning_legal_entities.legal_entity_id};;
      fields: [contract_owning_legal_entities.legal_entity_id, contract_owning_legal_entities.legal_entity_name]
    }

    join: client_legal_entities {
      from: dim_legal_entity
      view_label: "Client Legal Entity Info"
      type: left_outer
      relationship: many_to_one
      sql_on: ${dim_contracts.client_legal_entity_id} = ${client_legal_entities.legal_entity_id};;
      fields: [client_legal_entities.legal_entity_id, client_legal_entities.legal_entity_name]
    }

}

    explore: fact_contract_rate_codes {
      view_label: "» Payroll Contract Rate Codes"
      label: "Payroll Contract Rate Codes"

    join: dim_contracts {
      type: left_outer
      relationship: many_to_one
      sql_on: ${fact_contract_rate_codes.contract_id} = ${dim_contracts.contract_id};;
      fields: [dim_contracts.contract_id, dim_contracts.contract_oid, dim_contracts.worker_name, dim_contracts.worker_first_name, dim_contracts.worker_last_name, dim_contracts.status, dim_contracts.country]
    }

    join: dim_gp_employments {
      type: left_outer
      relationship: many_to_one
      sql_on: ${fact_contract_rate_codes.contract_id} = ${dim_gp_employments.gp_contract_id};;
      fields: [dim_gp_employments.gp_contract_id, dim_gp_employments.contract_oid, dim_gp_employments.payroll_settings_id, dim_gp_employments.payroll_settings_name, dim_gp_employments.employee_number, dim_gp_employments.admin_link_to_contract]
    }

    join: dim_payroll_settings {
      type: left_outer
      view_label: "Payroll Settings"
      relationship: many_to_one
      sql_on: ${dim_gp_employments.payroll_settings_id} = ${dim_payroll_settings.payroll_settings_id};;
      fields: [dim_payroll_settings.payroll_settings_id, dim_payroll_settings.payroll_settings_name, dim_payroll_settings.cycle_type, dim_payroll_settings.is_payroll_entity_setting_active]
    }

    join: dim_legal_entity {
      type: left_outer
      relationship: many_to_one
      sql_on: ${fact_contract_rate_codes.legal_entity_id} = ${dim_legal_entity.legal_entity_id};;
      fields: [dim_legal_entity.legal_entity_id, dim_legal_entity.legal_entity_name]
    }

    join: dim_organization {
      type: left_outer
      relationship: many_to_one
      sql_on: ${fact_contract_rate_codes.organization_id} = ${dim_organization.organization_id};;
      fields: [dim_organization.organization_id, dim_organization.company_name]
    }

    join: dim_payroll_entities_v2 {
      type: left_outer
      view_label: "Payroll Entities"
      relationship: many_to_one
      sql_on: ${fact_contract_rate_codes.legal_entity_id} = ${dim_payroll_entities_v2.payroll_legal_entity_id};;
      fields: [dim_payroll_entities_v2.payroll_legal_entity_id, dim_payroll_entities_v2.list_prm_email]
    }

      join: fact_payroll_cycles {
        type: left_outer
        relationship: many_to_many
        sql_on: ${dim_gp_employments.payroll_settings_id} = ${fact_payroll_cycles.payroll_settings_id};;
      }
}

explore: derived_prm_wfm {
  from: derived_prm_wfm
  label: "PRM WFM Contracts per PRM per Month"
  group_label: "PRM WFM"   # optional; replace view_label

  join: dim_payroll_entities_v2 {
    type: left_outer
    view_label: "Payroll Entities"
    relationship: many_to_one
    sql_on: ${derived_prm_wfm.payroll_legal_entity_id} = ${dim_payroll_entities_v2.payroll_legal_entity_id} ;;
  }

}

explore: fact_provider_change_log_mapped {
  view_label: "» Provider Change Log Data"
  label: "Provider Change Log Data"

  join: dim_legal_entity {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_provider_change_log_mapped.deel_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: fact_deel_local_payroll_cycles {
  view_label: "» Deel Local Payroll Cycles"
  label: "Deel Local Payroll Cycles"

}

explore: fact_entity_employee_sync {
  view_label: "» Entity Employee Sync"
  label: "Entity Employee Sync"

  join: dim_legal_entity {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_entity_employee_sync.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}
