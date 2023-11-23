connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_product/core_payroll/*/*.view.lkml"
include: "../views/dbt_postgres_rds/dim_team.view.lkml"
include: "../views/dbt_deel_employment/*.view.lkml"
include: "../views/dbt_product/global_payroll/base/*.view.lkml"
include: "../views/dbt_deel_payroll_qa/*/*.view.lkml"
include: "../views/dbt_contracts/*.view.lkml"

################
#---EXPLORES---#
################

explore: payroll_support_messages {
  label: "Payroll Support Messages"

  join: fact_deel_employment_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${payroll_support_messages.payroll_event_id} = ${fact_deel_employment_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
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

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${data_changes_management_logs.employee_contract_oid} = ${fact_contracts.contract_oid} ;;
    fields: [fact_contracts.contract_type, fact_contracts.contract_type_group, fact_contracts.is_active_now]
  }
}


explore: eor_offcycle_payroll_requests {
  label: "On Demand Payroll Requests"

  join: fact_invoices {
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_offcycle_payroll_requests.invoice_id} = ${fact_invoices.invoice_id} ;;
    fields: [fact_invoices.invoice_id, fact_invoices.admin_dash_link,  fact_invoices.created_date,
      fact_invoices.issued_date, fact_invoices.issued_week, fact_invoices.issued_month , fact_invoices.issued_quarter, fact_invoices.paid_date]
  }

  join: eor_adjustment_requests {
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_offcycle_payroll_requests.one_off_payment_id} = ${eor_adjustment_requests.one_off_payment_id} ;;
    fields: [adjustment_request_id, payroll_report_column_system_name, created_date, last_verified_date, last_verifier_email, adjustment_category_group_name, last_verification_escalation_description, last_verification_escalation_reason]
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_offcycle_payroll_requests.contract_oid} = ${fact_contracts.contract_oid} ;;
    fields: [fact_contracts.client_legal_entity_id]
  }

  join: dim_legal_entity {
    view_label: "Legal Entity Name"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [dim_legal_entity.legal_entity_name]
  }
}

explore: employee_tax_documents {
  label: "Employee Tax Documents"

  join: dim_legal_entity {
    view_label: "Client Legal Entity"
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
    view_label: "Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: payroll_packages {
  label: "Payroll Packages"

  join: entity {
    from: dim_legal_entity
    view_label: "Entity"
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
    view_label: "GP Entity"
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
  label: "Snapshot of active employees in each payroll cycle along with their corresponding payment request data points"

  join: fact_deel_employment_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_payroll_cycles.payroll_event_id} = ${fact_deel_employment_payroll_cycles.payroll_event_id} ;;
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_employee_payroll_cycles.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}
