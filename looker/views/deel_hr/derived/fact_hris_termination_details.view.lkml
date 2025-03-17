view: fact_hris_termination_details {

  derived_table: {
    sql:
        select
            termination_id,
            contract_id,
            termination_reason_id,
            hris_termination_responsibility_assignee as responsibility_assignee,
            hris_termination_executed_by as executed_by,
            hris_termination_agent_profile_id as agent_profile_id,
            hris_termination_icp_profile_id as icp_profile_id,
            termination_reason,
            termination_type as type,
            hris_termination_status as status,
            hris_termination_additional_details as additional_details,
            hris_termination_state as state,
            hris_termination_payroll_type as payroll_type,
            hris_termination_severance_state as severance_state,
            hris_termination_severance_type as severance_type,
            hris_termination_severance_time_unit as severance_time_unit,
            hris_termination_severance_currency as severance_currency,
            hris_termination_severance_amount as severance_amount,
            hris_termination_confirmed_vacation_days_used as confirmed_vacation_days_used,
            hris_termination_confirmed_vacation_days_to_be_paid_out as confirmed_vacation_days_to_be_paid_out,
            hris_termination_total_processing_minutes as total_processing_minutes,
            hris_termination_minutes_to_submit_termination_request as minutes_to_submit_termination_request,
            hris_termination_is_voluntary as is_voluntary,
            hris_is_auto_approved as is_auto_approved,
            hris_termination_confirmed_client_notification as confirmed_client_notification,
            hris_termination_is_termination_marked_open as is_termination_marked_open,
            hris_termination_is_vacation_days_confirmed_with_client as is_vacation_days_confirmed_with_client,
            hris_termination_is_severance_confirmed_with_icp as is_severance_confirmed_with_icp,
            hris_termination_is_end_date_confirmed_with_client as is_end_date_confirmed_with_client,
            hris_termination_last_date_of_work as last_date_of_work,
            termination_desired_end_date as desired_end_date,
            termination_created_at as created_at,
            termination_updated_at as updated_at,
            termination_end_date as effective_from,
            hris_termination_client_confirmed_at as client_confirmed_at,
            hris_termination_prm_confirmed_at as prm_confirmed_at,
            hris_confirmed_timeoff_unit as confirmed_timeoff_unit,
            hris_confirmed_timeoff_value_to_be_paid_out as confirmed_timeoff_value_to_be_paid_out

        from
        -- if dev -- dev_analytics.core.fact_contract_terminations
        -- if prod -- analytics.core.fact_contract_terminations
        where termination_id is not null
        ;;
  }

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

  dimension: additional_details {
    type: string
    sql: ${TABLE}."ADDITIONAL_DETAILS" ;;
  }

  dimension: agent_profile_id {
    type: number
    sql: ${TABLE}."AGENT_PROFILE_ID" ;;
  }

  dimension: icp_profile_id {
    type: number
    sql: ${TABLE}."ICP_PROFILE_ID" ;;
  }

  dimension: confirmed_client_notification {
    type: yesno
    sql: ${TABLE}."CONFIRMED_CLIENT_NOTIFICATION" ;;
  }

  dimension: confirmed_vacation_days_used {
    type: number
    sql: ${TABLE}."CONFIRMED_VACATION_DAYS_USED" ;;
  }

  dimension: confirmed_vacation_days_to_be_paid_out {
    type: number
    sql: ${TABLE}."CONFIRMED_VACATION_DAYS_TO_BE_PAID_OUT" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created_at {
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

  dimension_group: updated_at {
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

  dimension_group: effective_from {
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
    sql: ${TABLE}."EFFECTIVE_FROM" ;;
  }

  dimension: executed_by {
    type: number
    sql: ${TABLE}."EXECUTED_BY" ;;
  }

  dimension: is_voluntary {
    type: yesno
    sql: ${TABLE}."IS_VOLUNTARY" ;;
  }

  dimension_group: last_date_of_work {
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
    sql: ${TABLE}."LAST_DATE_OF_WORK" ;;
  }

  dimension: payroll_type {
    type: string
    sql: ${TABLE}."PAYROLL_TYPE" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: responsibility_assignee {
    type: number
    sql: ${TABLE}."RESPONSIBILITY_ASSIGNEE" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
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

  dimension: termination_reason_id {
    type: number
    sql: ${TABLE}."TERMINATION_REASON_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: total_processing_minutes {
    type: number
    sql: ${TABLE}."TOTAL_PROCESSING_MINUTES" ;;
  }

  dimension: is_vacation_days_confirmed_with_client {
    type: yesno
    sql: ${TABLE}."IS_VACATION_DAYS_CONFIRMED_WITH_CLIENT" ;;
  }

  dimension: is_severance_confirmed_with_icp {
    type: yesno
    sql: ${TABLE}."IS_SEVERANCE_CONFIRMED_WITH_ICP" ;;
  }

  dimension: is_termination_marked_open {
    type: yesno
    sql: ${TABLE}."IS_TERMINATION_MARKED_OPEN" ;;
  }

  dimension: is_auto_approved {
    description: "Represents the termination auto approved indicator"
    type: yesno
    sql: ${TABLE}.is_auto_approved ;;
  }

  dimension: is_end_date_confirmed_with_client {
    type: yesno
    sql: ${TABLE}."IS_END_DATE_CONFIRMED_WITH_CLIENT" ;;
  }

  dimension: dynamic_timeframe_created {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${created_at_date}
        when {% parameter timeframe_picker %} = 'Week' then ${created_at_week}
        when {% parameter timeframe_picker %} = 'Month' then ${created_at_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${created_at_quarter}
      end ;;
  }

  dimension: severance_currency {
    type: string
    sql: ${TABLE}."SEVERANCE_CURRENCY" ;;
  }

  dimension: severance_amount {
    type: number
    sql: ${TABLE}."SEVERANCE_AMOUNT" ;;
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}."TERMINATION_REASON" ;;
  }

  dimension: minutes_to_submit_termination_request {
    type: string
    sql: ${TABLE}."MINUTES_TO_SUBMIT_TERMINATION_REQUEST" ;;
  }

  dimension_group: client_confirmation_at {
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
    sql: ${TABLE}."CLIENT_CONFIRMED_AT";;
    description: "Date when client confirmed contract termination"
  }

  dimension_group: prm_confirmed_at {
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
    sql: ${TABLE}.prm_confirmed_at;;
    description: "Date when PRM move the termination to CONFRIMED state"
  }

  dimension: confirmed_timeoff_unit {
    type: string
    sql: ${TABLE}.confirmed_timeoff_unit;;
    description: "Time off unit (Days, Hours, Business Days, Calendar Days, Weeks) to be paid out"
  }

  dimension: confirmed_timeoff_value_to_be_paid_out {
    type: number
    sql: ${TABLE}.confirmed_timeoff_value_to_be_paid_out;;
    description: "Time off to be paid out in termination"
  }

##################
#--- MEASURES ---#
##################

  measure: count {
    type: count
    drill_fields: []
  }

  measure: average_total_processing_hours {
    type: average
    value_format: "0.0"
    sql:  ${total_processing_minutes}/60;;
  }

  measure: average_total_processing_days {
    type: average
    value_format: "0.0"
    sql:  ${total_processing_minutes}/60/24;;
  }

  measure: average_minutes_to_submit_termination_request {
    type: average
    value_format: "0"
    sql: ${minutes_to_submit_termination_request} ;;
  }

  measure: average_hours_to_submit_termination_request {
    type: average
    value_format: "0.0"
    sql: ${minutes_to_submit_termination_request}/60 ;;
  }
}
