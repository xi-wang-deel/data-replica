view: fact_contracts {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTS"
  ;;

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK";;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: creator_profile_id {
    type: number
    sql: ${TABLE}."CREATOR_PROFILE_ID" ;;
  }

  dimension: time_to_countersign {
    type: number
    sql: ${TABLE}."TIME_TO_COUNTERSIGN" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS"  ;;
    order_by_field: status_order
  }

  dimension: insurer_contract_status {
    type: string
    sql: case
      when ${status} in ('in_progress', 'processing_payment') then 'Active'
      when ${status} in ('completed', 'cancelled', 'user_cancelled') then 'Terminated'
      else 'Inactive'
      end;;
  }

  dimension: is_insurer_list {
    type: yesno
    sql:  (${status} in ('in_progress', 'processing_payment'))
          or (${status} in ('completed', 'cancelled', 'user_cancelled')
            and ${completed_at_date} >= current_date() - interval '2 week'
            and ${completed_at_date} <= current_date())
      ;;
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}."TIMEZONE" ;;
  }

  dimension: status_order {
    type: number
    sql: CASE
            WHEN ${status} = 'new' THEN 0
            WHEN ${status} = 'under_review' THEN 1
            WHEN ${status} = 'rejected' THEN 2
            WHEN ${status} = 'waiting_for_employee_contract' THEN 3
            WHEN ${status} = 'waiting_for_eor_sign' THEN 4
            WHEN ${status} = 'waiting_for_employee_sign' THEN 6
            WHEN ${status} = 'waiting_for_contractor_sign' THEN 7
            WHEN ${status} = 'awaiting_deposit_payment' THEN 8
            WHEN ${status} = 'waiting_for_client_payment' THEN 9
            WHEN ${status} = 'processing_payment' THEN 10
            WHEN ${status} = 'in_progress' THEN 11
            WHEN ${status} = 'completed' THEN 12
            WHEN ${status} = 'cancelled' THEN 13
            WHEN ${status} = 'user_cancelled' THEN 14
            ELSE 15
          END;;
  }

  measure: avg_time_countersign {
    type:  average
    precision: 2
    value_format: "0.00"
    sql: ${time_to_countersign} ;;
    drill_fields: [details*]
  }

  dimension_group: created_at {
    type: time
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated_at {
    type: time
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: deleted_at {
    type: time
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension_group: effective_date {
    type: time
    sql: ${TABLE}."EFFECTIVE_DATE" ;;
  }

  dimension_group: client_signed_at {
    type: time
    sql: ${TABLE}."CLIENT_SIGNED_AT" ;;
  }

  dimension_group: contractor_signed_at {
    type: time
    sql: ${TABLE}."CONTRACTOR_SIGNED_AT" ;;
  }

  dimension_group: completed_at {
    type: time
    sql: ${TABLE}."COMPLETED_AT" ;;
  }

  dimension_group: _fivetran_synced {
    hidden:  yes
    type: time
    sql: ${TABLE}."_FIVETRAN_SYNCED" ;;
  }

  dimension: _fivetran_deleted {
    hidden:  yes
    type: string
    sql: ${TABLE}."_FIVETRAN_DELETED" ;;
  }

  set: detail {
    fields: [
      contract_id,
      admin_dash_link,
      client_profile_id,
      contractor_profile_id,
      creator_profile_id,
      time_to_countersign,
      contract_type_group,
      status,
      created_at_time,
      updated_at_time,
      deleted_at_time,
      effective_date_time,
      client_signed_at_time,
      contractor_signed_at_time,
      completed_at_time,
    ]
  }


  # dimension: client_profile_id {
  #   type: number
  #   hidden:  yes
  #   sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  # }

  dimension_group: client_signed {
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
    sql: ${TABLE}."CLIENT_SIGNED_AT" ;;
  }

  # dimension: contract_id {
  #   type: number
  #   sql: ${TABLE}."CONTRACT_ID" ;;
  #   primary_key: yes
  # }

  # dimension: contract_type_group {
  #   type: string
  #   sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  #   description: "Milestone, fixed, payg, or eor."
  # }

  # dimension: contractor_profile_id {
  #   type: number
  #   hidden: yes
  #   sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  # }

  dimension_group: contractor_signed {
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
    sql: ${TABLE}."CONTRACTOR_SIGNED_AT" ;;
  }

  # dimension: creator_profile_id {
  #   type: number
  #   hidden:  yes
  #   sql: ${TABLE}."CREATOR_PROFILE_ID" ;;
  # }

  dimension_group: first_payment {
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
    sql: ${TABLE}."FIRST_PAYMENT_AT" ;;
  }

  dimension: is_contractor_invited {
    type: number
    sql: ${TABLE}."IS_CONTRACTOR_INVITED" ;;
  }

  dimension_group: last_payment {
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
    sql: ${TABLE}."LAST_PAYMENT_AT" ;;
  }

  dimension: new_or_renewal_payment {
    type: string
    sql: ${TABLE}."NEW_OR_RENEWAL_PAYMENT" ;;
  }

  dimension_group: next_payment_due {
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
    sql: CAST(${TABLE}."NEXT_PAYMENT_DUE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: organization_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: payment_cycle_status {
    type: string
    sql: ${TABLE}."PAYMENT_CYCLE_STATUS" ;;
  }

  # dimension: status {
  #   type: string
  #   sql: ${TABLE}."STATUS" ;;
  # }

  dimension: team_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: termination_notice_days_group {
    type: string
    sql: ${TABLE}."TERMINATION_NOTICE_DAYS_GROUP" ;;
  }

  dimension: days_to_start {
    type: number
    sql: ${TABLE}."DAYS_TO_START" ;;
  }

  dimension: days_to_start_bucket {
    type: string
    sql: ${TABLE}."DAYS_TO_START_BUCKET" ;;
  }

  # dimension: time_to_countersign {
  #   type: number
  #   sql: ${TABLE}."TIME_TO_COUNTERSIGN" ;;
  # }

  set: details {
    fields: [
      contract_id,
      client_profile_id,
      client.name,
      organization.company_name,
      time_to_countersign,
      contract_type_group,
      status
    ]
  }
}
