view: eor_termination_flows {
  sql_table_name: "DBT_DEEL_EOR_EXPERIENCE"."EOR_TERMINATION_FLOWS"
    ;;

##################
#---PARAMETERS---#
##################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

##################
#---DIMENSIONS---#
##################

  dimension_group: cancelled {
    group_label: "Timestamps"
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
    sql: ${TABLE}."CANCELLED_AT" ;;
  }

  dimension: cancelled_by_user_id {
    type: number
    sql: ${TABLE}."CANCELLED_BY" ;;
  }

  dimension_group: created {
    group_label: "Timestamps"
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: csm_review_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."CSM_REVIEW_STEP__CONFIRMED_AT" ;;
  }

  dimension: csm_review_step__status {
    group_label: "Steps statuses"
    type: string
    sql: ${TABLE}."CSM_REVIEW_STEP__STATUS" ;;
  }

  dimension: current_statuses_array {
    group_label: "Steps statuses"
    type: string
    sql: ${TABLE}."CURRENT_STATUSES_ARRAY"::text ;;
  }

  dimension_group: deposit_refund_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."DEPOSIT_REFUND_STEP__CONFIRMED_AT" ;;
  }

  dimension_group: deposit_refund_step__sent_at {
    group_label: "Timestamps"
    description: "Time when the refund was sent based of 'Termination Completed' log event"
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
    sql: ${TABLE}."DEPOSIT_REFUND_STEP__SENT_AT" ;;
  }

  dimension_group: unenrollment_to_refund_sent {
    type: duration
    description: "Time from benefits unenrollment to deposit refund sent to client"
    sql_start: ${unenrollment_step__confirmed_time} ;;
    sql_end: ${deposit_refund_step__sent_at_time} ;;
    intervals: [day, week]
  }

  dimension_group: desired_end {
    group_label: "Timestamps"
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
    sql: ${TABLE}."DESIRED_END_DATE" ;;
  }

  dimension_group: documents_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."DOCUMENTS_STEP__CONFIRMED_AT" ;;
  }

  dimension: documents_step__is_employee_informed {
    type: yesno
    sql: ${TABLE}."DOCUMENTS_STEP__IS_EMPLOYEE_INFORMED" ;;
  }

  dimension: documents_step__status {
    group_label: "Steps statuses"
    type: string
    sql: ${TABLE}."DOCUMENTS_STEP__STATUS" ;;
  }

  dimension_group: end_date {
    group_label: "Timestamps"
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
    sql: ${TABLE}."END_DATE" ;;
  }

  dimension_group: end_details_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."END_DETAILS_STEP__CONFIRMED_AT" ;;
  }

  dimension: end_details_step__status {
    group_label: "Steps statuses"
    type: string
    sql: ${TABLE}."END_DETAILS_STEP__STATUS" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: ex_assignee_email {
    type: string
    sql: ${TABLE}."EX_ASSIGNEE_EMAIL" ;;
  }

  dimension: ex_assignee_id {
    type: number
    sql: ${TABLE}."EX_ASSIGNEE_ID" ;;
  }

  dimension_group: ex_review_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."EX_REVIEW_STEP__CONFIRMED_AT" ;;
  }

  dimension: ex_review_step__is_csm_input_required {
    type: yesno
    sql: ${TABLE}."EX_REVIEW_STEP__IS_CSM_INPUT_REQUIRED" ;;
  }

  dimension: ex_review_step__is_legal_input_required {
    type: yesno
    sql: ${TABLE}."EX_REVIEW_STEP__IS_LEGAL_INPUT_REQUIRED" ;;
  }

  dimension_group: fee_and_adjustments_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."FEE_AND_ADJUSTMENTS_STEP__CONFIRMED_AT" ;;
  }

  dimension: final_invoice_type {
    type: string
    sql: ${TABLE}."FINAL_INVOICE_TYPE" ;;
  }

  dimension: has_client_provided_consent_to_get_hired {
    type: yesno
    sql: ${TABLE}."HAS_CLIENT_PROVIDED_CONSENT_TO_GET_HIRED" ;;
  }

  dimension: is_migrated {
    group_label: "Flags (Y/N)"
    type: yesno
    sql: ${TABLE}."IS_MIGRATED" ;;
  }

  dimension: is_sensitive {
    group_label: "Flags (Y/N)"
    type: yesno
    sql: ${TABLE}."IS_SENSITIVE" ;;
  }

  dimension: legal_fee_amount {
    group_label: "Flags (Y/N)"
    type: number
    sql: ${TABLE}."LEGAL_FEE_AMOUNT" ;;
  }

  dimension: legal_fee_state {
    type: string
    sql: ${TABLE}."LEGAL_FEE_STATE" ;;
  }

  dimension_group: legal_review_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."LEGAL_REVIEW_STEP__CONFIRMED_AT" ;;
  }

  dimension: legal_review_step__severance_type {
    type: string
    sql: ${TABLE}."LEGAL_REVIEW_STEP__SEVERANCE_TYPE" ;;
  }

  dimension: legal_review_step__status {
    group_label: "Steps statuses"
    type: string
    sql: ${TABLE}."LEGAL_REVIEW_STEP__STATUS" ;;
  }

  dimension_group: off_cycle_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."OFF_CYCLE_STEP__CONFIRMED_AT" ;;
  }

  dimension_group: offboarding_payments_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."OFFBOARDING_PAYMENTS_STEP__CONFIRMED_AT" ;;
  }

  dimension: offboarding_payments_step__is_severance_confirmed {
    type: yesno
    sql: ${TABLE}."OFFBOARDING_PAYMENTS_STEP__IS_SEVERANCE_CONFIRMED" ;;
  }

  dimension: old_termination_id {
    type: number
    sql: ${TABLE}."OLD_TERMINATION_ID" ;;
  }

  dimension: prm_status {
    group_label: "Steps statuses"
    type: string
    sql: ${TABLE}."PRM_STATUS" ;;
  }

  dimension: pto_amount {
    type: number
    sql: ${TABLE}."PTO_AMOUNT" ;;
  }

  dimension: pto_state {
    type: string
    sql: ${TABLE}."PTO_STATE" ;;
  }

  dimension_group: request_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."REQUEST_STEP__CONFIRMED_AT" ;;
  }

  dimension: request_step__time_off_used_in_days_by_year {
    type: string
    sql: ${TABLE}."REQUEST_STEP__TIME_OFF_USED_IN_DAYS_BY_YEAR" ;;
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}."REQUESTER_ID" ;;
  }

  dimension_group: resignation_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."RESIGNATION_STEP__CONFIRMED_AT" ;;
  }

  dimension: resignation_template_id {
    type: number
    sql: ${TABLE}."RESIGNATION_TEMPLATE_ID" ;;
  }

  dimension: request_step__reason {
    type: string
    sql: ${TABLE}."REQUEST_STEP__REASON" ;;
  }

  dimension: request_step__additional_reason {
    type: string
    sql: ${TABLE}."REQUEST_STEP__ADDITIONAL_REASON" ;;
  }

  dimension: request_step__reason_detail {
    type: string
    sql: ${TABLE}."REQUEST_STEP__REASON_DETAIL" ;;
  }

  dimension: request_step__severance_type {
    type: string
    sql: ${TABLE}."REQUEST_STEP__SEVERANCE_TYPE" ;;
  }

  dimension: request_step__severance_amount {
    type: number
    sql: ${TABLE}."REQUEST_STEP__SEVERANCE_AMOUNT" ;;
  }

  dimension: severance_amount {
    type: number
    sql: ${TABLE}."SEVERANCE_AMOUNT" ;;
  }

  dimension: severance_state {
    type: string
    sql: ${TABLE}."SEVERANCE_STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: termination_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TERMINATION_ID" ;;
  }

  dimension: time_off_used_in_days {
    type: string
    sql: ${TABLE}."TIME_OFF_USED_IN_DAYS" ;;
  }

  dimension: triggered_by {
    type: string
    sql: ${TABLE}."TRIGGERED_BY" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: unenrollment_step__confirmed {
    group_label: "Timestamps"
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
    sql: ${TABLE}."UNENROLLMENT_STEP__CONFIRMED_AT" ;;
  }

  dimension_group: updated {
    group_label: "Timestamps"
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: xstate_template_id {
    type: string
    sql: ${TABLE}."XSTATE_TEMPLATE_ID" ;;
  }

  dimension: offboarding_admin_link {
    type: string
    sql: 'https://admin.deel.network/eor/termination_v3/'||${termination_id} ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: active_termination_step {
    type: string
    sql: ${TABLE}."ACTIVE_TERMINATION_STEP" ;;
  }

  dimension: hrx_actionable_step {
    type: string
    sql: ${TABLE}."HRX_ACTIONABLE_STEP" ;;
  }

  dimension: hours_from_request_to_unenrollment_confirmed {
    type: number
    sql: ${TABLE}."HOURS_FROM_REQUEST_TO_UNENROLLMENT_CONFIRMED" ;;
    value_format_name: duration_hours
    description: "Total time from request to unenrollment being confirmed (from step 0 to 8)."
  }

  dimension: employee_experience_processing_time_hours {
    type: number
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROCESSING_TIME_HOURS" ;;
    value_format_name: duration_hours
    description: "Time in hours of processing time by HRX team. It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment."
  }

  dimension: employee_experience_processing_time_business_hours {
    type: number
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROCESSING_TIME_BUSINESS_HOURS" ;;
    value_format_name: duration_hours
    description: "Time in business hours (excluding weekends) of processing time by HRX team. It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment."
  }

  dimension: last_confirmed_step {
    type: string
    sql: ${TABLE}."LAST_CONFIRMED_STEP" ;;
  }

  dimension_group: last_step_confirmed_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}."LAST_STEP_CONFIRMED_AT" ;;
  }

  dimension: active_step_documents_duration_business_days {
    type: number
    sql: ${TABLE}."ACTIVE_STEP_DOCUMENTS_DURATION_BUSINESS_DAYS" ;;
    value_format_name: duration_days
  }

  dimension: is_addressable {
    type: yesno
    sql: ${TABLE}."IS_ADDRESSABLE" ;;
    description: "True if the eor termination is addressable. Defined by a combination of Reason and Additional Reasons."
  }

  dimension: is_employee_staying_with_deel {
    type: yesno
    sql: ${TABLE}."IS_EMPLOYEE_STAYING_WITH_DEEL" ;;
    description: "User selected TRUE when asked if employee is staying with Deel."
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension_group: off_cycle_or_fee_and_adjustments_step__confirmed {
    group_label: "Timestamps"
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
    sql: coalesce(${TABLE}."FEE_AND_ADJUSTMENTS_STEP__CONFIRMED_AT", ${TABLE}."OFF_CYCLE_STEP__CONFIRMED_AT") ;;
  }

  dimension: days_since_last_termination_update {
    type: number
    sql: datediff(hour, ${updated_time}, current_timestamp()) / 24 ;;
    description: "Days since the last termination update."
    value_format_name: duration_days
  }

  dimension: days_since_created {
    type: number
    sql: datediff(hour, ${created_time}, current_timestamp()) / 24 ;;
    description: "Days since offboarding requested."
    value_format_name: duration_days
  }

  dimension: days_from_created_to_offcycle_or_fee_and_adjustment_confirmed {
    type: number
    sql: datediff(hour, ${created_time}, ${off_cycle_or_fee_and_adjustments_step__confirmed_time}) / 24 ;;
    description: "Duration in days between offboarding requested and off cycle or fee and adjustment step confirmed."
    value_format_name: duration_days
  }

  dimension: days_since_end_date {
    type: number
    sql: datediff(hour, ${end_date_date}, current_timestamp()) / 24 ;;
    description: "Days since end date."
    value_format_name: duration_days
  }

  dimension: days_from_end_date_to_offcycle_or_fee_and_adjustment_confirmed {
    type: number
    sql: datediff(hour, ${end_date_time}, ${off_cycle_or_fee_and_adjustments_step__confirmed_time}) / 24 ;;
    description: "Duration in days between end date and off cycle or fee and adjustment step confirmed."
    value_format_name: duration_days
  }

  dimension_group: time_from_created_to_documents_confirmed{
    type: duration
    intervals: [hour, day]
    sql_start: ${created_time} ;;
    sql_end: ${documents_step__confirmed_time} ;;
    description: "Time between request created and documents confirmed"
  }

  dimension: dynamic_timeframe_created {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${created_date}
        when {% parameter timeframe_picker %} = 'Week' then ${created_week}
        when {% parameter timeframe_picker %} = 'Month' then ${created_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${created_quarter}
      end ;;
  }

  dimension: dynamic_timeframe_updated {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${updated_date}
        when {% parameter timeframe_picker %} = 'Week' then ${updated_week}
        when {% parameter timeframe_picker %} = 'Month' then ${updated_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${updated_quarter}
      end ;;
  }

  dimension: is_employee_notified_by_client {
    group_label: "Flags (Y/N)"
    type: string
    sql:
    case
        when ${type} = 'RESIGNATION' then 'NA'
        when ${type} = 'TERMINATION' and ${documents_step__is_employee_informed} = 'true' then 'Yes'
        when ${type} = 'TERMINATION' and ${documents_step__is_employee_informed} != 'true' then 'No'
        when ${type} = 'TERMINATION' and ${documents_step__is_employee_informed} is null then 'No'
    end;;
  }

  dimension: confirmed_severance_time {
    type: string
    sql:
    case
        when ${offboarding_payments_step__confirmed_date} is null then 'Not confirmed'
        when ${offboarding_payments_step__confirmed_date} is not null and ${severance_amount} is null and ${type} = 'TERMINATION' AND ${severance_state} = 'TBD' and ${legal_review_step__severance_type} != 'CASH' and ${legal_review_step__severance_type} is not null then concat(${severance_amount}::varchar,' ',${legal_review_step__severance_type})
        when ${offboarding_payments_step__confirmed_date} is not null and ${severance_amount} is null and ${type} = 'RESIGNATION' AND ${severance_state} = 'TBD' and ${request_step__severance_type} != 'CASH' and ${request_step__severance_type} is not null then concat(${request_step__severance_amount}::varchar,' ',${request_step__severance_type})
        else 'Not confirmed'
    end;;
  }


  dimension: confirmed_severance_amount {
    type: string
    sql:
    case
        when ${offboarding_payments_step__confirmed_date} is null then 'Not confirmed'
        when ${offboarding_payments_step__confirmed_date} is not null and ${severance_amount} is not null and ${offboarding_payments_step__is_severance_confirmed} = 'true' then ${severance_amount}::varchar
        when ${offboarding_payments_step__confirmed_date} is not null and ${severance_amount} is null and ${type} = 'TERMINATION' and ${severance_state} = 'TBD' and ${legal_review_step__severance_type} = 'CASH' then ${severance_amount}::varchar
        when ${offboarding_payments_step__confirmed_date} is not null and ${severance_amount} is null and ${type} = 'RESIGNATION' and ${severance_state} = 'TBD' and ${request_step__severance_type} = 'CASH' then ${request_step__severance_amount}::varchar
        else 'Not confirmed'
    end;;
  }

  dimension_group: notice_end {
    group_label: "Timestamps"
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
    sql: case
          when ${confirmed_severance_time} ilike '%day%' then dateadd('day', split_part(${confirmed_severance_time}, ' ', 0), ${end_date_raw})
          when ${confirmed_severance_time} ilike '%week%' then dateadd('week', split_part(${confirmed_severance_time}, ' ', 0), ${end_date_raw})
          when ${confirmed_severance_time} ilike '%month%' then dateadd('month', split_part(${confirmed_severance_time}, ' ', 0), ${end_date_raw})
          when ${confirmed_severance_time} ilike '%year%' then dateadd('year', split_part(${confirmed_severance_time}, ' ', 0), ${end_date_raw})
          else ${end_date_raw}
        end ;;
  }

  dimension: unenrollment_status {
    group_label: "Steps statuses"
    type: string
    sql:
    case
        when ${unenrollment_step__confirmed_date} is not null then 'Confirmed'
        else 'Not confirmed'
    end;;
  }

  dimension: offboarding_payments_status {
    group_label: "Steps statuses"
    type: string
    sql:
    case
        when ${offboarding_payments_step__confirmed_date} is not null then 'Confirmed'
        else 'Not confirmed'
    end;;
  }

  dimension: fees_and_adjustments_status {
    group_label: "Steps statuses"
    type: string
    sql:
    case
        when ${fee_and_adjustments_step__confirmed_date} is not null then 'Confirmed'
        else 'Not confirmed'
    end;;
  }

  dimension: off_cycle_status {
    group_label: "Steps statuses"
    type: string
    sql:
    case
        when ${off_cycle_step__confirmed_date} is not null then 'Confirmed'
        else 'Not confirmed'
    end;;
  }

  dimension: deposit_refund_status {
    group_label: "Steps statuses"
    type: string
    sql:
    case
      when ${deposit_refund_step__confirmed_date} is not null then 'Confirmed'
      else 'Not confirmed'
    end;;
  }

  dimension: is_final_invoice_confirmed {
    group_label: "Flags (Y/N)"
    type: yesno
    sql:
    case
      when ${fees_and_adjustments_status} = 'Confirmed' or ${off_cycle_status} = 'Confirmed' then true
      else false
    end ;;
  }

  dimension: is_aged_or_expired {

    type: yesno
    group_label: "HRX dimensions"
    sql: ${status} in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING') and (${active_step_documents_duration_business_days} > 10 or ${days_since_created} > 14) ;;
  }

  dimension: aged_or_expired_category {
    type: string
    group_label: "HRX dimensions"
    sql: case
            when ${status} in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING') and ${active_step_documents_duration_business_days} > 10 then 'Documents being processed longer than 10 b-days.'
            when ${status} in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING') and ${days_since_created} > 14 then 'Requested over 14 days ago.'
         end ;;
  }

  dimension: dynamic_timeframe_last_step_confirmed_at {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${last_step_confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${last_step_confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${last_step_confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${last_step_confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_ex_review_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${ex_review_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${ex_review_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${ex_review_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${ex_review_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_csm_review_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${csm_review_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${csm_review_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${csm_review_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${csm_review_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_legal_review_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${legal_review_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${legal_review_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${legal_review_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${legal_review_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_end_details_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${end_details_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${end_details_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${end_details_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${end_details_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_offboarding_payments_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${offboarding_payments_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${offboarding_payments_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${offboarding_payments_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${offboarding_payments_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_documents_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${documents_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${documents_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${documents_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${documents_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_unenrollment_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${unenrollment_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${unenrollment_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${unenrollment_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${unenrollment_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_off_cycle_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${off_cycle_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${off_cycle_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${off_cycle_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${off_cycle_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_fee_and_adjustments_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${fee_and_adjustments_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${fee_and_adjustments_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${fee_and_adjustments_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${fee_and_adjustments_step__confirmed_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_deposit_refund_confirmed {
    group_label: "Dynamic timeframes"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${deposit_refund_step__confirmed_date}
      when {% parameter timeframe_picker %} = 'Week' then ${deposit_refund_step__confirmed_week}
      when {% parameter timeframe_picker %} = 'Month' then ${deposit_refund_step__confirmed_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${deposit_refund_step__confirmed_quarter}
    end ;;
  }


# SLA flags

  dimension: is_termination_general_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is total termination duration SLA breached (10d)?"
    sql: case when ${type} = 'TERMINATION' and ${hours_from_request_to_unenrollment_confirmed} > 10 * 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which termination breached resolution SLA (10d)."
  }

  dimension: is_termination_ex_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is termination HRX processing time SLA breached (72h)?"
    sql: case when ${type} = 'TERMINATION' and ${employee_experience_processing_time_hours} > 72 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which termination breached HRX processing time SLA (72h)."
  }

  dimension: is_resignation_general_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is total resignation duration SLA breached (5d)?"
    sql: case when ${type} = 'RESIGNATION' and ${hours_from_request_to_unenrollment_confirmed} > 5 * 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which resignation breached resolution SLA (5d)."
  }

  dimension: is_resignation_ex_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is resignation HRX processing time SLA breached (48h)?"
    sql: case when ${type} = 'RESIGNATION' and ${employee_experience_processing_time_hours} > 48 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which resignation breached HRX processing time SLA (48h)."
  }

# SLA flags excluding weekends

  dimension: is_termination_ex_duration_excluding_weekends_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is termination HRX processing time (excluding weekends) SLA breached (72h)?"
    sql: case when ${type} = 'TERMINATION' and ${employee_experience_processing_time_business_hours} > 72 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which termination breached HRX processing time SLA (72h) - weekends excluded."
  }

  dimension: is_resignation_ex_duration_excluding_weekends_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is resignation HRX processing time (excluding weekends) SLA breached (48h)?"
    sql: case when ${type} = 'RESIGNATION' and ${employee_experience_processing_time_business_hours} > 48 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which resignation breached HRX processing time SLA (48h) - weekends excluded."
  }


##################
#--- MEASURES ---#
##################

  measure: count {
    type: count
    drill_fields: [detail*]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ offboarding_hrx_performance._link }}&sorts=eor_termination_flows.employee_experience_processing_time_business_hours+desc"}
    link: {label: "Deel actionable - HRX Daily Tasks - Aged / Expired"  url: "{{ offboarding_hrx_performance_aged._link }}&sorts=eor_termination_flows.days_since_created+desc"}
    link: {label: "Deel actionable - Payroll OPS - detailed list"  url: "{{ offboarding_payroll_ops._link }}&sorts=eor_termination_flows.end_date_date+asc"}
  }

  measure: count_resignations {
    type: count
    filters: [type: "RESIGNATION"]
    drill_fields: [detail*]
  }

  measure: count_terminations {
    type: count
    filters: [type: "TERMINATION"]
    drill_fields: [detail*]
  }

  measure: holidays_per_ea {
    type: max
    sql:
    case
        when ${eor_sow.holidays} is not null and ${eor_sow.is_last_amendment} = 'Yes' then ${eor_sow.holidays}
        when ${eor_sow.holidays} is null then ${eor_country_data.min_holiday}
    end;;
  }

  measure: avg_days_from_termination_requested_to_documents_confirmed {
    group_label: "Durations"
    type: average
    sql: ${days_time_from_created_to_documents_confirmed} ;;
  }

  measure: median_days_from_termination_requested_to_documents_confirmed {
    group_label: "Durations"
    type: median
    sql: ${days_time_from_created_to_documents_confirmed} ;;
  }

  measure: median_days_from_unenrollment_to_refund_sent_step {
    group_label: "Durations"
    description: "Median days from benefits unernollment to deposit refund sent to client"
    type: median
    sql: ${days_unenrollment_to_refund_sent} ;;
  }


# HRX SLA measures

  measure: count_termination_general_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count terminations with general SLA breached (10d)"
    sql: ${termination_id} ;;
    filters: [is_termination_general_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_termination_ex_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count terminations with HRX processing time SLA breached (72h)"
    sql: ${termination_id} ;;
    filters: [is_termination_ex_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_resignation_general_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count resignations with general SLA breached (5d)"
    sql: ${termination_id} ;;
    filters: [is_resignation_general_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_resignation_ex_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count resignations with HRX processing time SLA breached (48h)"
    sql: ${termination_id} ;;
    filters: [is_resignation_ex_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: pct_termination_general_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% terminations with general SLA breached (10d)"
    sql: ${count_termination_general_duration_sla_breached} / nullif(${count_terminations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of terminations with general SLA breached (10d)."
  }

  measure: pct_termination_ex_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% terminations with HRX processing time SLA breached (72h)"
    sql: ${count_termination_ex_duration_sla_breached} / nullif(${count_terminations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of terminations with HRX processing time SLA breached (72h)."
  }

  measure: pct_resignation_general_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% resignations with general SLA breached (5d)"
    sql: ${count_resignation_general_duration_sla_breached} / nullif(${count_resignations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of resignations with general SLA breached (5d)."
  }

  measure: pct_resignation_ex_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% resignations with HRX processing time SLA breached (48h)"
    sql: ${count_resignation_ex_duration_sla_breached} / nullif(${count_resignations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of resignations with HRX processing time SLA breached (48h)."
  }


#PROCESSING TIME MEASURES - GENERAL

  measure: avg_days_to_unenrollment_confirmed {
    type: average
    label: "Avg days to unenrollment is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: ${hours_from_request_to_unenrollment_confirmed} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed {
    type: number
    label: "Median days to unenrollment is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(${hours_from_request_to_unenrollment_confirmed} / 24) ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed_terminations {
    type: number
    label: "Median days to termination (unenrollment) is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${type} = 'TERMINATION' then ${hours_from_request_to_unenrollment_confirmed} end / 24) ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed_resignations {
    type: number
    label: "Median days to resignation (unenrollment) is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${type} = 'RESIGNATION' then ${hours_from_request_to_unenrollment_confirmed} end / 24) ;;
    drill_fields: [detail*]
  }

  measure: avg_employee_experience_processing_time_days {
    type: average
    label: "AVG days of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: ${employee_experience_processing_time_hours} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days {
    type: number
    label: "Median days of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(${employee_experience_processing_time_hours} / 24);;
    drill_fields: [detail*]
  }

  measure: avg_employee_experience_processing_time_business_days {
    type: average
    label: "Avg business days (excluding weekends) of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: ${employee_experience_processing_time_business_hours} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_business_days {
    type: number
    label: "Median business days (excluding weekends) of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(${employee_experience_processing_time_business_hours} / 24);;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days_terminations {
    type: number
    label: "Median days of termination (unenrollment) processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${type} = 'TERMINATION' then ${employee_experience_processing_time_hours} end / 24);;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days_resignations {
    type: number
    label: "Median days of resignation (unenrollment) processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${type} = 'RESIGNATION' then ${employee_experience_processing_time_hours} end / 24);;
    drill_fields: [detail*]
  }

  measure: avg_days_since_created {
    type: average
    label: "Avg days since termination requested till now"
    value_format_name: duration_days
    sql: ${days_since_created} ;;
    drill_fields: [detail*]
  }

  measure: avg_days_since_end_date {
    type: average
    label: "Avg days since end date till now"
    value_format_name: duration_days
    sql: ${days_since_end_date} ;;
    drill_fields: [detail*]
  }

  measure: avg_days_from_created_to_offcycle_or_fee_and_adjustment_confirmed {
    type: average
    label: "AVG Duration in days between offboarding requested and off cycle or fee and adjustment step confirmed."
    value_format_name: duration_days
    sql: ${days_from_created_to_offcycle_or_fee_and_adjustment_confirmed} ;;
    drill_fields: [detail*]
  }

  measure: avg_days_from_end_date_to_offcycle_or_fee_and_adjustment_confirmed {
    type: average
    label: "AVG Duration in days between end date and off cycle or fee and adjustment step confirmed."
    value_format_name: duration_days
    sql: ${days_from_end_date_to_offcycle_or_fee_and_adjustment_confirmed} ;;
    drill_fields: [detail*]
  }


#PROCESSING TIME MEASURES - STEPS

  measure: avg_hours_to_complete_step_ex_review {
    type: average
    label: "Avg hours to step HRX review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."EX_REVIEW_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_csm_review {
    type: average
    label: "Avg hours to step CSM review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."CSM_REVIEW_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_legal_review {
    type: average
    label: "Avg hours to step legal review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."LEGAL_REVIEW_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_end_details {
    type: average
    label: "Avg hours to step legal review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."END_DETAILS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_offboarding_payments {
    type: average
    label: "Avg hours to step offboarding payments is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."OFFBOARDING_PAYMENTS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_documents {
    type: average
    label: "Avg hours to step documents is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."DOCUMENTS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_unenrollment {
    type: average
    label: "Avg hours to step unenrollment is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."UNENROLLMENT_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_offcycle_invoice {
    type: average
    label: "Avg hours to step offcycle invoice is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."OFFCYCLE_INVOICE_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_fee_and_adjustments {
    type: average
    label: "Avg hours to step fee and adjustments is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."FEE_AND_ADJUSTMENTS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_deposit_refund {
    type: average
    label: "Avg hours to step deposit refund is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: ${TABLE}."DEPOSIT_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_days_offboarding_processing_time {
    type: average
    label: "Avg days of offboarding process - ongoing or completed"
    group_label: "Processing times - steps"
    value_format_name: duration_days
    sql: datediff(hour, ${created_time}, ${deposit_refund_step__confirmed_time}) / 24;;
    drill_fields: [detail*]
  }


##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Daily Tasks dashboard

  measure: offboarding_hrx_performance {
    drill_fields: [detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: offboarding_hrx_performance_aged {
    drill_fields: [detail*, days_since_created, aged_or_expired_category]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: offboarding_payroll_ops {
    drill_fields: [detail_payroll_ops*]
    hidden:yes
    sql: 1=1 ;;
  }


############
#---SETS---#
############

  set: detail {
    fields: [
      contract.admin_dash_link,
      offboarding_admin_link,
      eor_contracts_base.employee_legal_name,
      eor_contracts_base.employee_email,
      status,
      type,
      request_step__reason,
      request_step__additional_reason,
      country.country,
      organization.company_name,
      organization.csm,
      updated_time,
      hrx_actionable_step,
      request_step__confirmed_time,
      ex_review_step__confirmed_time,
      csm_review_step__confirmed_time,
      legal_review_step__confirmed_time,
      resignation_step__confirmed_time,
      documents_step__confirmed_time,
      offboarding_payments_step__confirmed_time,
      end_details_step__confirmed_time,
      unenrollment_step__confirmed_time,
      off_cycle_step__confirmed_time,
      fee_and_adjustments_step__confirmed_time,
      deposit_refund_step__confirmed_time,
      hours_from_request_to_unenrollment_confirmed,
      employee_experience_processing_time_business_hours
    ]
  }

  set: detail_payroll_ops {
    fields: [
      contract.admin_dash_link,
      offboarding_admin_link,
      eor_contracts_base.employee_legal_name,
      eor_contracts_base.employee_email,
      status,
      type,
      country.country,
      organization.company_name,
      organization.csm,
      final_invoice_type,
      end_date_date
    ]
  }

}
