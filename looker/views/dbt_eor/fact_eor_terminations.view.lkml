view: fact_eor_terminations {
  sql_table_name: "DBT_EOR"."FACT_EOR_TERMINATIONS"
    ;;

  dimension_group: client_desired_end {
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
    sql: CAST(${TABLE}."CLIENT_DESIRED_END_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: ex_assignee_id {
    type: number
    sql: ${TABLE}."EX_ASSIGNEE_ID" ;;
  }

  dimension: final_invoice_type {
    type: string
    sql: ${TABLE}."FINAL_INVOICE_TYPE" ;;
  }

  dimension: legal_fee_amount {
    type: number
    sql: ${TABLE}."LEGAL_FEE_AMOUNT" ;;
  }

  dimension: legal_fee_state {
    type: string
    sql: ${TABLE}."LEGAL_FEE_STATE" ;;
  }

  dimension: pto_amount {
    type: number
    sql: ${TABLE}."PTO_AMOUNT" ;;
  }

  dimension: pto_state {
    type: string
    sql: ${TABLE}."PTO_STATE" ;;
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}."REQUESTER_ID" ;;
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

  dimension: tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: termination_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."TERMINATION_ID" ;;
  }

  dimension: termination_type {
    type: string
    sql: case
            when ${TABLE}."TERMINATION_TYPE" = 'NORMAL' then 'TERMINATION'
            else ${TABLE}."TERMINATION_TYPE"
         end;;
  }

  dimension: ex_assignee_email {
    type: string
    sql: ${TABLE}."EX_ASSIGNEE_EMAIL" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: offboarding_admin_link {
    type: string
    sql: 'https://admin.deel.network/eor/termination/'||${termination_id} ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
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
      termination_type,
      eor_termination_steps.step_0_request_data_reason,
      country.country,
      organization.company_name,
      organization.csm,
      updated_time,
      eor_termination_steps.step_0_request_data_reasondetail
    ]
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
    description: "Days since offboarding was requested."
    value_format_name: duration_days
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
          when ${eor_termination_steps.Confirmed_severance_time} ilike '%day%' then dateadd('day', split_part(${eor_termination_steps.Confirmed_severance_time}, ' ', 0), ${end_date_raw})
          when ${eor_termination_steps.Confirmed_severance_time} ilike '%week%' then dateadd('week', split_part(${eor_termination_steps.Confirmed_severance_time}, ' ', 0), ${end_date_raw})
          when ${eor_termination_steps.Confirmed_severance_time} ilike '%month%' then dateadd('month', split_part(${eor_termination_steps.Confirmed_severance_time}, ' ', 0), ${end_date_raw})
          when ${eor_termination_steps.Confirmed_severance_time} ilike '%year%' then dateadd('year', split_part(${eor_termination_steps.Confirmed_severance_time}, ' ', 0), ${end_date_raw})
          else ${end_date_raw}
        end ;;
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

  # dimension: days_between_end_date_and_deposit_refund {
  #   type: number
  #   label: "Days between end date and deposit refund"
  #   sql: iff(${end_date_date} < ${eor_termination_steps.step_11_deposit_refund_confirmed_time}, datediff('hour', ${end_date_date}, ${eor_termination_steps.step_11_deposit_refund_confirmed_time}) / 24, null) ;;
  # }


  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_resignations {
    type: count
    filters: [termination_type: "RESIGNATION"]
    drill_fields: [detail*]
  }

  measure: count_terminations {
    type: count
    filters: [termination_type: "TERMINATION"]
    drill_fields: [detail*]
  }

  # measure: avg_days_since_last_termination_update {
  #   type: average
  #   label: "Avg days since the last offboarding update"
  #   value_format_name: duration_days
  #   sql: ${days_since_last_termination_update} ;;
  #   drill_fields: [detail*]
  # }

  # measure: avg_days_since_termination_created {
  #   type: average
  #   label: "AVG days since offboarding created"
  #   value_format_name: duration_days
  #   sql: ${days_since_created} ;;
  #   drill_fields: [detail*]
  # }

  # measure: avg_days_between_end_date_and_deposit_refund {
  #   type: average
  #   label: "AVG Days between end date and deposit refund"
  #   value_format_name: duration_days
  #   sql: ${days_between_end_date_and_deposit_refund} ;;
  #   drill_fields: [detail*]
  # }
}
