include: "../base/fact_payslips.view.lkml"
view: +fact_payslips {

  dimension: payslips_rejected_after_bot_approval {
    type: yesno
    description: "TRUE if the payslip got rejected after bot approval"
    sql:${last_bot_approval_raw} < ${payslip_rejected_raw};;
  }

  dimension_group: payslip_published_pacific {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', ${payslip_published_raw}) ;;
    description: "Payslips published timestamp converted to Pacific Time used for PEO team since they are US based"
  }

  dimension: current_time_local {
    type: date_time
    sql: convert_timezone('UTC', '{{ _user_attributes['timezone'] | default: "UTC" }}', current_timestamp) ;;
  }

  dimension: upcoming_payslip_publishing_status {
    type: string
    sql:
    case
      when ${payslip_publishing_status} = 'overdue' then 'overdue'

      when datediff('hour', ${current_time_local}, ${expected_payslips_published_date}) between 0 and 5
      then 'due_in_6h'

      when datediff('hour', ${current_time_local}, ${expected_payslips_published_date}) between 6 and 24
      then 'due_in_24h'

      else 'later'
      end ;;
    description: "Upcoming payslip publishing status"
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

  measure: count_payslips_failed_ai_validation {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [ is_payslip_ai_validated : "No"]
    group_label: "AI Validation Metrics"
    description: "Number of payslips that failed AI validation"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status, is_gross_amount_matched, is_net_payment_matched, is_pay_cycle_matched, is_payslip_ai_validated, ai_approval_matched_on]
  }

  measure: count_failed_payslips_net_payment_matching {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [ is_net_payment_matched : "No"]
    group_label: "AI Validation Metrics"
    description: "Number of payslips that failed net payment matching"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status, is_gross_amount_matched, is_net_payment_matched, is_pay_cycle_matched, is_payslip_ai_validated, ai_approval_matched_on]
  }

  measure: count_failed_payslips_pay_cycle_matching {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [ is_net_payment_matched : "No"]
    group_label: "AI Validation Metrics"
    description: "Number of payslips that failed pay cycle matching"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status, is_gross_amount_matched, is_net_payment_matched, is_pay_cycle_matched, is_payslip_ai_validated, ai_approval_matched_on]
  }

  measure: count_payslips_missing_oid {
    type: count_distinct
    sql: ${payslip_id};;
    filters: [ ai_approval_matched_on : "-oid"]
    group_label: "AI Validation Metrics"
    description: "Number of payslips that failed pay cycle matching"
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status, is_gross_amount_matched, is_net_payment_matched, is_pay_cycle_matched, is_payslip_ai_validated, ai_approval_matched_on]
  }

  measure: client_to_manual_approval_hourdiff {
    type: average
    value_format_name: decimal_2
    group_label: "Manual Approval SLA metrics"
    description: "The hours difference between client approval and manual approval payslips for a specific payroll version"
    sql: ${TABLE}.client_to_manual_approval_hourdiff ;;
  }

  measure: upload_to_manual_approval_hourdiff {
    type: average
    value_format_name: decimal_2
    group_label: "Manual Approval SLA metrics"
    description: "The hours difference between payslip upload time and manual approval payslips for a specific payroll version"
    sql: ${TABLE}.upload_to_manual_approval_hourdiff ;;
  }

  measure: manual_approval_payslip_hours {
    type: average
    value_format_name: decimal_2
    group_label: "Manual Approval SLA metrics"
    description: "The hours taken to approve manually the payslips following the logic below:
    - GP payslips: it is the hours between client approval and manual approval if the first one is not null. If the time diff is negative, it takes the payslip upload time and manual approval time difference
    - EOR and PEO payslips: it is the hours between payslip upload time and manual approval time"
    sql: ${TABLE}.manual_approval_payslip_hours ;;
  }


}
