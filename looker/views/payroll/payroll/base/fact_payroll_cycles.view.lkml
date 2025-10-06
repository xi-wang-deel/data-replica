view: fact_payroll_cycles {
  label: "Fact Payroll Cycles"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_payroll_cycles
    -- if prod -- analytics.payroll.fact_payroll_cycles
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 07-dec-23;;
## Updated date: 21-feb-24;;
## Description: 'SOT fact table with payroll cycles data for GP, EOR and PEO payroll;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_event_id,
      payroll_legal_entity_id,
      cycle_start_date,
      cycle_end_date,
      cycle_type,
      experience_type,
      payroll_event_type,
      dim_legal_entity.legal_entity_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_event_id {
    primary_key: yes
    group_label: "Payroll IDs"
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    link: {
      label: "Go to Admin"
      url: "https://admin.deel.network/payroll/{{experience_type_lower}}/cycles/{{value}}"
    }
    description: "Identify the payroll event (cycle)"
  }

  dimension: payroll_settings_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.payroll_settings_id ;;
    description: "Identify the configuration of the payroll event"
  }

  dimension: payroll_schedule_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.payroll_schedule_id ;;
    description: "FK for payroll schedule database"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Identify the entity running the payroll event"
  }

  dimension: organization_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Client (organization) identification"
  }

  dimension: icp_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.icp_id ;;
    description: "FK for ICP database"
  }

  dimension: icp_name {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.icp_name ;;
    description: "Name for ICP database"
  }

  dimension: payroll_calendar_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.payroll_calendar_id ;;
    description: "FK for calendar database. Identify the payroll calendar configuration"
  }

  dimension: gl_report_id_list {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.gl_report_id_list ;;
    description: "List of all general ledger report created for a specific cycle"
  }

  dimension: global_ledger_log_id {
    type: string
    group_label: "Payroll IDs"
    sql: ${TABLE}.global_ledger_log_id ;;
    description: "Global Ledger log ID"
  }

  dimension: gl_log_type {
    type: string
    group_label: "GL information"
    sql: ${TABLE}.gl_log_type ;;
    description: "Type of General Ledger log. It could be: AUDIT, CONSOLIDATED or EMPLOYEE"
  }

  dimension: payroll_current_version {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.payroll_current_version ;;
    description: "The current version of the same payroll cycle"
  }

  dimension: payroll_cycle_reference {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.payroll_cycle_reference ;;
    description: "Payroll cycle reference from the payroll package in the form of payroll type (weekly, monthly, offycle, etc) and payroll cycle date"
  }

  dimension: cycle_state {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.cycle_state ;;
    description: "The state of payroll. It could be OPEN, LOCKED or CLOSED"
  }

  dimension: cycle_action_state {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.cycle_action_state ;;
    description: "The state of payroll event that is reflected to GP clients"
  }

  dimension: cycle_type {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.cycle_type ;;
    description: "Indicates the type of payroll event"
  }

  dimension: experience_type {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.experience_type ;;
    description: "Identifies the type of experience (GP or EOR) these settings refer to"
  }

  dimension: experience_type_lower {
    type: string
    hidden: yes
    group_label: "Payroll Information"
    sql: lower(${TABLE}.experience_type) ;;
    description: "Identifies the type of experience (GP or EOR) these settings refer to"
  }

  dimension: vendor {
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.vendor ;;
    description: "Payroll software vendor integration used in the payroll cycle"
  }

  dimension: is_payspace_active {
    type: yesno
    group_label: "Payroll Information"
    sql: iff(${vendor} = 'PAYSPACE', true, false) ;;
    description: "TRUE if the cycle vendor is PAYSPACE"
  }

  dimension: payroll_cycle_prm {
    label: "Payroll Cycle PRM"
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.payroll_cycle_prm ;;
    description: "List of PRM user emails that executed at least ony action (payroll step) for each payroll cycle.
The roles considered as PRM are: PRM, PRM Backup, PRM PEO, PYG PRM"
  }

  dimension: payroll_cycle_pim {
    label: "Payroll Cycle PIM"
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.payroll_cycle_pim ;;
    description: "List of PIM user emails that executed at least ony action (payroll step) for each payroll cycle.
The roles considered as PIM are: PIM, PIM Backup and PIM Team Lead"
  }

  dimension: payroll_payment_method {
    label: "Payroll Payment Method"
    type: string
    group_label: "Payroll Information"
    sql: ${TABLE}.payroll_payment_method ;;
    description: "Payroll payment method: DEEL or SELF"
  }

  dimension: employments_w_recurring_items {
    type: number
    group_label: "Recurring Items"
    sql: ${TABLE}.employments_w_recurring_items ;;
    description: "Number of employments in that cycle with recurring items"
  }

  dimension: has_active_autopublish_setting {
    type: yesno
    sql: ${TABLE}.has_active_autopublish_setting ;;
    description: "Boolean for if cycle has an active autopublish setting related to it."
  }

  dimension: is_auto_published {
    type: yesno
    sql: ${TABLE}.is_auto_published ;;
    description: "Boolean for if cycle was published using auto publish setting."
  }

  dimension: is_gpgl_report_uploaded {
    label: "Is GP GL report uploaded"
    type: yesno
    sql: ${TABLE}.is_gpgl_report_uploaded ;;
    description: "Boolean to identify if the payroll cycle has General Ledger report generated"
  }

  dimension: is_cycle_post_deactivation {
    type: yesno
    sql: ${TABLE}.is_cycle_post_deactivation ;;
    description: "Boolean for if cycle started after the payroll setting has been deactivated."
  }

  dimension: total_recurring_items {
    type: number
    group_label: "Recurring Items"
    sql: ${TABLE}.total_recurring_items ;;
    description: "Number of recurring items related to that payroll cycle"
  }

  dimension: recurring_items_amount {
    type: number
    group_label: "Recurring Items"
    sql: ${TABLE}.recurring_items_amount ;;
    description: "Sum of value of recurring items related to that payroll cycle"
  }

  dimension: payroll_event_type {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.payroll_event_type ;;
    description: "The type of payroll running. It could be HISTORICAL, PARALLEL, REGULAR or OFFCYCLE"
  }

  dimension: payroll_submission_status {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.payroll_submission_status ;;
    description: "Status of payroll submission. It could be used to identify if publishing submission on-time or late"
  }

  dimension: payroll_publishing_status {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.payroll_publishing_status ;;
    description: "Status of payroll publishing. It could be used to identify if payroll is publishing on-time or late"
  }

  dimension: payroll_approval_status {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.payroll_approval_status ;;
    description: "Status of payroll approval. It could be used to identify if payroll is being approved on-time or late"
  }

  dimension: payslip_publishing_status {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.payslip_publishing_status ;;
    description: "Status of payslip publishing. It could be used to identify if payslip is publishing on-time or late"
  }

  dimension: payment_receipt_status {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.payment_receipt_status ;;
    description: "Status of payment receipt. It could be used to identify if it is on-time or late"
  }

  dimension: payroll_submission_datediff {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.payroll_submission_datediff ;;
    description: "Number of days between the first payroll submission date and the expected date to be submitted"
  }

  dimension: payroll_publishing_datediff {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.payroll_publishing_datediff ;;
    description: "Number of days between the first payroll publishing date and the expected date to be published"
  }

  dimension: payroll_approval_datediff {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.payroll_approval_datediff ;;
    description: "Number of days between the first payroll approval date and the expected date to be approved"
  }

  dimension: payslip_published_datediff {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.payslip_published_datediff ;;
    description: "Number of days between the first payslips publishing date and the expected date to be published"
  }

  dimension: payment_receipt_datediff {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.payment_receipt_datediff ;;
    description: "Number of days between the payment done date and the due date"
  }

  dimension: days_till_expected_payroll_submission {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.days_till_expected_payroll_submission ;;
    description: "Number of days left from the current date to reach the expected payroll submission date"
  }

  dimension: days_till_expected_payroll_publishing {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.days_till_expected_payroll_publishing ;;
    description: "Number of days left from the current date to reach the expected payroll publishing date"
  }

  dimension: days_till_expected_payroll_approval {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.days_till_expected_payroll_approval ;;
    description: "Number of days left from the current date to reach the expected payroll approval date"
  }

  dimension: days_till_expected_payslip_published {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.days_till_expected_payslip_published ;;
    description: "Number of days left from the current date to reach the expected payslip publishing date"
  }

  dimension: days_till_expected_payment_receipt_date {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.days_till_expected_payment_receipt_date ;;
    description: "Number of days left from the current date to due date for payment receipt"
  }

  dimension: hours_between_submitted_to_prm_uploaded {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.hours_between_submitted_to_prm_uploaded ;;
    description: "Number of hours between the payroll submission date and the date the PRM uploaded the documents"
  }

  dimension: hours_between_prm_uploaded_to_published {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.hours_between_prm_uploaded_to_published ;;
    description: "Number of hours between the date the PRM uploaded the documents and the publication of the payroll"
  }

  dimension: hours_between_published_to_approved {
    type: number
    group_label: "Payroll Date Diff"
    sql: ${TABLE}.hours_between_published_to_approved ;;
    description: "Number of hours between the publication date of the payroll and the payroll approval"
  }

  dimension: is_first_regular_cycle {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_first_regular_cycle ;;
    description: "YES if this is the first regular cycle for the entity"
  }

  dimension: is_first_parallel_cycle {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_first_parallel_cycle ;;
    description: "YES if this is the first parallel cycle for the entity"
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_payroll_entity_setting_active ;;
    description: "YES if the the payroll has a setting configuration active"
  }

  dimension: is_liability_payment_uploaded {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_liability_payment_uploaded ;;
    description: "YES value if a payroll event has generated Liability Payment package"
  }

  dimension: is_salary_payment_uploaded {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_salary_payment_uploaded ;;
    description: "YES value if a payroll event has generated Salary Payment package"
  }

  dimension: is_gl_report_uploaded {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_gl_report_uploaded ;;
    description: "YES value if a payroll event has uploaded General Ledger report"
  }

  dimension: is_liabilities_report_uploaded {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_liabilities_report_uploaded ;;
    description: "YES value if a payroll event has uploaded Liabilities report"
  }

  dimension: is_deel_liabilities_report_uploaded {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_deel_liabilities_report_uploaded ;;
    description: "YES value if a payroll event has uploaded Deel Liabilities report"
  }

  dimension: is_g2n_report_uploaded {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_g2n_report_uploaded ;;
    description: "YES value if a payroll event has uploaded G2N report"
  }

  dimension: is_soft_gp_enabled {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: "YES if the entity has Deel Payroll Connect enabled"
  }

  dimension: has_g2n_contract_discrepancy {
    label: "Has G2N contract discrepancy"
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.g2n_contracts_discrepancies > 0 ;;
    description: "YES if the payroll cycle has contract discrepancy between client payroll report and G2N report"
  }

  dimension: has_gl_generation_error {
    label: "Has GL generation error"
    type: yesno
    group_label: "GL information"
    sql: ${TABLE}.has_gl_generation_error ;;
    description: "TRUE if general ledger report was failed to be generated. It is true when the gl report id is null and gl log id is not null. Flag with accurate information from 16th Feb 2024, the date when the database in the backend was created"
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: "YES if it is embedded payroll"
  }

  dimension: has_payroll_vendor_integration {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.has_payroll_vendor_integration ;;
    description: "TRUE/Yes when the payroll cycle was created for an entity with payroll vendor integrated"
  }

  dimension: has_payroll_milestone_due_today {
    type: yesno
    group_label: "Payroll Milestone Flags"
    sql: ${TABLE}.has_payroll_milestone_due_today ;;
    description: "YES if the cycle has at least one payroll milestone due today"
  }

  dimension: has_payroll_milestone_overdue {
    type: yesno
    group_label: "Payroll Milestone Flags"
    sql: ${TABLE}.has_payroll_milestone_overdue ;;
    description: "YES if the cycle has at least one payroll milestone overdue"
  }

  dimension: has_payment_milestone_due_today {
    type: yesno
    group_label: "Payroll Milestone Flags"
    sql: ${TABLE}.has_payment_milestone_due_today ;;
    description: "YES if the cycle has at least one payment milestone due today"
  }

  dimension: has_payment_milestone_overdue {
    type: yesno
    group_label: "Payroll Milestone Flags"
    sql: ${TABLE}.has_payment_milestone_overdue ;;
    description: "YES if the cycle has at least one payment milestone overdue"
  }

  dimension: has_milestone_due_today {
    type: yesno
    group_label: "Payroll Milestone Flags"
    sql: ${TABLE}.has_payroll_milestone_due_today ;;
    description: "YES if the cycle has at least one payroll or payment milestone due today"
  }

  dimension: has_milestone_overdue {
    type: yesno
    group_label: "Payroll Milestone Flags"
    sql: ${TABLE}.has_milestone_overdue ;;
    description: "YES if the cycle has at least one payroll or payment milestone overdue"
  }

  dimension: is_first_regular_cycle_approved {
    type: yesno
    group_label: "Payroll Flags"
    sql: ${TABLE}.is_first_regular_cycle_approved ;;
    description: "YES if the payroll cycle is the first REGULAR cycle with an approval date for the payroll entity"
  }

  dimension: employer_cost {
    type: number
    group_label: "Payroll Information"
    hidden: yes
    sql: ${TABLE}.employer_cost ;;
    description: "G2N total employer cost per G2N report"
  }

  dimension: liabilities {
    type: number
    group_label: "Payroll Information"
    hidden: yes
    sql: ${TABLE}.liabilities ;;
    description: "G2N total liability per G2N report"
  }

  dimension: net_salaries {
    type: number
    group_label: "Payroll Information"
    hidden: yes
    sql: ${TABLE}.net_salaries ;;
    description: "G2N total net salaries per G2N report"
  }

  dimension: total_employees {
    type: number
    group_label: "Payroll Contracts"
    hidden: no
    sql: ${TABLE}.g2n_total_employees ;;
    description: "G2N total employee per G2N report"
  }

  dimension: g2n_contracts_discrepancies {
    type: number
    group_label: "Payroll Contracts"
    hidden: yes
    sql: ${TABLE}.g2n_contracts_discrepancies ;;
    description: "Number of contracts with discrepancy comparing with payroll client report"
  }

  dimension: client_report_contracts {
    type: number
    group_label: "Payroll Contracts"
    hidden: yes
    sql: ${TABLE}.count_client_report_contracts ;;
    description: "number of contracts in client payroll report"
  }

  dimension: has_client_payroll_report {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_client_payroll_report ;;
    description: "Flag if cycle has client payroll report uploaded"
  }

  dimension: has_recurring_payroll_items_report {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_recurring_payroll_items_report ;;
    description: "Flag if cycle has recurring payroll items report uploaded"
  }

  dimension: has_contracts_data_changes {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_contracts_data_changes ;;
    description: "Flag if between cycle start and cycle end there were changes in contract data"
  }

  dimension: has_starter_contracts {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_starter_contracts ;;
    description: "Flag if cycle has contracts with 'Starter' label"
  }

  dimension: has_leaver_contracts {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_leaver_contracts ;;
    description: "Flag if cycle has contracts with 'Leaver' label"
  }

  dimension: has_pre_submission_documents {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_pre_submission_documents ;;
    description: "Flag if cycle has pre submission documents uploaded"
  }

  dimension: has_expences {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_expenses ;;
    description: "Flag if cycle has expenses"
  }

  dimension: has_time_off_report {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_time_off_report ;;
    description: "Flag if cycle has time off report uploaded"
  }

  dimension: has_pension_report {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_pension_report ;;
    description: "Flag if cycle has pension report uploaded"
  }

  dimension: has_timesheet_report {
    type: yesno
    group_label: "Payroll Information"
    sql: ${TABLE}.has_timesheet_report ;;
    description: "Flag if cycle has timesheet report uploaded"
  }

  dimension: has_payslip_retrieval_dl {
    label: "Has Payslip Retrieval (Deel Local)"
    type: yesno
    group_label: "Deel Local Dimensions"
    sql: ${TABLE}.has_payslip_retrieval_dl ;;
    description: "TRUE for cycles with payslip retrieval for Deel Local (PAYSPACE)"
  }

  dimension: is_rtp_automated {
    label: "Is RTP Automated"
    type: yesno
    group_label: "Deel Local Dimensions"
    sql: ${TABLE}.is_rtp_automated ;;
    description: "TRUE for payroll cycles with all sync attempts with Deel Local (PAYSPACE) payroll software successful.There are cycles with syncing errors and PRMs need to manually input data on Native Engine aka Payspace"
  }

  dimension: has_deel_local_enabled {
    label: "Has Deel Local Enabled"
    type: yesno
    group_label: "Deel Local Dimensions"
    sql: ${TABLE}.has_deel_local_enabled ;;
    description: "TRUE for payroll cycles running for an entity in a country with Deel Local enabled and PAYSPACE vendor"
  }

  dimension: is_entity_country_deel_enabled {
    label: "Is Entity Country Deel Enabled"
    type: yesno
    group_label: "Deel Local Dimensions"
    sql: ${TABLE}.is_entity_country_deel_enabled ;;
    description: "Useful to identify the entity of the payroll cycle has Deel Local enabled. An entity can have DL activated,
but some cycles do not have the service enabled at the time the cycle is taking place"
  }

  dimension: count_data_changes_in_contracts {
    type: number
    group_label: "Payroll Information"
    sql: ${TABLE}.count_data_changes_in_contracts ;;
    description: "Number of the data changes in contracts between the cycle start and end date"
  }

  dimension: count_starter_contracts {
    type: number
    group_label: "Payroll Information"
    sql: ${TABLE}.count_starter_contracts ;;
    description: "Number of contracts with label 'Starter' in cycle"
  }

  dimension: count_leaver_contracts {
    type: number
    group_label: "Payroll Information"
    sql: ${TABLE}.count_leaver_contracts ;;
    description: "Number of contracts with label 'Leaver' in cycle"
  }

  dimension: count_pre_submission_documents {
    type: number
    group_label: "Payroll Information"
    sql: ${TABLE}.count_pre_submission_documents ;;
    description: "Number of the pre submission documents in the cycle"
  }

  dimension: count_contracts_with_expense {
    type: number
    group_label: "Payroll Information"
    sql: ${TABLE}.count_contracts_with_expense ;;
    description: "Number of contracts with expenses."
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    group_label: "Payroll Dates"
    datatype: datetime
    sql: ${TABLE}.cycle_start_date ;;
    description: "Start date of payroll cycle"
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    group_label: "Payroll Dates"
    sql: ${TABLE}.cycle_end_date ;;
    description: "End date of payroll cycle"
  }

  dimension: calendar_cycle_start_date {
    type: date
      sql: ${TABLE}.calendar_cycle_start_date ;;
      description: "Cycle start date in calendar admin page"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_payroll_submission {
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
    sql: ${TABLE}.expected_payroll_submission_date ;;
    description: "Deadline for client to submit client payroll report"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_payroll_publishing {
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
    sql: ${TABLE}.expected_payroll_publishing_date ;;
    description: "Deadline for PRM to publish payroll package"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_payroll_approval {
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
    sql: ${TABLE}.expected_payroll_approval_date ;;
    description: "Deadline for client to approve payroll package"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_payroll_funding {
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
    sql: ${TABLE}.expected_payroll_funding_date ;;
    description: "Deadline for client to fund Deel"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_payment_receipt {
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
    sql: ${TABLE}.expected_payment_receipt_date ;;
    description: "Deadline for receipt of client funds"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_payslips_published {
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
    sql: ${TABLE}.expected_payslips_published_date ;;
    description: "Deadline for PRM to publish employee payslips"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: expected_pay {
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
    sql: ${TABLE}.expected_pay_date ;;
    description: "Deadline for paying the contractor"
    group_label: "Payroll Calendar Dates"
  }

  dimension_group: payroll_event_created {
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
    sql: ${TABLE}.payroll_event_created_at ;;
    description: "Timestamp to identify when the payroll event was created"
    group_label: "Payroll Timestamps"
  }

  dimension_group: cycle_lock {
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
    sql: ${TABLE}.cycle_lock_at ;;
    description: "Date when the payroll cycle is locked"
  }

  dimension_group: first_payroll_submitted {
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
    sql: ${TABLE}.first_payroll_submitted_at ;;
    description: "First date the client submitted the payroll report"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_submitted {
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
    sql: ${TABLE}.last_payroll_submitted_at ;;
    description: "Last date the client submitted the payroll report"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_prm_uploaded {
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
    sql: ${TABLE}.first_payroll_prm_uploaded_at ;;
    description: "First date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_prm_uploaded {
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
    sql: ${TABLE}.last_payroll_prm_uploaded_at ;;
    description: "Last date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_published {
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
    sql: ${TABLE}.first_payroll_published_at ;;
    description: "First date the PRM published the payroll package on GP Cycle View"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_published {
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
    sql: ${TABLE}.last_payroll_published_at ;;
    description: "Last date the PRM  published the payroll package on GP Cycle View"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_approved {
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
    sql: ${TABLE}.first_payroll_approved_at ;;
    description: "First date the client approved the payroll event"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_approved {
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
    sql: ${TABLE}.last_payroll_approved_at ;;
    description: "Last date the client approved the payroll event"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_mark_paid {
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
    sql: ${TABLE}.first_payroll_mark_paid_at ;;
    description: "First date the payroll cycle gets marked as paid"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_mark_paid {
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
    sql: ${TABLE}.last_payroll_mark_paid_at ;;
    description: "Last date the payroll cycle gets marked as paid"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_mark_completed {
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
    sql: ${TABLE}.first_payroll_mark_completed_at ;;
    description: "First date the payroll cycle gets marked as completed by client"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_mark_completed {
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
    sql: ${TABLE}.last_payroll_mark_completed_at ;;
    description: "Last date the payroll cycle gets marked as completed by client"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_reverted {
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
    sql: ${TABLE}.first_payroll_reverted ;;
    description: "First date the payroll cycle gets reverted"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_reverted {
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
    sql: ${TABLE}.last_payroll_reverted_at ;;
    description: "Last date the payroll cycle gets reverted"
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payroll_rejected {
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
    sql: ${TABLE}.first_payroll_rejected_at ;;
    description: "First date the payroll cycle gets rejected"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payroll_rejected {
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
    sql: ${TABLE}.last_payroll_rejected_at ;;
    description: "Last date the payroll cycle gets rejected"
    group_label: "Payroll Timestamps"
  }

  dimension_group: calendar_updated {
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
    sql: ${TABLE}.calendar_updated_at ;;
    description: ""
    group_label: "Payroll Timestamps"
  }

  dimension_group: first_payslip_published {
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
    sql: ${TABLE}.first_payslip_published_at ;;
    description: "After a payroll is closed, this is the first timestamp of when the payslip has been published on entity + cycle level"
    group_label: "Payroll Timestamps"
  }

  dimension_group: last_payslip_published_at {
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
    sql: ${TABLE}.last_payslip_published_at ;;
    description: "After a payroll is closed, this is the last timestamp of when the payslip has been published on entity + cycle level"
    group_label: "Payroll Timestamps"
  }

  dimension_group: auto_published_at {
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
    sql: ${TABLE}.auto_published_at ;;
    description: "Timestamp for when the auto publish action occurred for the payslip on entity + cycle level"
    group_label: "Auto-Publish Timestamps"
  }

  dimension_group: auto_publish_created_at {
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
    sql: ${TABLE}.auto_publish_created_at ;;
    description: "Timestamp for when the auto publish action was created for the payslip on entity + cycle level"
    group_label: "Auto-Publish Timestamps"
  }

  dimension_group: expected_auto_published_date {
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
    sql: ${TABLE}.expected_auto_published_date ;;
    description: "Timestamp for when the auto publish action expecting to be created for the payslip on entity + cycle level"
    group_label: "Auto-Publish Timestamps"
  }

  dimension_group: g2n_created {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.g2n_created_at ;;
    description: "Date when the G2N report was created"
    group_label: "G2N Timestamps"
  }

  dimension_group: g2n_updated_at {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.g2n_updated_at ;;
    description: "Last date when the G2N report was updated"
    group_label: "G2N Timestamps"
  }

  dimension_group: first_g2n_variance_created {
    type: time
    datatype: datetime
    timeframes: [
      date,
      time
    ]
    sql: ${TABLE}.first_g2n_variance_created_at ;;
    description: "First G2N variance date created for each payroll cycle"
    group_label: "G2N Timestamps"
  }

  dimension_group: first_g2n_variance_explained {
    type: time
    datatype: datetime
    timeframes: [
      date,
      time
    ]
    sql: ${TABLE}.first_g2n_variance_explained_at ;;
    description: "First G2N variance explanation created by PRM for each payroll cycle"
    group_label: "G2N Timestamps"
  }

  dimension_group: first_icp_g2n_uploaded {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_icp_g2n_uploaded_at ;;
    description: "First icp g2n uploaded timestamp of the payroll cycle"
    group_label: "G2N Timestamps"
  }

  dimension_group: last_icp_g2n_uploaded {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_icp_g2n_uploaded_at ;;
    description: "Last icp g2n uploaded timestamp of the payroll cycle"
    group_label: "G2N Timestamps"
  }

  dimension_group: last_status_changed {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_status_changed_at ;;
    description: "The timestamp of the last status update in PCC by PRM"
    group_label: "Payroll Timestamps"
  }

  dimension_group: funding_created {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.funding_created_at ;;
    description: "The timestamp of when the funding is created for the cycle"
    group_label: "Payroll Timestamps"
  }

  dimension_group: funding_payment_completed {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.funding_payment_completed_at ;;
    description: "The timestamp of when the funding is completed for the cycle"
    group_label: "Payroll Timestamps"
  }

  dimension_group: rtp_integration_created {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.rtp_integration_created_at ;;
    description: "Date and time when the rtp integration was set as TRUE"
    group_label: "Deel Local Dimensions"
  }

  dimension_group: vendor_entity_created {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.vendor_entity_created_at ;;
    description: "Date and time when entity has been migrated to the vendor"
    group_label: "Payroll Information"
  }


  dimension: funding_amount {
    type: number
    sql: ${TABLE}.funding_amount ;;
    description: "The funding amount of the cycle"
  }

  dimension: last_cycle_status_action {
    type: string
    sql: ${TABLE}.last_cycle_status_action ;;
    description: "Deactivate if the cycle was turned off by PRM, activate if the deactivate action was undo by PRM"
  }

  dimension: last_status_changed_by_id {
    type: string
    group_label: "Payroll ID"
    sql: ${TABLE}.last_status_changed_by_id ;;
    description: "The user_id of the PRM who took action on the cycle in PCC"
  }

  dimension: is_pcc_cycle_deactivated {
    type: yesno
    sql: ${TABLE}.is_pcc_cycle_deactivated ;;
    description:
    "
    TRUE: if the payroll cycle is deactivated in PCC
    FALSE: the payroll cycle is re-activate through PCC OR the cycle isn't updated status through PCC therefore by default it is active
    "
  }

  dimension: funding_status {
    type: string
    group_label: "Payroll Status"
    sql: ${TABLE}.funding_status ;;
    description: "The funding status of the cycle"
  }

  dimension: is_missing_payroll_calendar {
    type: yesno
    group_label: "Payroll Calendar Quality"
    sql: ${TABLE}.is_missing_payroll_calendar ;;
    description: "TRUE if the cycle does not have a payroll calendar attached to it"
  }

  dimension: is_payroll_calendar_wrong_order {
    type: yesno
    group_label: "Payroll Calendar Quality"
    sql: ${TABLE}.is_payroll_calendar_wrong_order ;;
    description: "TRUE if the calendar dates in payroll calendar is following the wrong order.
For DEEL payment cycles the right order is: cycle start date > publishing/processing date > approval date > funding date > payment receipt date > payslip publishing date > pay date
For SELF payment cycles the right order is: cycle start date > publishing/processing date > approval date > payslip publishing date > pay date"
  }

  dimension: has_calendar_date_above_threshold {
    type: yesno
    group_label: "Payroll Calendar Quality"
    sql: ${TABLE}.has_calendar_date_above_threshold ;;
    description: "TRUE if at least one of the payroll calendar dates is 61 days or more forward of the cycle start date. The limit is 60 days."
  }

  dimension: has_calendar_date_before_start_date {
    type: yesno
    group_label: "Payroll Calendar Quality"
    sql: ${TABLE}.has_calendar_date_before_start_date ;;
    description: "TRUE if at least one of the payroll calendar dates is before the cycle start date"
  }

  dimension: has_payroll_calendar_issue {
    type: yesno
    group_label: "Payroll Calendar Quality"
    sql: ${TABLE}.has_payroll_calendar_issue ;;
    description: "TRUE if at least one of the payroll calendar checks fails meaning the payroll calendar should fix their dates"
  }

  dimension: has_rtp_enabled {
    type: yesno
    sql: ${TABLE}.has_rtp_enabled ;;
    description: "TRUE if the entity has Real Time Payroll (RTP) enabled.In order to use RTP, each entity needs to be configured and turned on"
  }

  dimension: invoice_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.invoice_id ;;
    description: "The invoice ID of the cycle"
  }

  dimension: invoice_oid {
    type: string
    group_label: "ID"
    sql: ${TABLE}.invoice_oid ;;
    description: "The invoice OID of the cycle"
  }

  dimension: funding_invoice_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.funding_invoice_id ;;
    description: "The funding invoice ID of the cycle"
  }

  dimension_group: funding_invoice_issued {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.funding_invoice_issued_date ;;
    description: "Date when the payroll funding invoice was issued."
  }

  dimension_group: funding_invoice_paid {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.funding_invoice_paid_date ;;
    description: "Date when the payroll funding invoice was paid."
  }

  dimension_group: funding_money_received {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.funding_money_received_date ;;
    description: "Date when the funding payment was received."
  }

  dimension_group: employee_paid {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employee_paid_date ;;
    description: "Date when the employee was paid."
  }

  dimension: days_funding_invoice_issued_to_paid {
    type: string
    sql: ${TABLE}.days_funding_invoice_issued_to_paid ;;
    description: "Difference in days between the funding invoice's Issued Date and Paid Date."
  }

  dimension: days_funding_invoice_paid_to_money_received {
    type: string
    sql: ${TABLE}.days_funding_invoice_paid_to_money_received ;;
    description: "Difference in days between the funding invoice's Paid Date and Funding Updated Date (date when the money was received)."
  }

  dimension: days_money_received_to_employee_paid {
    type: string
    sql: ${TABLE}.days_money_received_to_employee_paid ;;
    description: "Difference in days between Funding Updated Date (date when the money was received) and Payout Package Updated Date (date when the employee was paid)."
  }

  dimension: is_eligible_for_pts_report {
    type: yesno
    sql: ${TABLE}.is_eligible_for_pts_report ;;
    description: "Indicates whether the client funds their payroll and the funds are available in PayPro"
  }

  dimension: pms_state {
    group_label: "PMS dimensions"
    type: string
    sql: ${TABLE}.pms_state ;;
    description: "State of the cycle from PMS"
  }

  dimension: is_offcycle_automated {
    type: yesno
    sql: ${TABLE}.is_offcycle_automated ;;
    description: "Whether the offcycle was created using instant EOR offcycle feature"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    label: "Count Payroll Cycle"
    group_label: "Payroll Metrics"
    description: "Count of payroll events (cycles)"
    type: count
    drill_fields: [detail*]
  }

#}

}
