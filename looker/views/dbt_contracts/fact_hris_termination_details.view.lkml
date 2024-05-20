view: fact_hris_termination_details {

  derived_table: {
    sql:
        select *
        from
        -- if dev -- dev_analytics.dbt_contracts.fact_contract_terminations
        -- if prod -- analytics.dbt_contracts.fact_contract_terminations

        where hris_termination_id is not null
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
    sql: ${TABLE}."HRIS_TERMINATION_ADDITIONAL_DETAILS" ;;
  }

  dimension: agent_profile_id {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_AGENT_PROFILE_ID" ;;
  }

  dimension: icp_profile_id {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_ICP_PROFILE_ID" ;;
  }

  dimension: confirmed_client_notification {
    type: yesno
    sql: ${TABLE}."HRIS_TERMINATION_CONFIRMED_CLIENT_NOTIFICATION" ;;
  }

  dimension: confirmed_vacation_days_used {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_CONFIRMED_VACATION_DAYS_USED" ;;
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
    sql: ${TABLE}."TERMINATION_CREATED_AT" ;;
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
    sql: ${TABLE}."HRIS_TERMINATION_DESIRED_END_DATE" ;;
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
    sql: ${TABLE}."HRIS_TERMINATION_EFFECTIVE_FROM" ;;
  }

  dimension: executed_by {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_EXECUTED_BY" ;;
  }

  dimension: is_voluntary {
    type: yesno
    sql: ${TABLE}."HRIS_TERMINATION_IS_VOLUNTARY" ;;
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
    sql: ${TABLE}."HRIS_TERMINATION_LAST_DATE_OF_WORK" ;;
  }

  dimension: payroll_type {
    type: string
    sql: ${TABLE}."HRIS_TERMINATION_PAYROLL_TYPE" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_PROFILE_ID" ;;
  }

  dimension: responsibility_assignee {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_RESPONSIBILITY_ASSIGNEE" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."HRIS_TERMINATION_STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."HRIS_TERMINATION_STATUS" ;;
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
    sql: ${TABLE}."TERMINATION_TYPE" ;;
  }

  dimension: total_processing_minutes {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_TOTAL_PROCESSING_MINUTES" ;;
  }

  dimension: is_vacation_days_confirmed_with_client {
    type: yesno
    sql: ${TABLE}."HRIS_TERMINATION_IS_VACATION_DAYS_CONFIRMED_WITH_CLIENT" ;;
  }

  dimension: is_severance_confirmed_with_icp {
    type: yesno
    sql: ${TABLE}."HRIS_TERMINATION_IS_SEVERANCE_CONFIRMED_WITH_ICP" ;;
  }

  dimension: is_termination_marked_open {
    type: yesno
    sql: ${TABLE}."HRIS_TERMINATION_IS_TERMINATION_MARKED_OPEN" ;;
  }

  dimension: is_end_date_confirmed_with_client {
    type: yesno
    sql: ${TABLE}."HRIS_TERMINATION_IS_END_DATE_CONFIRMED_WITH_CLIENT" ;;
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
    sql: ${TABLE}."HRIS_TERMINATION_SEVERANCE_CURRENCY" ;;
  }

  dimension: severance_amount {
    type: number
    sql: ${TABLE}."HRIS_TERMINATION_SEVERANCE_AMOUNT" ;;
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}."TERMINATION_REASON" ;;
  }

  dimension: minutes_to_submit_termination_request {
    type: string
    sql: ${TABLE}."HRIS_TERMINATION_MINUTES_TO_SUBMIT_TERMINATION_REQUEST" ;;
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
    sql: ${TABLE}."HRIS_TERMINATION_CLIENT_CONFIRMED_AT";;
    description: "Date when client confirmed contract termination"
  }

  dimension_group: prm_confirmation_at {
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
    sql: ${TABLE}."HRIS_TERMINATION_PRM_CONFIRMED_AT";;
    description: "Date when prm confirmed contract termination"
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
