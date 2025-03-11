include: "../base/fact_payslips.view.lkml"
view: +fact_payslips {

  dimension: payslips_rejected_after_bot_approval {
    type: yesno
    description: "TRUE if the payslip got rejected after bot approval"
    sql:${last_bot_approval_raw} < ${payslip_rejected_raw};;
  }

  measure: count_uploaded_5_days_before_cycle_end {
    type: count
    filters: [is_uploaded_5_days_before_cycle_end: "yes"]
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: pct_uploaded_5_days_before_cycle_end {
    type: number
    sql: ${count_uploaded_5_days_before_cycle_end} /  ${count};;
    value_format_name: percent_1
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: max_updated_date {
    type: date
    sql: max(${payslip_updated_date});;
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: max_created_date {
    type: date
    sql: max(${payslip_created_date});;
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: min_created_date {
    type: date
    sql: min(${payslip_created_date});;
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: count_payslip_packages {
    type: count_distinct
    sql: ${payroll_package_id} ;;
    description: "Number of distinct payslip package"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: count_payslips {
    type: count_distinct
    sql: ${payslip_id} ;;
    description: "Number of distinct payslips"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: count_payslips_rejected_after_bot_approval {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [payslips_rejected_after_bot_approval: "Yes"]
    description: "Number of payslips that got rejected after bot approval"
    drill_fields: [contract.admin_payslip_link, cycle_start_date, cycle_end_date, payslip_id, first_bot_approval_date, payslip_rejected_date, payslip_status]
  }

  measure: count_payslips_published {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [ payslip_status: "published"]
    description: "Number of payslips that got published"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

  measure: count_payslips_bot_approved {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [ last_bot_approval_date : "-NULL"]
    description: "Number of payslips that got bot approved"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }



}
