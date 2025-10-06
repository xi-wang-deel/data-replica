include: "../base/fact_payroll_cycles.view.lkml"
view: +fact_payroll_cycles {

#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: is_payroll_submitted {
    type: yesno
    group_label: "Payroll Flags"
    description: "Boolean flag to identify whether a payroll has been SUBMITTED by client at least one time. A GP Payroll is considered submitted when the action is SUBMIT_REPORT"
    sql: coalesce(${first_payroll_submitted_date} is not null, false) ;;
  }

  dimension: is_payroll_published {
    type: yesno
    group_label: "Payroll Flags"
    description: "Boolean flag to identify whether a payroll has been PUBLISHED at least one time. A GP Payroll is considered published when the action is APPROVE"
    sql: coalesce(${first_payroll_published_date} is not null, false) ;;
  }

  dimension: is_parallel_payroll {
    type: yesno
    group_label: "Payroll Flags"
    description: "YES when the payroll type is PARALLEL"
    sql: coalesce(${payroll_event_type} = 'PARALLEL', false) ;;
  }

  dimension: is_payroll_approved {
    type: yesno
    group_label: "Payroll Flags"
    description: "Boolean flag to identify whether a payroll has been APPROVED by client at least one time. A GP Payroll is considered approved when the action is SELF_PAYMENT or DEEL_PAYMENT"
    sql: coalesce(${first_payroll_approved_date} is not null, false) ;;
  }

  dimension: hours_between_submitted_to_approved {
    type: number
    group_label: "Payroll Date Diff"
    description: "Difference in hours between the date the client submitted the payroll report and the date the client approved the payroll event"
    sql: ${hours_between_submitted_to_prm_uploaded}+${hours_between_prm_uploaded_to_published}+${hours_between_published_to_approved} ;;
  }

  dimension: hours_between_submitted_to_icp_g2n_generated{
    type: number
    group_label: "Payroll Date Diff"
    description: "Difference in hours between the date the client submitted the payroll report and the date the ICP G2N is generated"
    sql: datediff(hour, ${last_payroll_submitted_raw}, ${last_icp_g2n_uploaded_raw}) ;;
  }

  dimension: days_between_submitted_to_icp_g2n_generated {
    type: number
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Difference in days between the date the client submitted the payroll report and the date the ICP G2N is generated"
    sql: ${hours_between_submitted_to_icp_g2n_generated}/24 ;;
  }

  dimension: hours_between_icp_g2n_generated_to_payroll_published {
    type: number
    group_label: "Payroll Date Diff"
    description: "Difference in hours between the date the ICP G2N is generated and the date payroll package is published for client review"
    sql: datediff(hour, ${last_icp_g2n_uploaded_raw}, ${last_payroll_published_raw}) ;;
  }

  dimension: days_between_icp_g2n_generated_to_payroll_published {
    type: number
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Difference in days between the date the ICP G2N is generated and the date payroll package is published for client review"
    sql: ${hours_between_icp_g2n_generated_to_payroll_published}/24 ;;
  }


  dimension: hours_between_expected_to_submitted {
    type: number
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Difference in hours between the client expected submission date from payroll calendar and the date the client actually submitted the payroll event"
    sql: datediff(hour, ${expected_payroll_submission_date}, ifnull(${first_payroll_submitted_date},current_date())) ;;
  }

  dimension: days_between_expected_to_submitted {
    type: number
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Difference in days between the client expected submission date from payroll calendar and the date the client actually submitted the payroll event"
    sql: ${hours_between_expected_to_submitted}/24 ;;
  }

  dimension: is_usp_offplatform_payment {
    type: yesno
    group_label: "Payroll Flags"
    description: "Boolean flag to show was usp payment off platform or not. The logic to define off platform payments: net salary is 0 and liabilities is > 0"
    sql: case when ${liabilities} > 0 and ${net_salaries} = 0 then true else false end ;;
  }

  dimension_group: first_payroll_submitted_pacific {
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
    sql: CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', ${first_payroll_submitted_raw}) ;;
    description: "First payroll submitted timestamps converted to Pacific Timezone to be used by PEO team since they are US based."
  }

  dimension_group: first_payroll_prm_uploaded_pacific {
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
    sql: CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', ${first_payroll_prm_uploaded_raw}) ;;
    description: "First payroll uploaded timestamps converted to Pacific Timezone to be used by PEO team since they are US based."
  }

  dimension_group: first_payroll_approved_pacific {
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
    sql: CONVERT_TIMEZONE('UTC', 'America/Los_Angeles', ${first_payroll_approved_raw}) ;;
    description: "First payroll approved timestamps converted to Pacific Timezone to be used by PEO team since they are US based."
  }

  dimension: payroll_submission_timeliness {
    type: string
    sql: case
          when ${first_payroll_submitted_date} is null then 'not_submitted'
          when ${payroll_submission_status} = 'late' then 'late'
          when ${payroll_submission_status} = 'missing_calendar' then 'missing_calendar'
          else 'on_time'
          end;;
    description: "Payroll submission timeliness status"
  }

  dimension: current_time_local {
    type: date_time
    sql: convert_timezone('UTC', '{{ _user_attributes['timezone'] | default: "UTC" }}', current_timestamp) ;;
  }

  dimension: upcoming_payroll_packages_status {
    type: string
    sql:
    case
      when ${payroll_publishing_status} = 'overdue' then 'overdue'

      when datediff('hour', ${current_time_local}, ${expected_payroll_publishing_date}) between 0 and 5
      then 'due_in_6h'

      when datediff('hour', ${current_time_local}, ${expected_payroll_publishing_date}) between 6 and 24
      then 'due_in_24h'

      else 'later'
      end ;;
    description: "Upcoming payroll package publishing status"
  }

#########################
#----CUSTOM MEASURES----#
#########################

  measure: count_payroll_cycle {
    type: count_distinct
    group_label: "Payroll Metrics"
    sql: ${payroll_event_id} ;;
    value_format_name: decimal_0
    label: "Count Payroll Cycle References"
    description: "Number of payroll cycle references independent of the state"
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: count_payroll_cycle_funded_on_time {
    type: number
    group_label: "Payroll Metrics"
    sql: count(distinct case when ${funding_invoice_paid_date} <= ${expected_payroll_funding_date} then ${payroll_event_id} end);;
    value_format_name: decimal_0
    label: "Count Payroll Cycles Funded On Time"
    description: "Number of payroll cycles funded on time (Funding Payment Completed At <= Expected Payroll Funding Date"
    drill_fields: [payroll_event_id, organizations.organization_id, organizations.company_name, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: perc_payroll_cycle_funded_on_time {
    type: number
    group_label: "Payroll Metrics"
    sql: ${count_payroll_cycle_funded_on_time} / nullif(${count_payroll_cycle}, 0);;
    value_format_name: percent_0
    label: "% Payroll Cycles Funded On Time"
    description: "Percentage of payroll cycles funded on time (Funding Payment Completed At <= Expected Payroll Funding Date"
    drill_fields: [payroll_event_id, organizations.organization_id, organizations.company_name, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: count_payroll_cycle_not_funded {
    type: number
    group_label: "Payroll Metrics"
    sql: count(distinct case when ${funding_invoice_paid_date} is null then ${payroll_event_id} end);;
    value_format_name: decimal_0
    label: "Count Payroll Cycles Not Funded"
    description: "Number of payroll cycles that have not been funded"
    drill_fields: [payroll_event_id, organizations.organization_id, organizations.company_name, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: perc_payroll_cycle_not_funded {
    type: number
    group_label: "Payroll Metrics"
    sql: ${count_payroll_cycle_not_funded} / nullif(${count_payroll_cycle}, 0);;
    value_format_name: percent_0
    label: "% Payroll Cycles Not Funded"
    description: "Percentage of payroll cycles that have not been funded"
    drill_fields: [payroll_event_id, organizations.organization_id, organizations.company_name, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: avg_days_funding_invoice_issued_to_paid {
    label: "AVG Days Funding Invoice Issued to Paid"
    type: average
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Average difference in days between the funding invoice's Issued Date and Paid Date."
    sql: ${days_funding_invoice_issued_to_paid};;
  }

  measure: avg_days_funding_invoice_paid_to_money_received {
    label: "AVG Days Funding Invoice Paid to Money Received"
    type: average
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Average difference in days between the funding invoice's Paid Date and Funding Updated Date (date when the money was received)."
    sql: ${days_funding_invoice_paid_to_money_received};;
  }

  measure: avg_days_money_received_to_employee_paid {
    label: "AVG Days Money Received to Employee Paid"
    type: average
    value_format_name: decimal_0
    group_label: "Payroll Date Diff"
    description: "Average difference in days between Funding Updated Date (date when the money was received) and Payout Package Updated Date (date when the employee was paid)."
    sql: ${days_money_received_to_employee_paid};;
  }

  measure: count_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    label: "Count Unique Entities"
    description: "Count of unique entities"
  }

  measure: count_parallel_payroll_cycle {
    type: count
    group_label: "Payroll Metrics"
    filters: [is_parallel_payroll: "Yes"]
    label: "Count parallel Payroll"
    description: "Number of payroll events with PARALLEL payroll type"
  }

  measure: count_cycle_biweekly {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Cycle Biweekly"
    description: "Volume of payrolls events with BIWEEKLY cycle"
    filters: [cycle_type: "BIWEEKLY"]
  }

  measure: count_cycle_monthly {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Cycle Monthly"
    description: "Volume of payrolls events with MONTHLY cycle"
    filters: [cycle_type: "MONTHLY"]
  }

  measure: count_cycle_bimonthly {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Cycle Bimonthly"
    description: "Volume of payrolls events with BIMONTHLY cycle"
    filters: [cycle_type: "BIMONTHLY"]
  }

  measure: count_payroll_open {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Open"
    description: "Number of payroll with state = OPEN"
    filters: [cycle_state: "OPEN"]
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: count_payroll_closed {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Closed"
    description: "Number of payroll with state = CLOSED"
    filters: [cycle_state: "CLOSED"]
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]

  }

  measure: payroll_cycle_closed_rate {
    type: number
    value_format_name: percent_2
    sql: ${count_payroll_closed}/ NULLIF(${count_payroll_cycle},0) ;;
    description: "Payroll cycles closed rate"
    }

  measure: count_payroll_locked {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Locked"
    description: "Number of payroll with state = LOCKED"
    filters: [cycle_state: "LOCKED"]
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: count_payroll_submitted {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Submitted"
    description: "Volume of payroll events with status submitted by client"
    filters: [is_payroll_submitted: "yes"]
  }

  measure: count_payroll_published {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Published"
    description: "Volume of payroll events with status published by PRM"
    filters: [is_payroll_published: "yes"]
  }

  measure: count_payroll_approved {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Approved"
    description: "Volume of payroll events with status APPROVED by client"
    filters: [is_payroll_approved: "yes"]
  }

  measure: count_payroll_approved_late {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Approved Late"
    description: "Volume of payroll events with approval status late or overdue"
    filters: [payroll_approval_status: "late, overdue"]
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_approved_date]
  }

  measure: payroll_approved_late_rate {
    type: number
    group_label: "Payroll Metrics"
    value_format_name: percent_2
    sql: ${count_payroll_approved_late}/ NULLIF(${count_payroll_cycle},0) ;;
    description: "Payroll apporved late rate"
  }

  measure: count_payroll_submitted_late {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Submitted Late"
    description: "Volume of payroll events with approval status late or overdue"
    filters: [payroll_submission_status: "late, overdue"]
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, first_payroll_submitted_date]
  }

  measure: count_payroll_submission_overdue {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll Overdue in Submission"
    description: "Volume of payroll events with approval status overdue"
    filters: [payroll_submission_status: "overdue"]
    drill_fields: [payroll_event_id, payroll_cycle_reference, cycle_start_date, cycle_end_date, payroll_legal_entity_id, dim_legal_entity.legal_entity_name, expected_payroll_submission_date]
  }

  measure: payroll_submission_overdue_rate {
    type: number
    group_label: "Payroll Metrics"
    value_format_name: percent_2
    sql: ${count_payroll_submission_overdue}/ NULLIF(${count_payroll_cycle},0) ;;
    description: "Payroll submitted overdue rate"
  }

  measure: payroll_submitted_late_rate {
    type: number
    group_label: "Payroll Metrics"
    value_format_name: percent_2
    sql: ${count_payroll_submitted_late}/ NULLIF(${count_payroll_cycle},0) ;;
    description: "Payroll submitted late rate"
  }

  measure: count_payroll_re_submission {
    type: count
    group_label: "Payroll Metrics"
    label: "Count Payroll with re-Submission"
    description: "Number of payroll event with at least 2 submission. Submission means payroll with action = SUBMIT_REPORT"
    filters: [last_payroll_submitted_date: "-NULL"]
  }

  measure: avg_hours_between_published_to_approved {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll being PUBLISHED by PRM and being APPROVED by client"
    sql: ${hours_between_published_to_approved} ;;
  }

  measure: avg_hours_between_submitted_to_approved {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll report being SUBMITTED by client and being APPROVED by client"
    sql: ${hours_between_submitted_to_approved} ;;
  }

  measure: avg_hours_between_submitted_to_prm_uploaded {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll report being SUBMITTED by client and G2N and Payslips being UPLOADED by PRM"
    sql: ${hours_between_submitted_to_prm_uploaded} ;;
  }

  measure: count_payroll_connect_entities {
    type: count_distinct
    group_label: "Payroll Metrics"
    label: "Count Payroll Connect Entities"
    description: "Number of entities with Payroll Connect featured enabled (is_soft_gp flag enabled)"
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_soft_gp_enabled: "yes"]
  }

  measure: count_active_autopublish {
    type: count
    group_label: "Auto-Publish Metrics"
    label: "Count Cycles Using Auto-Publish"
    description: "Number of cycles an active Auto-Publish feature enabled"
    filters: [has_active_autopublish_setting: "yes"]
  }

  measure: count_entities_w_active_autopublish {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    group_label: "Auto-Publish Metrics"
    label: "Count Entities Using Auto-Publish"
    description: "Number of entities an active Auto-Publish feature enabled"
    filters: [has_active_autopublish_setting: "yes"]
  }

  measure: count_inactive_autopublish {
    type: count
    group_label: "Auto-Publish Metrics"
    label: "Count Cycles Not Using Auto-Publish"
    description: "Number of cycles with an inactive Auto-Publish"
    filters: [has_active_autopublish_setting: "no"]
  }

  measure: pct_cycles_w_autopublish_enabled {
    type: number
    value_format_name: percent_2
    group_label: "Auto-Publish Metrics"
    label: "% of Cycles Using Auto-Publish"
    description: "Percent of cycles with active Auto-Publish"
    sql: ${count_active_autopublish} / ${count_payroll_cycle}  ;;
  }

  measure: pct_entities_w_active_autopublish {
    type: number
    value_format_name: percent_2
    group_label: "Auto-Publish Metrics"
    label: "% of Entities Using Auto-Publish"
    description: "Percent of entities with an active Auto-Publish feature enabled"
    sql: ${count_entities_w_active_autopublish} / ${count_entities}  ;;
  }

  measure: g2n_employer_cost {
    type: sum
    group_label: "G2N and Payroll Report Metrics"
    label: "G2N Employer Cost"
    description: "G2N total employer cost per G2N report"
    sql: ${employer_cost} ;;
  }

  measure: g2n_liabilities {
    type: sum
    group_label: "G2N and Payroll Report Metrics"
    label: "G2N Liability"
    description: "G2N total liability per G2N report"
    sql: ${liabilities} ;;
  }

  measure: g2n_net_salaries {
    type: sum
    group_label: "G2N and Payroll Report Metrics"
    label: "G2N Net Salary"
    description: "G2N total net salaries per G2N report"
    sql: ${net_salaries} ;;
  }

  measure: g2n_total_employee {
    type: sum
    group_label: "G2N and Payroll Report Metrics"
    label: "G2N Total Employees"
    description: "G2N total employee (contract) per G2N report"
    sql: ${total_employees} ;;
  }

  measure: count_g2n_contracts_discrepancies {
    type: sum
    group_label: "G2N and Payroll Report Metrics"
    label: "G2N Contracts Discrepancies"
    description: "Number of contracts with discrepancy between client payroll report and G2N report"
    sql: ${g2n_contracts_discrepancies} ;;
  }

  measure: count_client_report_contracts {
    type: sum
    group_label: "G2N and Payroll Report Metrics"
    label: "Client Payroll Report Contracts"
    description: "Number of contracts in client payroll report"
    sql: ${client_report_contracts} ;;
  }

  measure: count_entities_w_recurring_items {
    type: count_distinct
    label: "Count Entities with Recurring Items"
    description: "Number of entities with recurring items"
    sql: ${payroll_legal_entity_id} ;;
    filters: [employments_w_recurring_items: "> 0"]
    group_label: "Metrics for Employee Recurring Items"
  }

  measure: pct_entities_w_recurring_items {
    type: number
    value_format_name: percent_2
    label: "Pct Entities with Recurring Items"
    description: "Percentage of entities with recurring items"
    sql: ${count_entities_w_recurring_items} / ${count_entities} ;;
    group_label: "Metrics for Employee Recurring Items"
  }

  measure: avg_recurring_items_per_cycle {
    type: average
    label: "Avg. Recurring Items per Cycle"
    description: "Average number of Recurring Items per Cycle"
    sql: ${total_recurring_items} ;;
    value_format_name: decimal_2
    group_label: "Metrics for Employee Recurring Items"

  }

  measure: avg_hours_between_expected_to_submitted {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average hours between a payroll expected submission and being actually submitted by client"
    sql: ${hours_between_expected_to_submitted} ;;
  }

  measure: avg_days_between_expected_to_submitted {
    type: average
    group_label: "Metrics for delta times"
    value_format_name: decimal_1
    description: "Average days between a payroll expected submission and being actually submitted by client"
    sql: ${days_between_expected_to_submitted} ;;
  }

#########################
#--- Payroll and Payment Milestones ---#
#########################

  measure: count_entity_payroll_milestone_due_today {
    label: "# entities with payroll milestone due today"
    type: count_distinct
    group_label: "Metrics for milestones"
    value_format_name: decimal_0
    description: "Number of entities with at least one payroll milestone due today"
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_payroll_milestone_due_today: "Yes"]
  }

  measure: count_entity_payroll_milestone_overdue {
    label: "# entities with payroll milestone overdue"
    type: count_distinct
    group_label: "Metrics for milestones"
    value_format_name: decimal_0
    description: "Number of entities with at least one payroll milestone overdue"
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_payroll_milestone_overdue: "Yes"]
  }

  measure: count_entity_payment_milestone_due_today {
    label: "# entities with payment milestone due today"
    type: count_distinct
    group_label: "Metrics for milestones"
    value_format_name: decimal_0
    description: "Number of entities with at least one payment milestone due today"
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_payment_milestone_due_today: "Yes"]
  }

  measure: count_entity_payment_milestone_overdue {
    label: "# entities with payment milestone overdue"
    type: count_distinct
    group_label: "Metrics for milestones"
    value_format_name: decimal_0
    description: "Number of entities with at least one payment milestone overdue"
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_payment_milestone_overdue: "Yes"]
  }

  measure: count_entity_milestone_due_today {
    label: "# entities with milestone due today"
    type: count_distinct
    group_label: "Metrics for milestones"
    value_format_name: decimal_0
    description: "Number of entities with at least one payroll or one payment milestone due today"
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_milestone_due_today: "Yes"]
  }

  measure: count_entity_milestone_overdue {
    label: "# entities with milestone overdue"
    type: count_distinct
    group_label: "Metrics for milestones"
    value_format_name: decimal_0
    description: "Number of entities with at least one payroll or one payment milestone overdue"
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_milestone_overdue: "Yes"]
  }

  measure: first_cycle_end {
    label: "The first cycle end date"
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    sql: MIN(${cycle_end_raw}) ;;
    description: "This is the first cycle end date"
  }

  measure: count_entity_with_gl_report_uploaded_manual {
    label: "# entities with gl report uploaded manually"
    type: count_distinct
    group_label: "Payroll Metrics"
    value_format_name: decimal_0
    description: "Number of entities with at gl report uploaded manually"
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_gl_report_uploaded: "Yes"]
    drill_fields: [payroll_legal_entity_id, dim_legal_entity.legal_entity_name, dim_legal_entity.organization_id]
  }

  measure: first_cycle_start_date {
    type: date
    group_label: "First Cycle Start Date"
    description: "The first cycle start date. For the query subset records, it will take the first cycle start date of the records"
    sql: min(${TABLE}.cycle_start_date) ;;
  }


  measure: count_entity_with_instant_offcycles {
    label: "# entities with instant offcycles"
    type: count_distinct
    value_format_name: decimal_0
    description: "Number of entities with at least one offcycle created through the instant offcycle feature"
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_offcycle_automated: "Yes"]
  }

  measure: count_entity_with_instant_offcycles {
    label: "# entities with instant offcycles"
    type: count_distinct
    value_format_name: decimal_0
    description: "Number of entities with at least one offcycle created through the instant offcycle feature"
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_offcycle_automated: "Yes"]
    drill_fields: [payroll_legal_entity_id, dim_legal_entity.legal_entity_name]
  }

  measure: count_instant_eor_offcycles {
    label: "# instant eor offcycles"
    type: count_distinct
    value_format_name: decimal_0
    description: "Number of offcycles created through the instant offcycle feature"
    sql: ${payroll_event_id} ;;
    filters: [is_offcycle_automated: "Yes"]
  }


}
