access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: fact_payslips {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_payslips
    -- if prod -- analytics.payroll.fact_payslips
    ;;

  dimension: payslip_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."PAYSLIP_ID" ;;
  }

  dimension_group: payslip_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    datatype: datetime
    sql: ${TABLE}.payslip_created_at ;;
    description: "Payslip created date. It is usually the same value as the uploaded_at field"
  }

  dimension_group: cycle_end {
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
    datatype: date
    sql: ${TABLE}."CYCLE_END_DATE" ;;
    description: "Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)"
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
    datatype: date
    sql: ${TABLE}."CYCLE_START_DATE" ;;
    description: "Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)"
  }

  dimension: contract_oid {
    type: string
    description: "Hashed ID for the contract, used on Deel Platform"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: employee_profile_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
    description: "Link to profile table for the profile of the employee"
  }

  dimension: eor_contract_id {
    type: string
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
    description: "Reference to eor contract table"
  }

  dimension: payroll_event_external_id {
    type: string
    description: "Payroll event ID of payslip"
    sql: ${TABLE}."PAYROLL_EVENT_EXTERNAL_ID" ;;
  }

  dimension: filename {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."FILENAME" ;;
    description: "Name of payslip file in admin"
  }

  dimension: payroll_package_id {
    type: string
    sql: ${TABLE}."PAYROLL_PACKAGE_ID" ;;
    description: "Reference to payroll package table"
  }

  dimension_group: payslip_rejected {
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
    sql: ${TABLE}.payslip_rejected_at ;;
    description: "Payslip rejection date"
  }

  dimension: rejected_by_user_id {
    type: string
    sql: ${TABLE}."REJECTED_BY_USER_ID" ;;
    description: "ID of the user who rejected payslips"
  }

  dimension: rejected_reason {
    type: string
    sql: ${TABLE}."REJECTED_REASON" ;;
    description: "The reason for rejecting payslip"
  }

  dimension: payslip_status {
    type: string
    sql: ${TABLE}.payslip_status ;;
    description: "Payslip status. It could be: skipped, pending_approval, approved, published, rejected"
  }

  dimension_group: payslip_updated {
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
    sql: ${TABLE}.payslip_updated_at ;;
    description: "Date on which the payslip record in the data source was last updated"
  }

  dimension_group: payslip_uploaded {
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
    sql: ${TABLE}.payslip_uploaded_at ;;
    description: "Payslip uploaded date. It is usually the same value as the created_at field"
  }

  dimension: uploader_user_id {
    type: string
    sql: ${TABLE}."UPLOADER_USER_ID" ;;
    description: "ID of the user who uploaded payslips"
  }

  dimension: payslip_type {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "The contract type of payslip"
  }

  dimension: payroll_event_type {
    type: string
    description: "The payroll run type of payslip"
    sql: ${TABLE}.payroll_event_type ;;
  }

  dimension: publisher_user_id {
    type: string
    sql: ${TABLE}.publisher_user_id ;;
    description: "ID of the user who published payslips"
  }

  dimension: global_payroll_details_id {
    type: string
    sql: ${TABLE}."GLOBAL_PAYROLL_DETAILS_ID" ;;
  }

  dimension: contract_id {
    label: "Contract ID"
    type: string
    description: "ID of contracts. It is a coalesce of eor contract id, peo contract id, gp contract id and hris contract"
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: payslip_publishing_status {
    type: string
    description: "Payslip publication status calculated by the difference between the expected publishing date and the actual published date of the payslip"
    sql: ${TABLE}."PAYSLIP_PUBLISHING_STATUS" ;;
  }

  dimension_group: payslip_published {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.payslip_published_at ;;
    description: "Date of publication of payslip. When null comes directly from the database, the updated date is taken into account when the status is published"
  }

  dimension_group: expected_payslips_published {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EXPECTED_PAYSLIPS_PUBLISHED_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Date in the calendar date uploaded. Expected date to publish the payslips to worker"
  }

  dimension_group: first_bot_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_BOT_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "Time stamp of first payslip approval made by a bot/automatically"
  }

   dimension_group: first_manual_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_MANUAL_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "Time stamp of first payslip approval made manually"
  }

    dimension_group: last_bot_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.last_bot_approval_at ;;
    description: "Time stamp of last payslip approval made by a bot/automatically"
  }

   dimension_group: last_manual_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LAST_MANUAL_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "Time stamp of last payslip approval made manually"
  }

  dimension: is_uploaded_5_days_before_cycle_end {
    type: yesno
    sql: datediff(days, ${payslip_uploaded_time}, ${cycle_end_date}) >= 5 ;;
  }

  dimension: is_api_integration {
    type: yesno
    description: "Identifies whether the integration of payslips between payroll platforms was done via API"
    sql: ${TABLE}."IS_API_INTEGRATION" ;;
  }

  dimension: count_payslip_approver {
    type: number
    description: "Count of distinct approvers. It can be used to identify if the payslip was approved one or two times"
    sql: ${TABLE}.count_payslip_approver  ;;
  }

  dimension: publisher_user_email {
    label: "Publisher Email"
    group_label: "Payslip Emails"
    type: string
    description: "E-mail of the person who published the payslip in admin"
    sql: ${TABLE}.publisher_user_email ;;
  }

  dimension: uploader_user_email {
    label: "Uploader Email"
    group_label: "Payslip Emails"
    type: string
    description: "E-mail of the person who uploaded the payslip"
    sql: ${TABLE}."UPLOADER_USER_EMAIL" ;;
  }

  dimension: rejector_user_email {
    label: "Rejector Email"
    group_label: "Payslip Emails"
    type: string
    description: "Email of the payslip rejector for cases of rejected payslips"
    sql: ${TABLE}.rejector_user_email ;;
  }

  dimension: list_approver_user_email {
    label: "Payslip Approver email"
    group_label: "Payslip Emails"
    type: string
    description: "List of emails from users who have approved the payslip"
    sql: ${TABLE}.list_approver_user_email ;;
  }

  dimension: is_payslip_ai_validated {
    type: yesno
    description: "TRUE if the payslip passed AI approval validation. To be validated = TRUE, the payslip has to have all three passed checks from gross_amount_matches, net_payment_matches, pay_cycle_matches"
    sql: ${TABLE}.is_payslip_ai_validated ;;
  }

  dimension: is_gross_amount_matched {
    type: yesno
    description: "TRUE if the payslip passed gross amount matching in AI approval"
    sql: ${TABLE}.is_gross_amount_matched ;;
  }

  dimension: is_net_payment_matched {
    type: yesno
    description: "TRUE if the payslip passed net payment matching in AI approval"
    sql: ${TABLE}.is_net_payment_matched ;;
  }

  dimension: is_pay_cycle_matched {
    type: yesno
    description: "TRUE if the payslip passed pay cycle matching in AI approval"
    sql: ${TABLE}.is_pay_cycle_matched ;;
  }

  dimension: ai_approval_matched_on {
    type: string
    description: "The ID that AI approval to match the payslip. E.g, oid"
    sql: ${TABLE}.ai_approval_matched_on ;;
  }

  dimension: first_approver_user_id {
    type: string
    description: "User ID of the first payslip approver"
    sql: ${TABLE}.first_approver_user_id ;;
  }

  dimension: last_approver_user_id {
    type: string
    description: "User ID of the last payslip approver"
    sql: ${TABLE}.last_approver_user_id ;;
  }

  dimension: first_approver_user_email {
    type: string
    description: "User email of the first payslip approver"
    sql: ${TABLE}.first_approver_user_email ;;
  }

  dimension: last_approver_user_email {
    type: string
    description: "User email of the last payslip approver"
    sql: ${TABLE}.last_approver_user_email ;;
  }

  dimension_group: first_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.first_approval_at ;;
    description: "Time when the payslip was first approved"
  }

  dimension_group: last_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.last_approval_at ;;
    description: "Time when the payslip was last approved"
  }

  dimension: net_pay {
    type: number
    description: "Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay.
This includes taxes, social security contributions, and other withholdings."
    sql: ${TABLE}.net_pay ;;
  }

  dimension: payslip_publish_mode {
    type: string
    description: "Null if the payslip wasn't published
    AUTO_PUBLISH if the payslip was published on auto mode
    MANUAL if the payslip was published manually
    "
    sql: ${TABLE}.payslip_publish_mode ;;
  }


  #####################
  #       MEASURES    #
  #####################

  measure: count {
    label: "Count of Payslips"
    type: count
    drill_fields: [contract.admin_payslip_link, payslip_id, payslip_created_date, cycle_start_date, cycle_end_date, payslip_status]
  }

}
