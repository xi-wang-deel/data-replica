include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_expenses.view.lkml"
view: +dim_gp_expenses {

  ############## CUSTOM DIMENSIONS ###################



  ############## MEASURES ###################

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

  measure: count_payroll_cycles {
    type: count_distinct
    description: "Distinct count of Payroll Cycles defined by unique occurence of the payroll event id"
    sql: ${payroll_event_id} ;;
    drill_fields: [drill_set*]
  }

  measure: count_expenses {
    type: count_distinct
    description: "Distinct count of Expenses defined by the unique occurence of the GP Expense Request ID"
    sql: ${expense_request_id} ;;
    drill_fields: [drill_set*]
  }

  measure: avg_expenses_per_payroll_cycles {
    type: number
    description: "Average expense requests per Payroll cycles"
    sql: iff(${count_payroll_cycles} = 0, null, ${count_expenses}/${count_payroll_cycles}) ;;
    value_format_name: decimal_2
    drill_fields: [drill_set*]
  }

  measure: count_approved_expenses {
    type: count
    description: "Filtered count of expenses, specifically those in Approved Status"
    filters: [status: "APPROVED"]
    drill_fields: [drill_set*]
  }

  measure: count_pending_expenses {
    type: count
    description: "Filtered count of expenses, specifically those in Pending Status"
    filters: [status: "PENDING"]
    drill_fields: [drill_set*]
  }

  measure: count_denied_expenses {
    type: count
    description: "Filtered count of expenses, specifically those in Denied Status"
    filters: [status: "DENIED"]
    drill_fields: [drill_set*]
  }

  measure: count_entities_w_expenses_enabled {
    type: count_distinct
    description: "Count of Entities with GP Expenses enabled"
    filters: [dim_deel_employment_entities.is_gp_expenses_enabled: "yes"]
    sql: ${client_legal_entity_id} ;;
    drill_fields: [drill_set*]
  }

  measure: count_organizations_w_expenses_enabled {
    type: count_distinct
    description: "Count of Organizations with GP Expenses enabled"
    filters: [dim_deel_employment_entities.is_gp_expenses_enabled: "yes"]
    sql: ${dim_deel_employment_entities.organization_id} ;;
    drill_fields: [drill_set*]
  }

  set: drill_set {
    fields: [expense_request_id, dim_deel_employment_entities.legal_company_name, status, description, receipt_amount, receipt_currency, created_date ]
  }

}
