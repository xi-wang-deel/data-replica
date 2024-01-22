include: "/looker/views/dbt_eor/base/dim_eor_contracts.view.lkml"
view: +dim_eor_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:15/01/24;;
## Updated date:15/01/24;;
## Description: This table extends dim_eor_contracts to add eor_termination_flows custom dimensions, measures and sets. ;;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      contract.admin_dash_link,
      offboarding_admin_link,
      eor_contracts_base.employee_legal_name,
      eor_contracts_base.employee_email,
      status,
      termination_type,
      termination_request_step__reason,
      termination_request_step__additional_reason,
      country.country,
      organization.company_name,
      organization.csm,
      termination_updated_at_time,
      termination_hrx_actionable_step,
      termination_request_step__confirmed_at_time,
      termination_ex_review_step__confirmed_at_time,
      termination_csm_review_step__confirmed_at_time,
      termination_legal_review_step__confirmed_at_time,
      termination_resignation_step__confirmed_at_time,
      termination_documents_step__confirmed_at_time,
      termination_offboarding_payments_step__confirmed_at_time,
      termination_end_details_step__confirmed_at_time,
      termination_unenrollment_step__confirmed_at_time,
      termination_off_cycle_step__confirmed_at_time,
      termination_fee_and_adjustments_step__confirmed_at_time,
      termination_deposit_refund_step__confirmed_at_time,
      termination_hours_from_request_to_unenrollment_confirmed,
      termination_employee_experience_processing_time_business_hours
    ]
  }

  set: detail_payroll_ops {
    fields: [
      contract.admin_dash_link,
      offboarding_admin_link,
      eor_contracts_base.employee_legal_name,
      eor_contracts_base.employee_email,
      status,
      termination_type,
      country.country,
      organization.company_name,
      organization.csm,
      termination_final_invoice_type,
      end_date_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: dynamic_timeframe_created {
    group_label: "Termination details"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${termination_created_at_date}
        when {% parameter timeframe_picker %} = 'Week' then ${termination_created_at_week}
        when {% parameter timeframe_picker %} = 'Month' then ${termination_created_at_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${termination_created_at_quarter}
      end ;;
  }

  dimension: dynamic_timeframe_ex_review_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_ex_review_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_ex_review_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_ex_review_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_ex_review_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_csm_review_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_csm_review_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_csm_review_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_csm_review_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_csm_review_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_legal_review_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_legal_review_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_legal_review_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_legal_review_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_legal_review_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_end_details_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_end_details_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_end_details_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_end_details_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_end_details_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_offboarding_payments_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_offboarding_payments_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_offboarding_payments_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_offboarding_payments_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_offboarding_payments_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_documents_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_documents_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_documents_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_documents_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_documents_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_unenrollment_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_unenrollment_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_unenrollment_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_unenrollment_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_unenrollment_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_off_cycle_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_off_cycle_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_off_cycle_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_off_cycle_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_off_cycle_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_fee_and_adjustments_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_fee_and_adjustments_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_fee_and_adjustments_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_fee_and_adjustments_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_fee_and_adjustments_step__confirmed_at_quarter}
    end ;;
  }

  dimension: dynamic_timeframe_deposit_refund_confirmed {
    group_label: "Termination details"
    type: string
    sql:
    case
      when {% parameter timeframe_picker %} = 'Date' then ${termination_deposit_refund_step__confirmed_at_date}
      when {% parameter timeframe_picker %} = 'Week' then ${termination_deposit_refund_step__confirmed_at_week}
      when {% parameter timeframe_picker %} = 'Month' then ${termination_deposit_refund_step__confirmed_at_month}
      when {% parameter timeframe_picker %} = 'Quarter' then ${termination_deposit_refund_step__confirmed_at_quarter}
    end ;;
  }

  dimension_group: unenrollment_to_refund_sent {
    group_label: "Termination details"
    type: duration
    description: "Time from benefits unenrollment to deposit refund sent to client"
    sql_start: ${termination_unenrollment_step__confirmed_at_time} ;;
    sql_end: ${termination_deposit_refund_step__sent_at_time} ;;
    intervals: [day, week]
  }

  dimension: offboarding_admin_link {
    group_label: "Termination details"
    type: string
    sql: 'https://admin.deel.network/eor/termination_v3/'||${termination_termination_id} ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    group_label: "Termination details"
    type: count
    drill_fields: [detail*]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ offboarding_hrx_performance._link }}&sorts=eor_termination_flows.employee_experience_processing_time_business_hours+desc"}
    link: {label: "Deel actionable - HRX Daily Tasks - Aged / Expired"  url: "{{ offboarding_hrx_performance_aged._link }}&sorts=eor_termination_flows.days_since_created+desc"}
    link: {label: "Deel actionable - Payroll OPS - detailed list"  url: "{{ offboarding_payroll_ops._link }}&sorts=eor_termination_flows.end_date_date+asc"}
  }

  measure: count_resignations {
    group_label: "Termination details"
    type: count
    filters: [termination_type: "RESIGNATION"]
    drill_fields: [detail*]
  }

  measure: count_terminations {
    group_label: "Termination details"
    type: count
    filters: [termination_type: "TERMINATION"]
    drill_fields: [detail*]
  }

  measure: holidays_per_ea {
    group_label: "Termination details"
    type: max
    sql:
    case
        when ${eor_sow.holidays} is not null and ${eor_sow.is_last_amendment} = 'Yes' then ${eor_sow.holidays}
        when ${eor_sow.holidays} is null then ${eor_country_data.min_holiday}
    end;;
  }

  measure: avg_days_from_termination_requested_to_documents_confirmed {
    group_label: "Termination details"
    hidden: yes
    type: average
    sql: ${days_termination_time_from_created_to_documents_confirmed} ;;
  }

  measure: median_days_from_unenrollment_to_refund_sent_step {
    group_label: "Termination details"
    description: "Median days from benefits unernollment to deposit refund sent to client"
    type: median
    sql: ${days_unenrollment_to_refund_sent} ;;
  }


# HRX SLA measures

  measure: count_termination_general_duration_sla_breached {
    type: count_distinct
    hidden: yes
    group_label: "Termination details"
    label: "Count terminations with general SLA breached (10d)"
    sql: ${termination_termination_id} ;;
    filters: [termination_is_termination_general_duration_sla_breached: "Yes"] ## Pending field to be recreated in dbt
    drill_fields: [detail*]
  }

  measure: count_termination_ex_duration_sla_breached {
    type: count_distinct
    hidden: yes
    group_label: "Termination details"
    label: "Count terminations with HRX processing time SLA breached (72h)"
    sql: ${termination_termination_id} ;;
    filters: [termination_is_termination_ex_duration_sla_breached: "Yes"] ## Pending field to be recreated in dbt
    drill_fields: [detail*]
  }

  measure: count_resignation_general_duration_sla_breached {
    type: count_distinct
    hidden: yes
    group_label: "Termination details"
    label: "Count resignations with general SLA breached (5d)"
    sql: ${termination_termination_id} ;;
    filters: [termination_is_resignation_general_duration_sla_breached: "Yes"] ## Pending field to be recreated in dbt
    drill_fields: [detail*]
  }

  measure: count_resignation_ex_duration_sla_breached {
    type: count_distinct
    hidden: yes
    group_label: "Termination details"
    label: "Count resignations with HRX processing time SLA breached (48h)"
    sql: ${termination_termination_id} ;;
    filters: [termination_is_resignation_ex_duration_sla_breached: "Yes"] ## Pending field to be recreated in dbt
    drill_fields: [detail*]
  }

  measure: pct_termination_general_duration_sla_breached {
    type: number
    group_label: "Termination details"
    label: "% terminations with general SLA breached (10d)"
    sql: ${count_termination_general_duration_sla_breached} / nullif(${count_terminations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of terminations with general SLA breached (10d)."
  }

  measure: pct_termination_ex_duration_sla_breached {
    type: number
    group_label: "Termination details"
    label: "% terminations with HRX processing time SLA breached (72h)"
    sql: ${count_termination_ex_duration_sla_breached} / nullif(${count_terminations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of terminations with HRX processing time SLA breached (72h)."
  }

  measure: pct_resignation_general_duration_sla_breached {
    type: number
    group_label: "Termination details"
    label: "% resignations with general SLA breached (5d)"
    sql: ${count_resignation_general_duration_sla_breached} / nullif(${count_resignations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of resignations with general SLA breached (5d)."
  }

  measure: pct_resignation_ex_duration_sla_breached {
    type: number
    group_label: "Termination details"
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
    group_label: "Termination details"
    value_format_name: duration_days
    sql: ${termination_hours_from_request_to_unenrollment_confirmed} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed {
    type: number
    label: "Median days to unenrollment is completed."
    group_label: "Termination details"
    value_format_name: duration_days
    sql: median(${termination_hours_from_request_to_unenrollment_confirmed} / 24) ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed_terminations {
    type: number
    label: "Median days to termination (unenrollment) is completed."
    group_label: "Termination details"
    value_format_name: duration_days
    sql: median(case when ${termination_type} = 'TERMINATION' then ${termination_hours_from_request_to_unenrollment_confirmed} end / 24) ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed_resignations {
    type: number
    label: "Median days to resignation (unenrollment) is completed."
    group_label: "Termination details"
    value_format_name: duration_days
    sql: median(case when ${termination_type} = 'RESIGNATION' then ${termination_hours_from_request_to_unenrollment_confirmed} end / 24) ;;
    drill_fields: [detail*]
  }

  measure: avg_employee_experience_processing_time_days {
    type: average
    label: "AVG days of offboarding processing by HRX team"
    group_label: "Termination details"
    value_format_name: duration_days
    sql: ${termination_employee_experience_processing_time_hours} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days {
    type: number
    label: "Median days of offboarding processing by HRX team"
    group_label: "Termination details"
    value_format_name: duration_days
    sql: median(${termination_employee_experience_processing_time_hours} / 24);;
    drill_fields: [detail*]
  }

  measure: avg_employee_experience_processing_time_business_days {
    type: average
    label: "Avg business days (excluding weekends) of offboarding processing by HRX team"
    group_label: "Termination details"
    value_format_name: duration_days
    sql: ${termination_employee_experience_processing_time_hours} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days_terminations {
    type: number
    label: "Median days of termination (unenrollment) processing by HRX team"
    group_label: "Termination details"
    value_format_name: duration_days
    sql: median(case when ${termination_type} = 'TERMINATION' then ${termination_employee_experience_processing_time_hours} end / 24);;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days_resignations {
    type: number
    label: "Median days of resignation (unenrollment) processing by HRX team"
    group_label: "Termination details"
    value_format_name: duration_days
    sql: median(case when ${termination_type} = 'RESIGNATION' then ${termination_employee_experience_processing_time_hours} end / 24);;
    drill_fields: [detail*]
  }


#PROCESSING TIME MEASURES - STEPS

  measure: avg_hours_to_complete_step_ex_review {
    type: average
    label: "Avg hours to step HRX review is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_EX_REVIEW_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_csm_review {
    type: average
    label: "Avg hours to step CSM review is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_CSM_REVIEW_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_legal_review {
    type: average
    label: "Avg hours to step legal review is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_LEGAL_REVIEW_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_end_details {
    type: average
    label: "Avg hours to step legal review is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_END_DETAILS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_offboarding_payments {
    type: average
    label: "Avg hours to step offboarding payments is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_OFFBOARDING_PAYMENTS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_documents {
    type: average
    label: "Avg hours to step documents is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_DOCUMENTS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_unenrollment {
    type: average
    label: "Avg hours to step unenrollment is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_UNENROLLMENT_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_offcycle_invoice {
    type: average
    label: "Avg hours to step offcycle invoice is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_OFFCYCLE_INVOICE_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_fee_and_adjustments {
    type: average
    label: "Avg hours to step fee and adjustments is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_FEE_AND_ADJUSTMENTS_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_deposit_refund {
    type: average
    label: "Avg hours to step deposit refund is completed"
    group_label: "Termination details"
    value_format_name: duration_hours
    sql: ${TABLE}."TERMINATION_DEPOSIT_HOURS_TO_CONFIRMED" ;;
    drill_fields: [detail*]
  }

  measure: avg_days_offboarding_processing_time {
    type: average
    label: "Avg days of offboarding process - ongoing or completed"
    group_label: "Termination details"
    value_format_name: duration_days
    sql: datediff(hour, ${created_at_time}, ${termination_deposit_refund_step__confirmed_at_time}) / 24;;
    drill_fields: [detail*]
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

  measure: offboarding_hrx_performance {
    drill_fields: [detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: offboarding_hrx_performance_aged {
    drill_fields: [detail*, termination_days_since_created, termination_aged_or_expired_category] ## Pending field to be recreated in dbt
    hidden:yes
    sql: 1=1 ;;
  }

  measure: offboarding_payroll_ops {
    drill_fields: [detail_payroll_ops*]
    hidden:yes
    sql: 1=1 ;;
  }

#}

}
