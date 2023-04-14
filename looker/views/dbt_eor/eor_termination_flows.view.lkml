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
    type: string
    sql: ${TABLE}."CSM_REVIEW_STEP__STATUS" ;;
  }

  dimension: current_statuses_array {
    type: string
    sql: ${TABLE}."CURRENT_STATUSES_ARRAY"::text ;;
  }

  dimension_group: deposit_refund_step__confirmed {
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

  dimension: deposit_refund_step__status {
    type: string
    sql: ${TABLE}."DEPOSIT_REFUND_STEP__STATUS" ;;
  }

  dimension_group: desired_end {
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
    type: string
    sql: ${TABLE}."DOCUMENTS_STEP__STATUS" ;;
  }

  dimension_group: end_date {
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

  dimension: is_migrated {
    type: yesno
    sql: ${TABLE}."IS_MIGRATED" ;;
  }

  dimension: is_sensitive {
    type: yesno
    sql: ${TABLE}."IS_SENSITIVE" ;;
  }

  dimension: legal_fee_amount {
    type: number
    sql: ${TABLE}."LEGAL_FEE_AMOUNT" ;;
  }

  dimension: legal_fee_state {
    type: string
    sql: ${TABLE}."LEGAL_FEE_STATE" ;;
  }

  dimension_group: legal_review_step__confirmed {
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
    type: string
    sql: ${TABLE}."LEGAL_REVIEW_STEP__STATUS" ;;
  }

  dimension_group: off_cycle_step__confirmed {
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

#########################
#---CUSTOM DIMENSIONS---#
#########################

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

  dimension: dynamic_timeframe_created {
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
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${updated_date}
        when {% parameter timeframe_picker %} = 'Week' then ${updated_week}
        when {% parameter timeframe_picker %} = 'Month' then ${updated_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${updated_quarter}
      end ;;
  }

  dimension: is_employee_notified_by_client{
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
    type: string
    sql:
    case
        when ${unenrollment_step__confirmed_date} is not null then 'Confirmed'
        when ${unenrollment_step__confirmed_date} is null then 'Not confirmed'
    end;;
  }

  dimension: fees_and_adjustments_or_offcycle_invoice_status{
    type: string
    sql:
    case
        when ${final_invoice_type} = 'PAYROLL' and ${fee_and_adjustments_step__confirmed_date} is not null then 'Confirmed'
        when ${final_invoice_type} = 'PAYROLL' and ${fee_and_adjustments_step__confirmed_date} is null then 'Not confirmed'
        when ${final_invoice_type} = 'OFFCYCLE' and ${fee_and_adjustments_step__confirmed_date} is not null then 'Confirmed'
        when ${final_invoice_type} = 'OFFCYCLE' and ${fee_and_adjustments_step__confirmed_date} is null then 'Not confirmed'
    end;;
  }

  dimension: hrx_actionable_step {
    type: string
    sql:
    case
        when ${current_statuses_array}::text ilike '%Awaiting Ex Assignee%' then 'AWAITING_EX_REVIEW'
        when ${current_statuses_array}::text ilike '%Documents%' and ${documents_step__status} = 'AWAITING_EMPLOYEE_SIGN' then 'AWAITING_EMPLOYEE_SIGNATURE'
        when ${current_statuses_array}::text ilike '%Documents%' and ${documents_step__status} = 'EMPLOYEE_SIGNED' then 'CONFIRMED_EMPLOYEE_SIGNED'
        when ${current_statuses_array}::text ilike '%Documents%' and ${documents_step__is_employee_informed} = false then 'AWAITING_CLIENT_EMPLOYEE_NOTIFICATION'
        when ${current_statuses_array}::text ilike '%Documents%' then 'AWAITING_TERMINATION_DOCS_CONFIRMATION'
        when ${current_statuses_array}::text ilike '%Offboarding Payments%' then 'AWAITING_OFFBOARDING_PAYMENTS_CONFIRMATION'
        when ${current_statuses_array}::text ilike '%End Details%' then 'AWAITING_END_DETAILS_CONFIRMATION'
        when ${current_statuses_array}::text ilike '%Unenrollment%' then 'AWAITING_UNENROLLMENT_CONFIRMATION'
    end ;;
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
      days_since_last_termination_update
    ]
  }


##################
#--- MEASURES ---#
##################

  measure: count {
    type: count
    drill_fields: [detail*]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ offboarding_hrx_performance._link }}&sorts=eor_termination_flows.days_since_last_termination_update+desc"}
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

##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Daily Tasks dashboard

  measure: offboarding_hrx_performance {
    drill_fields: [detail*]
    hidden:yes
    sql: 1=1 ;;
  }

}
