view: fact_work_statements {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_work_statements
    -- if prod -- analytics.dbt_postgres_rds.fact_work_statements
    ;;

  dimension: work_statement_id {
    description: "Primary key - unique id of the work statement"
    type: number
    primary_key: yes
    sql: ${TABLE}."WORK_STATEMENT_ID" ;;
  }

  dimension: amended_fields {
    description: "List of changed fields to track for analytics"
    type: string
    sql: ${TABLE}."AMENDED_FIELDS" ;;
  }

  dimension: number_of_fields_amended {
    description: "Number of fields amended in Amended_fields"
    type: number
    sql: array_size(${TABLE}."AMENDED_FIELDS") ;;
  }

  dimension: attachment {
    description: "If not empty - name of uploaded file"
    type: string
    sql: ${TABLE}."ATTACHMENT" ;;
  }

  dimension: client_id {
    description: "Id of the client"
    type: number
    sql: ${TABLE}."CLIENT_ID" ;;
  }

  dimension: client_signature {
    description: "Signature of the client"
    type: string
    sql: ${TABLE}."CLIENT_SIGNATURE" ;;
  }

  dimension_group: client_signed_at {
    description: "When did client signed the contract"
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
    sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: completion {
    description: "When will this contract end"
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
    sql: CAST(${TABLE}."COMPLETION_DATE" AS TIMESTAMP_NTZ);;
  }

  dimension: contract_id {
    description: "ID of the contract"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: contractor_signed_at {
    description: "When did contractor signed the contract"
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
    sql: CAST(${TABLE}."CONTRACTOR_SIGNED_AT" AS TIMESTAMP_NTZ)  ;;
  }

  dimension_group: created {
    description: "Created at"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    description: "Currency to use for this contract"
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: custom_name {
    description: "When using a custom scale, this will represent the task name (such as 'blog post')"
    type: string
    sql: ${TABLE}."CUSTOM_NAME" ;;
  }

  dimension: custom_payment_due_days {
    description: "Custom amount of days before payment will be available"
    type: number
    sql: ${TABLE}."CUSTOM_PAYMENT_DUE_DAYS" ;;
  }

  dimension: cycle_end {
    description: "Cycle end can be either 1-31 or 1-7"
    type: number
    sql: ${TABLE}."CYCLE_END" ;;
  }

  dimension: cycle_end_type {
    description: "Cycle end can be either 1-31 or 1-7"
    type: string
    sql: ${TABLE}."CYCLE_END_TYPE" ;;
  }

  dimension: cycle_scale {
    description: "Scale for payment (how often contractor has to be paid) of the following options: hourly, daily, biweekly, weekly, semimonthly, monthly, calendar-month"
    type: string
    sql: ${TABLE}."CYCLE_SCALE" ;;
  }


  dimension: delegatee_id {
    description: "Who delegated signature, reference to Profile table"
    type: number
    sql: ${TABLE}."DELEGATEE_ID" ;;
  }

  dimension_group: deleted {
    description: "Deleted at"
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: effective {
    description: "When should this statement start"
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
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: next_or_current_effective {
    description: "When should this statement start"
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
    sql: CAST(${TABLE}."NEXT_OR_CURRENT_EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: to_be_applied {
    description: "Date when should this statement be applied"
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
    sql: CAST(${TABLE}."TO_BE_APPLIED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: to_be_applied_at {
    description: "Timestamp when should this statement be applied"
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
    sql: CAST(${TABLE}."TO_BE_APPLIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: first_cycle_day {
    description: "Day of week(1-7)|month(1-31) for payment depends on cycle scale, used in payment cycles dates calculation"
    type: number
    sql: ${TABLE}."FIRST_CYCLE_DAY" ;;
  }

  dimension_group: first_pay {
    description: "Timestamp of first payment date, picked by client on creation"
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
    sql: CAST(${TABLE}."FIRST_PAY_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: first_payment {
    description: "First payment amount"
    type: number
    sql: ${TABLE}."FIRST_PAYMENT" ;;
  }

  dimension: is_only_client_reports {
    description: "If true, contractor cannot report hours on his own"
    type: yesno
    sql: ${TABLE}."IS_ONLY_CLIENT_REPORTS" ;;
  }

  dimension: is_pay_before_weekends {
    description: "Explains should we release money before weekends or not"
    type: yesno
    sql: ${TABLE}."IS_PAY_BEFORE_WEEKENDS" ;;
  }

  dimension: job_title_id {
    description: "ID of the job title"
    type: number
    sql: ${TABLE}."JOB_TITLE_ID" ;;
  }

  dimension: job_title_name {
    description: "Job title"
    type: string
    sql: ${TABLE}."JOB_TITLE_NAME" ;;
  }

  dimension: payment_due_days {
    description: "Custom amount of days before payment will be available"
    type: number
    sql: ${TABLE}."PAYMENT_DUE_DAYS" ;;
  }

  dimension: payment_due_type {
    description: "Type of payment due to calculate end value"
    type: string
    sql: ${TABLE}."PAYMENT_DUE_TYPE" ;;
  }

  dimension: rate {
    description: "Rate per scale in cuntract`s currency"
    type: number
    sql: ${TABLE}."RATE" ;;
  }

  dimension: scale {
    description: "Type of scale for each report"
    type: string
    sql: ${TABLE}."SCALE" ;;
  }

  dimension: scope {
    description: "Scope of work under this statement"
    type: string
    sql: ${TABLE}."SCOPE" ;;
  }

  dimension: second_cycle_day {
    description: "Day of month(1-31) for second payment in 'semimonthly' cycle scale used in cycles dates calculation"
    type: number
    sql: ${TABLE}."SECOND_CYCLE_DAY" ;;
  }

  dimension: seniority_id {
    description: "Id of the seniority"
    type: number
    sql: ${TABLE}."SENIORITY_ID" ;;
  }

  dimension: status {
    description: "Status of this work statement"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: termination_notice_days {
    description: "Amount of days for notice before termination"
    type: number
    sql: ${TABLE}."TERMINATION_NOTICE_DAYS" ;;
  }

  dimension_group: updated_at {
    description: "Updated at"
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: invite_sent_at {
    description: "This is the timestamp of the invite sent by the client to a teammate (also client) to sign the contract on their behalf. Taking the last invitation in case of multiple invitations sent."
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
    sql: CAST(${TABLE}."INVITE_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  #####################
  # CUSTOM DIMENSIONS
  #####################

  dimension: time_for_client_to_sign_amendment {
    type: number
    sql: datediff(minute, ${created_date}, ${client_signed_at_date}) / 60;;
  }

  dimension: time_for_contractor_to_sign_amendment {
    type: number
    sql: datediff(minute, ${client_signed_at_date}, ${contractor_signed_at_date}) / 60;;
  }

  # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is not the same person as the person creating the contract
  dimension: time_invite_at_sent_to_client_signed_at {
    label: "# Hours Invite Sent At To Client Signed"
    description: "Number of hours between the moment client A sends the invite to client B to sign on their behalf and the moment client B signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${invite_sent_at_raw}, ${client_signed_at_raw}) ;;
  }

  ###############
  # MEASURES
  ###############

  measure: count {
    type: count
    drill_fields: [work_statement_id]
  }

  measure: count_distinct_ws {
    type: count_distinct
    sql: ${work_statement_id} ;;
    drill_fields: [work_statement_id]
  }

  measure: avg_time_amendment_signed_by_client {
    type: average
    label: "Avg. Time for client to sign amendment."
    sql: ${time_for_client_to_sign_amendment} ;;
  }

  measure: median_time_amendment_signed_by_client {
    type: median
    label: "P50 Time for client to sign amendment."
    sql: ${time_for_client_to_sign_amendment} ;;
  }

  measure: avg_time_amendment_signed_by_contractor {
    type: average
    value_format: "0.00"
    label: "Avg. Time for contractor to sign amendment."
    sql: ${time_for_contractor_to_sign_amendment} ;;
  }

  measure: median_time_amendment_signed_by_contractor {
    type: median
    label: "P50 Time for contractor to sign amendment."
    sql: ${time_for_contractor_to_sign_amendment} ;;
  }

  measure: average_time_invite_at_sent_to_client_signed {
    type: average
    label: "Avg # Hours Invite Sent At To Client Signed"
    description: "Average number of hours between the moment client A sends the invite to client B to sign on their behalf and the moment client B signs"
    value_format: "0.00"
    sql: ${time_invite_at_sent_to_client_signed_at} ;;
    drill_fields: [fact_contracts.detail*]
  }

  measure: median_time_invite_at_sent_to_client_signed {
    type: median
    label: "Median # Hours Invite Sent At To Client Signed"
    description: "Median number of hours between the moment client A sends the invite to client B to sign on their behalf and the moment client B signs"
    value_format: "0.00"
    sql: ${time_invite_at_sent_to_client_signed_at} ;;
    drill_fields: [fact_contracts.detail*]
  }
}
