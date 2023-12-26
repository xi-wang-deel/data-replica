view: fact_contracts {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTS"
  ;;

  dimension: contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }

  dimension: creator_profile_id {
    type: number
    sql: ${TABLE}."CREATOR_PROFILE_ID" ;;
  }

  dimension: is_active_now {
    description: "Shows whether the contract is active atm. Deel internal eors are also included"
    type: yesno
    sql: ${TABLE}."IS_ACTIVE_NOW" ;;
  }

  dimension_group: activated {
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
    sql: CAST(${TABLE}."ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deactivated {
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
    sql: CAST(${TABLE}."DEACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_shielded {
    type: yesno
    sql: ${TABLE}."IS_SHIELDED" ;;
  }

  dimension: is_premium {
    type: yesno
    sql: ${TABLE}."IS_PREMIUM" ;;
  }

  dimension: has_work_visa {
    type: yesno
    sql: ${TABLE}."HAS_WORK_VISA" ;;
  }

  dimension: has_misclassification_signal {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}."has_misclassification_signal" ;;
    description: "Boolean returns true if hris profile has a misclassification_assessment"
  }


  dimension: has_mobility_management_fee_subscription {
    type: yesno
    sql: ${TABLE}."has_mobility_management_fee_subscription" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: eor_team_id {
    type: number
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: owner_id {
    type: number
    hidden: yes
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: template_id {
    type: number
    sql: ${TABLE}."TEMPLATE_ID" ;;
  }

  dimension: job_title_id {
    type: number
    sql: ${TABLE}."JOB_TITLE_ID" ;;
  }

  dimension: seniority_id {
    type: number
    sql: ${TABLE}."SENIORITY_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: shield_msa_contract_id {
    type: number
    sql: ${TABLE}."SHIELD_MSA_CONTRACT_ID" ;;
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK";;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension_group: latest_misclassification_signal_created_at {
    type: time
    group_label: "Contract Derived"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    description: "Timestamp for the latest misclassification singal"
    sql: CAST(${TABLE}."LATEST_MISCLASSIFICATION_ASSESSMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: people_list_status {
    type: string
    sql: ${TABLE}."PEOPLE_LIST_STATUS" ;;
    description: "This is the App status in the People List for this profile / contract combination."
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: job_title_name {
    type: string
    sql: ${TABLE}."JOB_TITLE_NAME" ;;
  }

  dimension: seniority_level {
    type: number
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: seniority_name {
    type: string
    sql: ${TABLE}."SENIORITY_NAME" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
  }

  dimension: po_number {
    label: "Purchase Order (PO)"
    description: "Purchase Order attached to the contract"
    type: string
    sql: ${TABLE}."CONTRACT_PO_NUMBER" ;;
  }

  dimension: contract_label {
    type: string
    sql:
      case
        when ${TABLE}."CONTRACT_TYPE" in ('eor')
          then 'eor'
        when ${TABLE}."CONTRACT_TYPE" in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
          then 'contractor'
        else 'other' end;;
  }

  dimension_group: completed_at {
    type: time
    sql: ${TABLE}."COMPLETED_AT" ;;
  }

  dimension_group: completion_date {
    type: time
    sql: ${TABLE}."COMPLETION_DATE" ;;
  }

  dimension_group: effective_date {
    type: time
    sql: ${TABLE}."EFFECTIVE_DATE" ;;
  }

  dimension_group: initial_effective_date {
    type: time
    sql: ${TABLE}."INITIAL_EFFECTIVE_DATE" ;;
  }

  dimension_group: client_signed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: contractor_signed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: CAST(${TABLE}."CONTRACTOR_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: first_sign {
    type: string
    sql: ${TABLE}."FIRST_SIGN" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: country {
    map_layer_name: countries
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: timezone {
    type: string
    sql: CASE
          WHEN ${TABLE}."TIMEZONE" = 'Africa/Casablanca' THEN 'Etc/GMT-1'
          WHEN ${TABLE}."TIMEZONE" = 'Europe/Saratov' THEN 'Etc/GMT-4'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Atyrau' THEN 'Etc/GMT-5'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Qostanay' THEN 'Etc/GMT-6'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Yangon' THEN 'Asia/Rangoon'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Famagusta' THEN 'Asia/Nicosia'
          WHEN ${TABLE}."TIMEZONE" = 'America/Nuuk' THEN 'America/Godthab'
          WHEN ${TABLE}."TIMEZONE" = 'America/Punta_Arenas' THEN 'America/Santiago'
          ELSE ${TABLE}."TIMEZONE" END
          ;;
  }

  # dimension_group: termination_notice_date {
  #   type: time
  #   timeframes: [
  #     raw,
  #     time,
  #     date,
  #     week,
  #     month,
  #     quarter,
  #     year,
  #     hour_of_day,
  #     day_of_week
  #   ]
  #   sql: ${TABLE}."TERMINATION_NOTICE_DATE" ;;
  # }

  dimension: termination_notice_days {
    type: number
    sql: ${TABLE}."TERMINATION_NOTICE_DAYS" ;;
  }

  dimension: withholding_tax_percentage {
    type: number
    sql: ${TABLE}."WITHHOLDING_TAX_PERCENTAGE" ;;
  }

  dimension: invited_client_email {
    type: string
    sql: ${TABLE}."INVITED_CLIENT_EMAIL" ;;
  }

  dimension_group: invited_client_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: CAST(${TABLE}."CLIENT_INVITED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: note {
    type: string
    sql: ${TABLE}."NOTE" ;;
  }

  dimension: who_reports {
    type: string
    sql: ${TABLE}."WHO_REPORTS" ;;
  }

  dimension: approves {
    type: number
    sql: ${TABLE}."APPROVES" ;;
  }

  dimension: invited_contractor_email {
    type: string
    sql: ${TABLE}."INVITED_CONTRACTOR_EMAIL" ;;
  }

  dimension_group: invited_contractor_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: CAST(${TABLE}."CONTRACTOR_INVITED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: invited_employee_or_contractor_email {
    type: string
    sql: ${TABLE}."INVITED_EMPLOYEE_OR_CONTRACTOR_EMAIL" ;;
  }

  dimension: employee_or_contractor_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_OR_CONTRACTOR_NAME" ;;
  }

  dimension: is_contractor_invited {
    type: number
    sql: ${TABLE}."IS_CONTRACTOR_INVITED" ;;
  }

  dimension: is_latest_contract_for_contractor {
    type: number
    sql: ${TABLE}."IS_LATEST_CONTRACT_FOR_CONTRACTOR" ;;
  }

  dimension: may_have_equity {
    type: string
    sql: ${TABLE}."MAY_HAVE_EQUITY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: special_clause {
    type: string
    sql: ${TABLE}."SPECIAL_CLAUSE" ;;
  }

  dimension: client_signature {
    type: string
    sql: ${TABLE}."CLIENT_SIGNATURE" ;;
  }

  dimension: pdf {
    type: string
    sql: ${TABLE}."PDF" ;;
  }

  dimension: attachment {
    type: string
    sql: ${TABLE}."ATTACHMENT" ;;
  }

  dimension_group: additional_information_reviewed_at {
    type: time
    sql: ${TABLE}."ADDITIONAL_INFORMATION_REVIEWED_AT" ;;
  }

  dimension_group: signed_completion_date {
    type: time
    sql: ${TABLE}."SIGNED_COMPLETION_DATE" ;;
  }

  dimension: contractor_signature {
    type: string
    sql: ${TABLE}."CONTRACTOR_SIGNATURE" ;;
  }

  dimension: is_main_income {
    type: string
    sql: ${TABLE}."IS_MAIN_INCOME" ;;
  }

  dimension: country_specific_check_items_done {
    type: string
    sql: ${TABLE}."COUNTRY_SPECIFIC_CHECK_ITEMS_DONE" ;;
  }

  dimension_group: created_at {
    type: time
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated_at {
    type: time
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: new_or_renewal_payment {
    type: string
    sql: ${TABLE}."NEW_OR_RENEWAL_PAYMENT" ;;
  }

  dimension: termination_notice_days_group {
    type: string
    sql: ${TABLE}."TERMINATION_NOTICE_DAYS_GROUP" ;;
  }

  dimension: time_to_countersign {
    type: number
    sql: ${TABLE}."TIME_TO_COUNTERSIGN" ;;
  }

  dimension: days_to_start {
    type: number
    sql: ${TABLE}."DAYS_TO_START" ;;
  }

  dimension: days_to_start_bucket {
    type: string
    sql: ${TABLE}."DAYS_TO_START_BUCKET" ;;
  }

  dimension_group: first_payment {
    type: time
    sql: ${TABLE}."FIRST_PAYMENT_AT" ;;
  }

  dimension_group: last_payment {
    type: time
    sql: ${TABLE}."LAST_PAYMENT_AT" ;;
  }

  dimension_group: next_payment_due {
    type: time
    sql: ${TABLE}."NEXT_PAYMENT_DUE_AT" ;;
  }

  dimension: payment_cycle_status {
    type: string
    sql: ${TABLE}."PAYMENT_CYCLE_STATUS" ;;
  }

  dimension: is_salary_insight_match {
    type: string
    sql: ${TABLE}."IS_SALARY_INSIGHT_MATCH" ;;
  }

  dimension: confidence {
    type: string
    sql: ${TABLE}."CONFIDENCE" ;;
  }

  dimension: is_only_missing_country {
    type: string
    sql: ${TABLE}."IS_ONLY_MISSING_COUNTRY" ;;
  }

  dimension: is_only_missing_seniority {
    type: string
    sql: ${TABLE}."IS_ONLY_MISSING_SENIORITY" ;;
  }

  dimension: is_only_missing_jobtitle {
    type: string
    sql: ${TABLE}."IS_ONLY_MISSING_JOBTITLE" ;;
  }

  dimension: month_scaling {
    type: number
    sql: ${TABLE}."MONTH_SCALING" ;;
  }

  dimension: payment_cycle_scale {
    type: string
    sql: ${TABLE}."PAYMENT_CYCLE_SCALE" ;;
  }

  dimension: salary_histogram_bucket {
    type: number
    sql: ${TABLE}."SALARY_HISTOGRAM_BUCKET" ;;
  }

  dimension_group: contractor_signed_at_updated_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: CAST(${TABLE}."CONTRACTOR_SIGNED_AT_UPDATED_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Date of the first contract update related to the fact that contract was signed by contractor."
  }

  dimension_group: last_status_updated {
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
    sql: CAST(${TABLE}."LAST_STATUS_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Date of the last status update."
  }

  dimension: eor_start_date_buffer {
    type: number
    sql: ${TABLE}."EOR_START_DATE_BUFFER" ;;
  }

  dimension: current_tags {
    type: string
    sql: ${TABLE}."CURRENT_TAGS"::text ;;
  }

  dimension: national_register_number {
    type: string
    sql: ${TABLE}."NATIONAL_REGISTER_NUMBER";;
  }

  dimension: has_start_date_on_creation {
    type: yesno
    sql: ${TABLE}."HAS_START_DATE_ON_CREATION" ;;
  }

  dimension: has_end_date_on_creation {
    type: yesno
    sql: ${TABLE}."HAS_END_DATE_ON_CREATION" ;;
  }

  dimension: has_pending_work_statement {
    type: yesno
    sql: ${TABLE}."HAS_PENDING_WS" ;;
  }

  dimension: is_w9_tax_form_required {
    type: yesno
    sql: ${TABLE}."IS_W9_TAX_FORM_REQUIRED" ;;
  }

  dimension: has_w9_tax_form_uploaded {
    type: yesno
    sql: ${TABLE}."HAS_W9_TAX_FORM_UPLOADED" ;;
  }

  dimension: is_eligible_for_advance {
    type: yesno
    sql: ${TABLE}."IS_ELIGIBLE_FOR_ADVANCE" ;;
    description: "If contractor is eligible for deel advance"
  }

  dimension: was_mass_upload {
    type: yesno
    sql: ${TABLE}."WAS_IN_MASS_UPLOAD" ;;
  }

  dimension: has_background_check {
    type: yesno
    sql: ${TABLE}."HAS_BACKGROUND_CHECK" ;;
  }

  dimension: custom_template_id {
    type: number
    description: "ID of the custom templated used to create the contract"
    sql: ${TABLE}."CUSTOM_TEMPLATE_ID" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension_group: gp_start {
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
    sql: CAST(${TABLE}."GP_START_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Date of GP contract start."
  }

  ################
  # SETS
  ################

  set: detail {
    fields: [
      contract_id,
      admin_dash_link,
      organization.company_name,
      account_owner.user_name,
      organization.account_name,
      client_profile_id,
      contractor_profile_id,
      creator_profile_id,
      time_to_countersign,
      contract_type_group,
      status,
      created_at_time,
      updated_at_time,
      effective_date_time,
      client_signed_time,
      contractor_signed_time,
      completed_at_time,
    ]
  }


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


  #####################
  # CUSTOM DIMENSIONS
  #####################

  dimension: admin_web_link {
    type: string
    sql: concat(${TABLE}."ADMIN_DASH_LINK", '/details');;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: admin_payslip_link {
    type: string
    sql: concat(${TABLE}."ADMIN_DASH_LINK", '/payslips');;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension_group: contractor_signed_timezone {
    type: time
    timeframes: [
      date,
      time,
    ]
    sql: convert_timezone(${timezone}, ${TABLE}."CONTRACTOR_SIGNED_AT") ;;
  }

  dimension_group: client_signed_timezone {
    type: time
    timeframes: [
      date,
      time,
    ]
    sql: convert_timezone(${timezone}, ${TABLE}."CLIENT_SIGNED_AT") ;;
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

  dimension: payment_cycle_status_is_overdue_or_on_time {
    type: string
    sql:  case when ${payment_cycle_status} in ('overdue') then 'Overdue'
          else 'On_Time'
    end   ;;
    description: "Groups to Indicates if payment was made on time or overdue"
  }

  dimension: days_since_last_update {
    type: number
    label: "Days since last contract update"
    value_format: "0.00"
    sql: datediff('hour', ${updated_at_raw}, current_timestamp()) / 24 ;;
  }

  dimension: hours_since_last_status_updated {
    type: number
    sql: datediff(hours, ${last_status_updated_time}, current_timestamp()) ;;
    description: "Time in hours since the last contract status update."
  }

  dimension: days_since_last_status_updated {
    type: number
    sql: datediff(hours, ${last_status_updated_time}, current_timestamp()) / 24 ;;
    description: "Time in hours since the last contract status update."
  }

  dimension: days_since_last_update_sla_status {
    type: string
    label: "SLA status based on days since last update"
    sql: case
          when ${days_since_last_status_updated} < 1.0 then 'A) Within SLA'
          when ${days_since_last_status_updated} < 2.0 then 'B) SLA in risk'
          when ${days_since_last_status_updated} >= 2.0 then 'C) SLA missed'
         end ;;
    html: {% if value == 'A) Within SLA' %}
    <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% elsif value == 'B) SLA in risk' %}
    <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% elsif value == 'C) SLA missed' %}
    <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
    <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %}
    ;;
  }

  dimension: days_since_last_update_sla_status_country_specific {
    type: string
    label: "SLA status based on days since last update"
    sql: case
          when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} <= 0 then 'C) SLA missed'
          when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} <= 1 then 'B) SLA in risk'
          when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} >= 1 then 'A) Within SLA'
         end ;;
    html: {% if value == 'A) Within SLA' %}
          <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == 'B) SLA in risk' %}
          <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == 'C) SLA missed' %}
          <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
          <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %}
          ;;
    description: "SLA category based on eor country data - valid only for contracts awaiting EOR to send EA."
  }

  dimension: days_to_miss_country_specific_SLA {
    type: number
    sql: ${eor_start_date_buffer} - ${days_since_last_status_updated} ;;
    description: "Days left to miss SLA for sending EA."
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_contractor_signed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${contractor_signed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${contractor_signed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${contractor_signed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${contractor_signed_quarter}
    END ;;
  }

  dimension: ic_paid_work_last_complete_month {
    group_label: "IC Earnings"
    label: "IC Paid Submitted Work Last Complete Month (USD)"
    description: "Total amount paid to the contractor for the submitted work in the last complete month (USD)"
    type: number
    value_format: "0.00"
    sql: ${TABLE}."IC_PAID_WORK_LAST_COMPLETE_MONTH" ;;
  }

  dimension: annualized_ic_earnings {
    group_label: "IC Earnings"
    label: "Annualized IC Earnings (USD)"
    description: "Annualized contractor's earnings based on the amount paid to the contractor for the submitted work in the last complete month (USD)"
    type: number
    value_format: "0.00"
    sql: ${ic_paid_work_last_complete_month} * 12 ;;
  }

  # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs before the contractor
  dimension: time_contract_create_to_client_signed {
    label: "# Hours Contract Create To Client Signed"
    description: "Number of hours between the moment the contract is created and the moment the client signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${created_at_raw}, ${client_signed_raw}) ;;
  }

  # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs after the contractor
  dimension: time_contractor_signed_to_client_signed {
    label: "# Hours Contractor Signed To Client Signed"
    description: "Number of hours between the moment the contractor signs and the moment the client signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${contractor_signed_raw}, ${client_signed_raw}) ;;
  }

  # to calculate client signing time when the contractor creates the contract
  dimension: time_invited_client_at_to_client_signed {
    label: "# Hours Invited Client At To Client Signed"
    description: "Number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${invited_client_at_raw}, ${client_signed_raw}) ;;
  }

  # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs before the client
  dimension: time_contract_create_to_contractor_signed {
    label: "# Hours Contract Create To Contractor Signed"
    description: "Number of hours between the moment the contract is created and the moment the contractor signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${created_at_raw}, ${contractor_signed_raw}) ;;
  }

  # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs after the client
  dimension: time_client_signed_to_contractor_signed {
    label: "# Hours Client Signed To Contractor Signed"
    description: "Number of hours between the moment the client signs and the moment the contractor signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${client_signed_raw}, ${contractor_signed_raw}) ;;
  }

  # to calculate contractor signing time when the client creates the contract
  dimension: time_invited_contractor_at_to_contractor_signed {
    label: "# Hours Invited Contractor At To Contractor Signed"
    description: "Number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${invited_contractor_at_raw}, ${contractor_signed_raw}) ;;
  }


  # FIELDS FOR I9 US VERIFICATION

  dimension: i9_sections_1_status {
    type: string
    label: "I9 section 1 status"
    sql: ${TABLE}."I9_SECTIONS_1_STATUS" ;;
    html:
    {% if value == 'approved' %}
      <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }

  dimension: i9_sections_2_status {
    type: string
    label: "I9 section 2 status"
    sql: ${TABLE}."I9_SECTIONS_2_STATUS" ;;
    html:
    {% if value == 'approved' %}
      <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }

  dimension: is_new_i9_process {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: case
          when ${contract_type} = 'employee' and ${client_signed_date} >= '2023-08-01'::date then true
          when ${contract_type} = 'global_payroll' and ${gp_start_date} >= '2023-08-16'::date then true
          else false
         end
          ;;
  }

  dimension: is_i9_section_2_approved {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: iff(${i9_sections_2_status} = 'approved', true, false) ;;
  }

  dimension: i9_deadline {
    group_label: "I9 dimensions - US only"
    type: date
    sql: case
            when ${country} = 'US' and ${is_new_i9_process} = 'no' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then '2023-08-31'::date
            when ${contract_type} = 'employee' and ${country} = 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then dateadd('day', 3, ${client_signed_date}::date)
            when ${contract_type} = 'global_payroll' and ${country} = 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then dateadd('day', 3, ${gp_start_date}::date)
         end;;
  }

  dimension: i9_days_left_before_deadline {
    group_label: "I9 dimensions - US only"
    type: number
    value_format_name: decimal_1
    sql: iff(${country}= 'US', datediff('hour', current_timestamp(), ${i9_deadline}) / 24, null) ;;
  }

  dimension: i9_deadline_missed {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: iff(${i9_days_left_before_deadline} < 0, true, false) ;;
    html:
    {% if value == 'Yes' %}
      <div style="color: black; background-color: #e38b78; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }

  measure: count_i9_section_2_approved {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "Yes"]
  }

  measure: count_i9_section_2_not_approved {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "No", contract_type: "employee, global_payroll"]
  }

  measure: count_i9_section_2_not_approved_deadline_missed {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "Yes"]
  }

  measure: count_i9_section_2_not_approved_deadline_in_3_days {
    type: count
    group_label: "I9 measures - US only"
    filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "No", i9_days_left_before_deadline: "<=3"]
  }

  ###############
  # MEASURES
  ###############

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_po_number {
    label: "Count contracts with PO number"
    description: "Count of contracts with a PO number attached to them"
    type: count
    filters: [po_number: "-NULL"]
  }

  measure: count_contracts_w_visa {
    type: sum
    group_label: "Global mobility measures"
    sql: case when ${has_work_visa} = 'true' then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_salary_match {
    type: sum
    group_label: "Salary insight measures"
    sql: case when ${is_salary_insight_match} = 'true' then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_missing_country {
    type: sum
    group_label: "Salary insight measures"
    sql: case when ${is_only_missing_country} = 'true' then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_missing_seniority {
    type: sum
    group_label: "Salary insight measures"
    sql: case when ${is_only_missing_seniority} = 'true' then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: count_missing_jobtitle {
    type: sum
    group_label: "Salary insight measures"
    sql: case when ${is_only_missing_jobtitle} = 'true' then 1 else 0 end ;;
    drill_fields: [details*]
  }

  measure: avg_time_countersign {
    type:  average
    precision: 2
    value_format: "0.00"
    sql: ${time_to_countersign} ;;
    drill_fields: [details*]
  }

  measure: median_time_countersign {
    type:  number
    value_format: "0.00"
    sql: median(${time_to_countersign}) ;;
    drill_fields: [details*]
  }

  measure: avg_days_since_last_update {
    type: average
    label: "Avg days since last contract update"
    value_format: "0.00"
    sql: ${days_since_last_update} ;;
    drill_fields: [detail*]
  }

  measure: avg_days_since_last_status_updated {
    type: average
    label: "Avg days since last status updated"
    value_format: "0.00"
    sql: ${days_since_last_status_updated} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_contract_create_to_client_signed {
    type: average
    label: "Avg # Hours Contract Create To Client Signed"
    description: "Avg number of hours between the moment the contract is created and the moment the client signs"
    value_format: "0.00"
    sql: ${time_contract_create_to_client_signed} ;;
    drill_fields: [detail*]
  }

  measure: median_time_contract_create_to_client_signed {
    type: median
    label: "Median # Hours Contract Create To Client Signed"
    description: "Median number of hours between the moment the contract is created and the moment the client signs"
    value_format: "0.00"
    sql: ${time_contract_create_to_client_signed} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_contractor_signed_to_client_signed {
    type: average
    label: "Avg # Hours Contractor Signed To Client Signed"
    description: "Avg number of hours between the moment the contractor signs and the moment the client signs"
    value_format: "0.00"
    sql: ${time_contractor_signed_to_client_signed} ;;
    drill_fields: [detail*]
  }

  measure: median_time_invited_client_at_to_client_signed {
    type: median
    label: "Median # Hours Invited Client At To Client Signed"
    description: "Median number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
    value_format: "0.00"
    sql: ${time_invited_client_at_to_client_signed} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_invited_client_at_to_client_signed {
    type: average
    label: "Avg # Hours Invited Client At To Client Signed"
    description: "Average number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
    value_format: "0.00"
    sql: ${time_invited_client_at_to_client_signed} ;;
    drill_fields: [detail*]
  }

  measure: median_time_contractor_signed_to_client_signed {
    type: median
    label: "Median # Hours Contractor Signed To Client Signed"
    description: "Median number of hours between the moment the contractor signs and the moment the client signs"
    value_format: "0.00"
    sql: ${time_contractor_signed_to_client_signed} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_contract_create_to_contractor_signed {
    type: average
    label: "Avg # Hours Contract Create To Contractor Signed"
    description: "Avg number of hours between the moment the contract is created and the moment the contractor signs"
    value_format: "0.00"
    sql: ${time_contract_create_to_contractor_signed} ;;
    drill_fields: [detail*]
  }

  measure: median_time_contract_create_to_contractor_signed {
    type: median
    label: "Median # Hours Contract Create To Contractor Signed"
    description: "Median number of hours between the moment the contract is created and the moment the contractor signs"
    value_format: "0.00"
    sql: ${time_contract_create_to_contractor_signed} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_client_signed_to_contractor_signed {
    type: average
    label: "Avg # Hours Client Signed To Contractor Signed"
    description: "Avg number of hours between the moment the client signs and the moment the contractor signs"
    value_format: "0.00"
    sql: ${time_client_signed_to_contractor_signed} ;;
    drill_fields: [detail*]
  }

  measure: median_time_client_signed_to_contractor_signed {
    type: median
    label: "Median # Hours Client Signed To Contractor Signed"
    description: "Median number of hours between the moment the client signs and the moment the contractor signs"
    value_format: "0.00"
    sql: ${time_client_signed_to_contractor_signed} ;;
    drill_fields: [detail*]
  }

  measure: average_time_invited_contractor_at_to_contractor_signed {
    type: average
    label: "Avg # Hours Invited Contractor At To Contractor Signed"
    description: "Average number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
    value_format: "0.00"
    sql: ${time_invited_contractor_at_to_contractor_signed} ;;
    drill_fields: [detail*]
  }

  measure: median_time_invited_contractor_at_to_contractor_signed {
    type: median
    label: "Median # Hours Invited Contractor At To Contractor Signed"
    description: "Median number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
    value_format: "0.00"
    sql: ${time_invited_contractor_at_to_contractor_signed} ;;
    drill_fields: [detail*]
  }

  measure: count_eligible_contractors_for_advance {
    type: count_distinct
    sql: ${contractor_profile_id} ;;
    drill_fields: [detail*]
    filters: [is_eligible_for_advance: "yes"]
    description: "The number of contractors eligible for deel advance"
  }
}
