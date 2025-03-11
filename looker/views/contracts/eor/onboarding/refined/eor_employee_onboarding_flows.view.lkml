include: "/looker/views/contracts/eor/base/dim_eor_contracts.view.lkml"
view: +dim_eor_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:19/02/24;;
## Updated date:19/02/24;;
## Description: This table extends dim_eor_contracts to add eor_employee_onboarding_flows custom dimensions, measures and sets. ;;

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
      onboarding_employee_manager_link,
      onboarding_onboarding_id,
      country.country,
      eor_contracts_base.employee_legal_name,
      eor.eor_name,
      eor_contracts_base.start_date,
      eor_contracts_base.actual_start_date,
      organization.organization_id,
      organization.company_name,
      organization.csm_email,
      organization.account_owner,
      organization.account_owner_email,
      eor_contracts_base.cancellation_reason,
      eor_contracts_base.cancellation_message,
      onboarding_cancellation_actioner_type,
      onboarding_cancellation_actioner_email,
      onboarding_created_at_time,
      onboarding_deel_countersigned_ea_timestamp_time,
      onboarding_onboarding_duration_days,
      onboarding_current_step,
      onboarding_is_completed,
      onboarding_awaiting_countersign_affiliate_status,
      onboarding_awaiting_countersign_bank_details_status,
      onboarding_awaiting_countersign_deposit_status,
      onboarding_onboarding_compliance_docs_status,
      onboarding_onboarding_ea_additional_details_status,
      onboarding_onboarding_work_eligibility_status,
      onboarding_onboarding_payroll_and_compliance_details_status,
      onboarding_onboarding_ea_signing_status,
      onboarding_onboarding_ea_general_status
    ]
  }

  set: detail_active {
    fields: [
      contract.admin_dash_link,
      onboarding_employee_manager_link,
      onboarding_onboarding_id,
      country.country,
      eor_contracts_base.employee_legal_name,
      eor.eor_name,
      eor_contracts_base.actual_start_date,
      onboarding_current_step,
      onboarding_is_completed,
      onboarding_active_compliance_docs_status,
      onboarding_active_employment_info_update_status,
      onboarding_active_payroll_info_update_status,
      onboarding_active_missing_onboarding_data_status,
      onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension_group: duration_addition_details_approved_to_ea_sent {
    group_label: "Onboarding Durations"
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${onboarding_ex_approved_additonal_info_timestamp_time} ;;
    sql_end: ${onboarding_ex_sent_ea_timestamp_first_attempt_time} ;;
    description: "Time between HRX approving the employees additional details and sending the EA to the employee"
  }

  dimension: duration_hour_additional_info_submitted_to_approved {
    group_label: "Onboarding Durations"
    type: number
    sql: datediff(minute, ${onboarding_employee_provided_additional_info_timestamp_first_attempt_time}, ${onboarding_ex_approved_additonal_info_timestamp_time}) / 60 ;;
    value_format_name: duration_hours
  }

  dimension: is_duration_above_x_days {
    type: yesno
    hidden: yes
    sql: case when ${onboarding_onboarding_duration_days} > (coalesce(${eor_country_start_date_buffer}, 9) + 1) then true else false end;; #take start date buffer but if it is null, then take 9 days
  }

  dimension: dynamic_timeframe_deel_countersigned_ea {
    type: string
    group_label: "Contract Milestones"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${onboarding_deel_countersigned_ea_timestamp_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${onboarding_deel_countersigned_ea_timestamp_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${onboarding_deel_countersigned_ea_timestamp_month})
    END ;;
  }

  dimension: dynamic_timeframe_created {
    type: string
    group_label: "Contract Milestones"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${onboarding_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${onboarding_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${onboarding_created_at_month})
    END ;;
  }

  dimension: dynamic_timeframe_updated {
    type: string
    group_label: "Created/Updated Timestamps"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${onboarding_updated_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${onboarding_updated_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${onboarding_updated_at_month})
    END ;;
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_additional_info_last_attempt+desc"}
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
    link: {label: "On-hold - work eligibility - detailed list"  url: "{{ since_since_work_eligibility_put_onhold_details._link }}&sorts=eor_employee_onboarding_flows.work_eligibility_data_onhold_eta_resume_date+asc"}
    link: {label: "Paused - EA signing - detailed list"  url: "{{ since_ea_signing_paused_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_ea_signing_paused+desc"}
  }

  measure: count_countersigned {
    group_label: "Contract Counts"
    type: count
    filters: [onboarding_is_ea_countersigned: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_post_active_actionable {
    type: count
    group_label: "Onboarding Counts and %"
    filters: [onboarding_is_active_actionable_by_deel: "Yes"]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ active_since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.active_duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
  }

  measure: count_onboardings_above_x_days {
    type: count
    group_label: "Onboarding Counts and %"
    label: "Count onboardings completed exceeding 10d"
    filters: [is_duration_above_x_days: "Yes", onboarding_is_ea_countersigned: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_onboardings_with_delayed_start_date {
    type: count
    group_label: "Onboarding Counts and %"
    label: "Count onboardings with delayed start date"
    filters: [eor_sow.is_start_date_delayed_without_amendment: "Yes", onboarding_is_ea_countersigned: "Yes"]
    drill_fields: [detail*]
  }

  measure: median_onboaring_duration_days {
    type: number
    label: "Median onboarding duration [days]."
    group_label: "Onboarding Durations"
    sql: median(${onboarding_onboarding_duration_days}) ;;
    value_format_name: duration_days
    drill_fields: [detail*]
    description: "Median duration of employee onboarding in days. Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  measure: avg_onboaring_duration_days {
    type: average
    label: "AVG onboarding duration [days]."
    group_label: "Onboarding Durations"
    sql: ${onboarding_onboarding_duration_days} ;;
    value_format_name: duration_days
    drill_fields: [detail*]
    description: "AVG duration of employee onboarding in days. Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  measure: p95_onboaring_duration_days {
    type: percentile
    percentile: 95
    label: "P95 onboarding duration [days]."
    group_label: "Onboarding Durations"
    sql: ${onboarding_onboarding_duration_days} ;;
    value_format_name: duration_days
    drill_fields: [detail*]
    description: "P95 duration of employee onboarding in days. Calculated as a difference between SOW signed date and EA countersigned by Deel. Only for completed onboardings."
  }

  measure: pct_onboaring_duration_above_x_days {
    type: number
    group_label: "Onboarding Counts and %"
    label: "% onboarded in above 10 days"
    sql: ${count_onboardings_above_x_days} / nullif(${count_countersigned}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percantage of onboardings with countersigned EA that were processed above stard date buffer + 1 days in total."
  }

  measure: pct_onboaring_with_delayed_start_date {
    type: number
    group_label: "Onboarding Counts and %"
    label: "% onboarded with delayed start date"
    sql: ${count_onboardings_with_delayed_start_date} / nullif(${count_countersigned}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percantage of onboardings with delayed start date that wasn't requested by a client via amnedment."
  }


  # How much time onboarding waits on current status?

  # Actionable by Deel


  measure: avg_hours_since_employee_provided_additional_info_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_hours_since_employee_provided_additional_info_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided additional info and current timestamp."
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: avg_hours_since_employee_provided_employee_provided_compliance_docs_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_hours_since_employee_provided_compliance_docs_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided compliance docs and current timestamp."
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: avg_hours_since_employee_provided_employee_provided_payroll_compliance_details_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_hours_since_employee_provided_payroll_compliance_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided payroll compliance details and current timestamp."
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: avg_hours_since_employee_provided_employee_provided_work_eligibility_details_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_hours_since_employee_provided_work_eligibility_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between employee provided work eligibility details and current timestamp."
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: avg_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_hours_since_awaiting_to_send_employee_agreement_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between EA is ready to be sent and current timestamp."
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_additional_info_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in business hours (excluding weekends) between employee provided additional info and current timestamp."
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_employee_provided_compliance_docs_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between employee provided compliance docs and current timestamp."
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_employee_provided_payroll_compliance_details_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between employee provided payroll compliance details and current timestamp."
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: avg_business_hours_since_employee_provided_employee_provided_work_eligibility_details_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between employee provided work eligibility details and current timestamp."
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: avg_business_hours_since_awaiting_to_send_employee_agreement_last_attempt {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  between EA is ready to be sent and current timestamp."
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }

  measure: avg_business_hours_since_since_oldest_event_actionable_by_deel {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_duration_business_hours_since_oldest_event_actionable_by_deel}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends)  since oldest event actionable by Deel."
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
  }

  measure: avg_active_business_hours_since_since_oldest_event_actionable_by_deel {
    type: average
    group_label: "Onboarding Durations - Deel Actionable"
    sql: ${onboarding_active_duration_business_hours_since_oldest_event_actionable_by_deel}  ;;
    value_format_name: duration_hours
    description: "AVG duration in  business hours (excluding weekends) since oldest event actionable by Deel - for post active tasks."
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ active_since_oldest_event_actionable_by_deel_details._link }}&sorts=eor_employee_onboarding_flows.active_duration_business_hours_since_oldest_event_actionable_by_deel+desc"}
  }

  # Actionable by Deel - Count SLA at risk

  measure: count_sla_at_risk_duration_hours_since_employee_provided_additional_info {
    type: count
    group_label: "SLA as risk"
    filters: [onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_employee_provided_compliance_docs {
    type: count
    group_label: "SLA as risk"
    filters: [onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_employee_provided_payroll_compliance_details {
    type: count
    group_label: "SLA as risk"
    filters: [onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_employee_provided_work_eligibility_details {
    type: count
    group_label: "SLA as risk"
    filters: [onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: count_sla_at_risk_duration_hours_since_awaiting_to_send_employee_agreement {
    type: count
    group_label: "SLA as risk"
    filters: [onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt: ">=16 and <24"]
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }


  # Actionable by Deel -Count SLAs missed

  measure: count_sla_missed_duration_hours_since_employee_provided_additional_info {
    type: count
    group_label: "SLA missed"
    filters: [onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt: ">=24"]
    link: {label: "Deel actionable - review additional info - detailed list"  url: "{{ since_employee_provided_additional_info_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_additional_info_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_employee_provided_compliance_docs {
    type: count
    group_label: "SLA missed"
    filters: [onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt: ">=24"]
    link: {label: "Deel actionable - review compliance docs - detailed list"  url: "{{ since_employee_provided_compliance_docs_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_compliance_docs_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_employee_provided_payroll_compliance_details {
    type: count
    group_label: "SLA missed"
    filters: [onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt: ">=24"]
    link: {label: "Deel actionable - review payroll & compliance - detailed list"  url: "{{ since_employee_provided_payroll_compliance_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_employee_provided_work_eligibility_details {
    type: count
    group_label: "SLA missed"
    filters: [onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt: ">=24"]
    link: {label: "Deel actionable - review work eligibility - detailed list"  url: "{{ since_employee_provided_work_eligibility_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt+desc"}
  }

  measure: count_sla_missed_duration_hours_since_awaiting_to_send_employee_agreement {
    type: count
    group_label: "SLA missed"
    filters: [onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt: ">=24"]
    link: {label: "Deel actionable - send EA - detailed list"  url: "{{ since_awaiting_to_send_employee_agreement_details._link }}&sorts=eor_employee_onboarding_flows.duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt+desc"}
  }


  #Actionable by employee

  measure: avg_hours_since_welcome_email_sent {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_welcome_email_sent}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_welcome_email_sent]
    description: "AVG duration in hours between welcome email sent and current timestamp."
  }

  measure: avg_hours_since_ex_sent_ea_last_attempt {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_ex_sent_ea_last_attempt}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_ex_sent_ea_last_attempt]
    description: "AVG duration in hours between EA sent and current timestamp."
  }

  measure: avg_hours_since_awaiting_additional_info_submit {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_awaiting_additional_info_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_awaiting_additional_info_submit]
    description: "AVG duration in hours between awaiting additional info submit and current timestamp."
  }

  measure: avg_hours_since_awaiting_compliance_docs_submit {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_awaiting_compliance_docs_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_awaiting_compliance_docs_submit]
    description: "AVG duration in hours between awaiting compliance docs submit and current timestamp."
  }

  measure: avg_hours_since_awaiting_payroll_and_compliance_details_submit{
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_awaiting_payroll_and_compliance_details_submit]
    description: "AVG duration in hours between awaiting payroll compliance details submit and current timestamp."
  }

  measure: avg_hours_since_awaiting_work_eligibility_submit {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_awaiting_work_eligibility_submit}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_awaiting_work_eligibility_submit]
    description: "AVG duration in hours between awaiting work eligibility submit and current timestamp."
  }

  measure: avg_hours_since_additional_info_rejected {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_additional_info_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_additional_info_rejected]
    description: "AVG duration in hours between additional info rejected and current timestamp."
  }

  measure: avg_hours_since_compliance_docs_rejected {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_compliance_docs_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_compliance_docs_rejected]
    description: "AVG duration in hours between compliance docs rejected and current timestamp."
  }

  measure: avg_hours_since_payroll_and_compliance_details_rejected {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_payroll_and_compliance_details_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_payroll_and_compliance_details_rejected]
    description: "AVG duration in hours between payroll and compliance details rejected and current timestamp."
  }

  measure: avg_hours_since_work_eligibility_rejected {
    type: average
    group_label: "Onboarding Durations - Employee Actionable"
    sql: ${onboarding_duration_hours_since_work_eligibility_rejected}  ;;
    value_format_name: duration_hours
    drill_fields: [detail*, onboarding_duration_hours_since_work_eligibility_rejected]
    description: "AVG duration in hours between work eligibility rejected and current timestamp."
  }


  #Onhold or paused

  measure: avg_hours_since_hours_since_work_eligibility_put_onhold {
    type: average
    group_label: "Onboarding Durations - Onhold/Paused"
    sql: ${onboarding_duration_hours_since_work_eligibility_put_onhold}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between work eligibility put onhold and current timestamp."
    link: {label: "On-hold - work eligibility - detailed list"  url: "{{ since_since_work_eligibility_put_onhold_details._link }}&sorts=eor_employee_onboarding_flows.work_eligibility_data_onhold_eta_resume_date+asc"}
  }

  measure: avg_hours_since_ea_signing_paused {
    type: average
    group_label: "Onboarding Durations - Onhold/Paused"
    sql: ${onboarding_duration_hours_since_ea_signing_paused}  ;;
    value_format_name: duration_hours
    description: "AVG duration in hours between EA signing paused and current timestamp."
    link: {label: "Paused - EA signing - detailed list"  url: "{{ since_ea_signing_paused_details._link }}&sorts=eor_employee_onboarding_flows.duration_hours_since_ea_signing_paused+desc"}
  }

  # Funnel Measures

  measure: median_minutes_additional_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: median
    sql: ${minutes_duration_addition_details_approved_to_ea_sent} ;;
    description: "Median time in minutes from additional details approved to EA sent"
  }

  measure: median_hours_additional_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: median
    sql: ${hours_duration_addition_details_approved_to_ea_sent} ;;
    description: "Median time in hours from additional details approved to EA sent"
  }

  measure: av_hours_additional_details_approved_to_ea_sent {
    group_label: "Funnel Duration"
    type: average
    sql: ${hours_duration_addition_details_approved_to_ea_sent} ;;
    description: "Average time in hours from additional details approved to EA sent"
  }

  # Rejections
  measure: avg_number_of_total_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${onboarding_number_of_total_rejections} ;;
    description: "Average number of rejections on additional details, payroll details, compliance docs and work eligibility details."
  }

  measure: avg_number_of_additional_details_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${onboarding_number_of_additional_details_rejections} ;;
    description: "Average number of rejections of additional details."
  }

  measure: avg_number_of_compliance_docs_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${onboarding_number_of_compliance_docs_rejections} ;;
    description: "Average number of rejections of compliance docs."
  }

  measure: avg_number_of_work_eligibility_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${onboarding_number_of_work_eligibility_rejections} ;;
    description: "Average number of rejections of work eligibility details."
  }

  measure: avg_number_of_payroll_details_rejections {
    group_label: "Rejections stats"
    type: average
    sql: ${onboarding_number_of_payroll_details_rejections} ;;
    description: "Average number of rejections of payroll details."
  }



##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Actionable by Deel

  measure: since_employee_provided_additional_info_details {
    drill_fields: [detail*, onboarding_duration_business_hours_since_employee_provided_additional_info_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_employee_provided_compliance_docs_details {
    drill_fields: [detail*, onboarding_duration_business_hours_since_employee_provided_compliance_docs_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_employee_provided_payroll_compliance_details {
    drill_fields: [detail*, onboarding_duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_employee_provided_work_eligibility_details {
    drill_fields: [detail*, onboarding_duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_awaiting_to_send_employee_agreement_details {
    drill_fields: [detail*, onboarding_duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_oldest_event_actionable_by_deel_details {
    drill_fields: [detail*, onboarding_duration_hours_since_work_eligibility_put_onhold, onboarding_duration_hours_since_ea_signing_paused, onboarding_duration_hours_since_last_onboarding_update, onboarding_aged_or_expired_category, onboarding_duration_business_hours_since_oldest_event_actionable_by_deel]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_since_work_eligibility_put_onhold_details {
    drill_fields: [detail*, onboarding_duration_hours_since_work_eligibility_put_onhold, onboarding_work_eligibility_data_onhold_reason, onboarding_work_eligibility_data_onhold_description, onboarding_work_eligibility_data_onhold_eta_resume_date, onboarding_work_eligibility_data_issue_url, onboarding_work_eligibility_data_issue_key]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: since_ea_signing_paused_details {
    drill_fields: [detail*, onboarding_duration_hours_since_ea_signing_paused, onboarding_ea_signing_paused_reason]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: active_since_oldest_event_actionable_by_deel_details {
    drill_fields: [detail_active*]
    hidden:yes
    sql: 1=1 ;;
  }

#}

}
