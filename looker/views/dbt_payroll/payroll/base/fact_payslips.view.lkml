access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: fact_payslips {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.fact_payslips
    -- if prod -- analytics.dbt_payroll.fact_payslips
    ;;

  dimension: payslip_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."PAYSLIP_ID" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: ${TABLE}."CYCLE_END" ;;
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
    sql: ${TABLE}."CYCLE_START" ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_oid {
    type: string
    description: "Contract OID"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: employee_profile_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: eor_contract_id {
    type: string
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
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
  }

  dimension: is_most_recent {
    type: yesno
    sql: ${TABLE}."IS_MOST_RECENT" ;;
  }

  dimension: payroll_package_id {
    type: string
    sql: ${TABLE}."PAYROLL_PACKAGE_ID" ;;
  }

  dimension_group: rejected {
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
    sql: CAST(${TABLE}."REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: rejected_by_user_id {
    type: string
    sql: ${TABLE}."REJECTED_BY_USER_ID" ;;
  }

  dimension: rejected_reason {
    type: string
    sql: ${TABLE}."REJECTED_REASON" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: uploaded {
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
    sql: CAST(${TABLE}."UPLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: uploader_user_id {
    type: string
    sql: ${TABLE}."UPLOADER_USER_ID" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: payslip_type {
    type: string
    sql: ${TABLE}."PAYSLIP_TYPE" ;;
  }

  dimension: payroll_event_external_type {
    type: string
    description: "The payroll run type of payslip"
    sql: ${TABLE}."PAYROLL_EVENT_EXTERNAL_TYPE" ;;
  }

  dimension: published_by {
    type: string
    sql: ${TABLE}."PUBLISHED_BY" ;;
  }

  dimension: global_payroll_details_id {
    type: string
    sql: ${TABLE}."GLOBAL_PAYROLL_DETAILS_ID" ;;
  }

  dimension: global_payroll_contract_id {
    type: string
    sql: ${TABLE}."GLOBAL_PAYROLL_CONTRACT_ID" ;;
  }

  dimension: peo_contract_id {
    type: string
    sql: ${TABLE}."PEO_CONTRACT_ID" ;;
  }

  dimension: hris_contract_id {
    type: string
    sql: ${TABLE}."HRIS_CONTRACT_ID" ;;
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

  dimension_group: last_published_payslip_uploaded_date {
    type: time
    datatype: datetime
    timeframes: [
      date
    ]
    sql: CAST(${TABLE}."LAST_PUBLISHED_PAYSLIP_UPLOADED_DATE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: published {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."PUBLISHED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Payslips actual published date"
  }

  dimension_group: expected_payslips_published {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EXPECTED_PAYSLIPS_PUBLISHED_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Expected date to publish the payslip"
  }

  dimension_group: first_bot_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_BOT_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "First date when the bot approved the payslip"
  }

   dimension_group: first_manual_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_MANUAL_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "First date when the payslip was approved manually"
  }

    dimension_group: second_bot_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."SECOND_BOT_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "Second date when the bot approved the payslip"
  }

   dimension_group: last_manual_approval {
    type: time
    datatype: datetime
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LAST_MANUAL_APPROVAL_AT" AS TIMESTAMP_NTZ) ;;
    description: "Last date when the payslip was approved manually"
  }

  dimension: is_uploaded_5_days_before_cycle_end {
    type: yesno
    sql: datediff(days, ${uploaded_time}, ${cycle_end_date}) >= 5 ;;
  }

  dimension: is_api_integration {
    type: yesno
    description: "Identifies whether the integration of payslips between payroll platforms was done via API"
    sql: ${TABLE}."IS_API_INTEGRATION" ;;
  }

  dimension: is_missing_contract_id {
    label: "Is Missing Contract ID"
    type: yesno
    description: "Identifies whether the payslip contract ID is missing in data source"
    sql: ${TABLE}."IS_MISSING_CONTRACT_ID" ;;
  }

  dimension: is_deleted_contract_id {
    label: "IS Deleted Contract ID"
    type: yesno
    description: "Identifies whether the payslip contract ID is a deleted contract in contracts tables. If yes it means the contract ID should you need to carefully evaluate whether the contract should be considered in the payslip metrics"
    sql: ${TABLE}."IS_DELETED_CONTRACT_ID" ;;
  }

  dimension: count_approver {
    type: number
    description: "Count of distinct approvers. It can be used to identify if the payslip was approved one or two times"
    sql: ${TABLE}."COUNT_APPROVER"  ;;
  }

  dimension: publisher_email {
    label: "Publisher Email"
    group_label: "Payslip Emails"
    type: string
    description: "Email of the payslip publisher identified in the field published by"
    sql: ${TABLE}."PUBLISHER_EMAIL" ;;
  }

  dimension: uploader_user_email {
    label: "Uploader Email"
    group_label: "Payslip Emails"
    type: string
    description: "Email of the payslip uploader identified in the field uploader_user_id"
    sql: ${TABLE}."UPLOADER_USER_EMAIL" ;;
  }

  dimension: rejector_email {
    label: "Rejector Email"
    group_label: "Payslip Emails"
    type: string
    description: "Email of the payslip rejector for cases of rejected payslips"
    sql: ${TABLE}."REJECTOR_EMAIL" ;;
  }


  #####################
  #       MEASURES    #
  #####################

  measure: count {
    label: "Count of Payslips"
    type: count
    drill_fields: [contract.admin_payslip_link, payslip_id, created_date, cycle_start_date, cycle_end_date, status]
  }

}
