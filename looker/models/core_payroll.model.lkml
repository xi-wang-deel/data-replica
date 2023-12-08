connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_payroll/*/*/*.view.lkml"
include: "../views/dbt_postgres_rds/dim_team.view.lkml"
include: "../views/dbt_deel_employment/*.view.lkml"
include: "../views/dbt_deel_payroll_qa/*/*.view.lkml"
include: "../views/dbt_contracts/*.view.lkml"
include: "../views/dbt_product/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_simplesat/*/*.view.lkml"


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

  join: fact_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_support_messages.affected_employee_contract_id} = ${fact_contracts.contract_id} ;;
  }

}

explore: data_changes_management_logs {
  label: "Employee Data Changes"
  view_label: "» Employee Data Changes"
  description: "This explore is designed to present data related to change management in the Analytics database."

  join: fact_contracts {
    view_label: "Contract Types & Status"
    type: left_outer
    relationship: many_to_one
    sql_on: ${data_changes_management_logs.employee_contract_oid} = ${fact_contracts.contract_oid} ;;
    fields: [fact_contracts.contract_type, fact_contracts.contract_type_group, fact_contracts.is_active_now]
  }
}


explore: eor_offcycle_payroll_requests {
  label: "EOR On-Demand Payroll Requests"
  view_label: "» EOR On-Demand Payroll Requests"
  description: "This explore contains data related to all off-cycle payroll requests for EOR."

  join: fact_invoices {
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
    fields: [adjustment_request_id, payroll_report_column_system_name, created_date, last_verified_date, last_verifier_email, adjustment_category_group_name, last_verification_escalation_description, last_verification_escalation_reason]
  }

  join: fact_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.contract_oid} = ${fact_contracts.contract_oid} ;;
    fields: [fact_contracts.client_legal_entity_id]
  }

  join: dim_legal_entity {
    view_label: "Legal Entity Names"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.legal_entity_name]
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

  join: dim_profile {
    view_label: "Approver Profile Info"
    type: left_outer
    relationship: many_to_one
    sql_on: ${employee_tax_documents.approved_by_id} = ${dim_profile.users_id} ;;
    fields: [dim_profile.email, dim_profile.name]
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
}

explore: fact_payslips {
  label: "Payslips"
  view_label: "» Payslips"
  description: "This explore is designed to display payslips for EOR, GP, PEO, and HRIS contracts."

  join: fact_eor_payslip_approvals {
    view_label: "Payslip Approvals"
    type: inner
    relationship: one_to_one
    sql_on: ${fact_payslips.payslip_id} = ${fact_eor_payslip_approvals.payslip_id} ;;
  }

  join: fact_contracts {
    view_label: "Contracts"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_payslips.contract_oid} = ${fact_contracts.contract_oid} ;;
  }

  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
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

}

explore: payroll_qa_flags {
  label: "Payroll QA Flags"
  description: "This table holds the source records for the Deel Payroll QA Flags database."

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