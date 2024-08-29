include: "/looker/views/dbt_payroll/payroll/base/fact_payspace_entity_metrics.view.lkml"
view: +fact_payspace_entity_metrics {

  measure: total_revenue_usd {
    description: "Total Revenue in USD"
    type: sum
    group_label: "General Metrics"
    value_format_name: usd
    sql: ${revenue_usd}  ;;
  }

  measure: total_revenue_usd_for_managed_payspace {
    description: "Total Revenue in USD"
    type: sum
    value_format_name: usd
    group_label: "Managed Payspace Metrics"
    filters: [is_managed_payspace: "yes"]
    sql: ${revenue_usd}  ;;
  }

  measure: total_employees_active {
    description: "Total Employees Billed in a Period"
    type: sum
    group_label: "General Metrics"
    sql: ${employees_active}  ;;
  }

  measure: total_employees_active_w_managed_payspace {
    description: "Total Employees Billed in a Period for Entities with Managed Payspace"
    type: sum
    group_label: "Managed Payspace Metrics"
    sql: ${employees_active}  ;;
    filters: [is_managed_payspace: "yes"]
  }

  measure: total_payslips_w_managed_payspace {
    description: "Total Payslips Billed in a Period"
    group_label: "Managed Payspace Metrics"
    type: sum
    sql: ${payslips_billed}  ;;
    filters: [is_managed_payspace: "yes"]
  }

  measure: total_payslips {
    description: "Total Payslips Billed in a Period"
    type: sum
    group_label: "General Metrics"
    sql: ${payslips_billed}  ;;
  }

  measure: count_entities {
    description: "Count distict of customer entities using Managed Payspace"
    type: count_distinct
    group_label: "General Metrics"
    sql: ${payspace_entity_id}  ;;
  }

  measure: count_organizations {
    description: "Count distict of customer company groups using Managed Payspace"
    type: count_distinct
    group_label: "General Metrics"
    sql: ${payspace_organization_id}  ;;
  }

  measure: count_entities_w_managed_payspace {
    description: "Count distict of customer entities using Managed Payspace"
    type: count_distinct
    group_label: "Managed Payspace Metrics"
    sql: ${payspace_entity_id}  ;;
    filters: [is_managed_payspace: "yes"]
  }

  measure: count_organizations_w_managed_payspace {
    description: "Count distict of customer company groups using Managed Payspace"
    type: count_distinct
    group_label: "Managed Payspace Metrics"
    sql: ${payspace_organization_id}  ;;
    filters: [is_managed_payspace: "yes"]
  }

}
