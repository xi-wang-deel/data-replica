view: fact_eor_employee_onboarding_logs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_employee_onboarding_logs
    -- if prod -- analytics.dbt_eor.fact_eor_employee_onboarding_logs
    ;;

  dimension: actioner_email {
    type: string
    sql: ${TABLE}."ACTIONER_EMAIL" ;;
  }

  dimension: actioner_user_id {
    type: number
    sql: ${TABLE}."ACTIONER_USER_ID" ;;
  }

  dimension: duration_in_hours {
    type: number
    sql: ${TABLE}."DURATION_IN_HOURS" ;;
  }

  dimension: duration_in_minutes {
    type: number
    sql: ${TABLE}."DURATION_IN_MINUTES" ;;
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension: hrx_actionable_event_name {
    type: string
    sql: ${TABLE}."HRX_ACTIONABLE_EVENT_NAME" ;;
  }

  dimension: is_most_recent_event_type  {
    type: yesno
    sql: ${TABLE}."IS_MOST_RECENT_EVENT_TYPE" ;;
    description: "Flag indicating if each event type is most recent one per onboarding."
  }

  dimension: next_id {
    type: number
    sql: ${TABLE}."NEXT_ID" ;;
  }

  dimension: next_status {
    type: string
    sql: ${TABLE}."NEXT_STATUS" ;;
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: next_status_timestamp {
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
    sql: CAST(${TABLE}."NEXT_STATUS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: next_status_or_escalation_at {
    type: time
    group_label: "GSC only"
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
    sql: coalesce(${eor_employee_onboarding_escalations.escalation_raw}, ${next_status_timestamp_raw}) ;;
  }

  dimension: onboarding_flow_id {
    type: number
    sql: ${TABLE}."ONBOARDING_FLOW_ID" ;;
  }

  dimension: previous_id {
    type: number
    sql: ${TABLE}."PREVIOUS_ID" ;;
  }

  dimension: previous_status {
    type: string
    sql: ${TABLE}."PREVIOUS_STATUS" ;;
  }

  dimension: profile_events_category {
    type: string
    sql: ${TABLE}."PROFILE_EVENTS_CATEGORY" ;;
  }

  dimension: onboarding_checklist_category {
    type: string
    sql: ${TABLE}."ONBOARDING_CHECKLIST_CATEGORY" ;;
  }

  dimension_group: previous_status_timestamp {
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
    sql: CAST(${TABLE}."PREVIOUS_STATUS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_escalation {
    type: time
    group_label: "Escalation details"
    timeframes: [
      time
    ]
    sql: CAST(${TABLE}.first_escalation_timestamp AS TIMESTAMP_NTZ) ;;
    description: "Timestamp of the first time the status was escalated."
  }

  dimension_group: last_return {
    type: time
    group_label: "Escalation details"
    timeframes: [
      time
    ]
    sql: iff(${TABLE}.last_return_timestamp <= ${next_status_timestamp_time}, ${TABLE}.last_return_timestamp, null) ;;
    description: "Return (de-escalation) timestamp of the last time the status was escalated. applicable only when task was deescalated before task end. All deescalations that happened after task end are considered as processing errors."
  }

  dimension: has_escalation {
    type: yesno
    group_label: "Escalation details"
    sql: ${TABLE}.has_escalation ;;
    description: "Indicates whether the onboarding flow has been escalated from GSC to HRX for this particular status (the previous_id)."
  }

  dimension: duration_escalated_in_minutes {
    type: number
    group_label: "Escalation details"
    sql: iff(${TABLE}.duration_escalated_in_minutes > ${duration_in_minutes}, 0, ${TABLE}.duration_escalated_in_minutes) ;;
    description: "Number of minutes in which the status was escalated.
        In cases where the status was escalated multiple times, this excludes the blank time between escalations.
        If last escalation has not yet been returned nor resolved, continues counting minutes until the current datetime."
  }

  dimension: first_escalation_reporter_email {
    type: string
    group_label: "Escalation details"
    sql: ${TABLE}.first_escalation_reporter_email ;;
    description: "Reporter email of the first event in which the onboarding flow was escalated from GSC to HRX for this particular status (the previous_id)."
  }

  dimension: first_escalation_event_id {
    type: string
    group_label: "Escalation details"
    sql: ${TABLE}.first_escalation_event_id ;;
    description: "ID indicating the first event in which the onboarding flow was escalated from GSC to HRX for this particular status (the previous_id).
                      Can be used to join on eor_employee_onboarding_escalations. Originates as a profile_note_id in stg_deel_admin__profile_notes."
  }

  dimension: is_actioner_deel_agent {
    type: yesno
    sql: case when ${TABLE}."ACTIONER_EMAIL" ilike any('%@deel.%', '%@letsdeel.%') then true else false end;;
  }

  dimension: dynamic_timeframe_next_status {
    type: string
    group_label: "Dynamic timeframes"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${next_status_timestamp_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${next_status_timestamp_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${next_status_timestamp_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${next_status_timestamp_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_next_status_or_escalation {
    type: string
    group_label: "GSC only"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${next_status_or_escalation_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${next_status_or_escalation_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${next_status_or_escalation_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${next_status_or_escalation_at_quarter})
    END ;;
  }

  dimension: duration_to_escalate_in_hours {
    type: number
    sql: datediff('minutes', ${previous_status_timestamp_time}, ${first_escalation_time}) / 60 ;;
  }

  dimension: duration_since_deescalated_in_hours {
    type: number
    sql: datediff('minutes', ${last_return_time}, ${next_status_timestamp_time}) / 60 ;;
  }

  dimension: gsc_processing_duration_hours_excluding_escalations {
    type: number
    group_label: "GSC only"
    label: "[GSC] Processing duration excluding escalations"
    sql: case
            when ${has_escalation} = 'No' then ${duration_in_hours}
            when ${has_escalation} = 'Yes' then ${duration_to_escalate_in_hours}
        end ;;
    description: "Dimension indicating GSC processing duration.
    - If there was no escalation on the task, then take task duration.
    - If there was escalation ,then take duration of the task to the moment of escalation."
  }

  dimension: is_gsc_processing_duration_excluding_escalations_above_x_hours {
    type: yesno
    group_label: "GSC only"
    label: "[GSC] % actions breaching SLA (24h or use sla_hours parameter)"
    sql: ${gsc_processing_duration_hours_excluding_escalations} > {% parameter sla_hours %} ;;
    description: "Dimension indicating if task processing duration in hours is higher than SLA parameter.
    - If there was no escalation on the task, then take task duration.
    - If there was escalation ,then take duration of the task to the moment of escalation."
  }

  dimension: actioner_or_escalation_reporter_email {
    type: string
    group_label: "GSC only"
    label: "[GSC] Actioner or escalation reporter email"
    sql: case when ${has_escalation} = 'No' then ${actioner_email}
            when ${has_escalation} = 'Yes' then ${first_escalation_reporter_email}
        end ;;
    description: "Dimension indicating who was the actioner:
    - If there was no escalation on the task, then just take task actioner email.
    - If there was escalation, then take escalation reporter email."
  }


  # MEASURES

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_contracts_with_reviewed_docs {
    type: count_distinct
    sql: ${onboarding_flow_id} ;;
    filters: [event_name: "EX reviewed and rejected additional details,
      EX reviewed and approved additional details,
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit,
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold,
      EX reviewed and approved Payroll and compliance details,
    EX reviewed and rejected Payroll and compliance details"]
    drill_fields: [detail*]
  }

  measure: pct_event_duration_above_x_hours {
    type: number
    label: "% actions breaching SLA (24h or use sla_hours parameter)"
    sql: count(case when ${duration_in_hours} > {% parameter sla_hours %} then 1 end) / nullif(${count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percantage of actions processed above number of hours set in the sla_hours parameter (dafault = 24h)."
  }

  measure: pct_processing_duration_including_escalations_above_x_hours {
    type: number
    group_label: "GSC only"
    label: "[GSC] % actions breaching SLA (24h or use sla_hours parameter)"
    sql: count(case when ${is_gsc_processing_duration_excluding_escalations_above_x_hours} = 'Yes' then 1 end) / nullif(${count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail_gsc*]
    description: "Percantage of actions processed above number of hours set in the sla_hours parameter (dafault = 24h).
    - If there was no escalation on the task, then take task duration.
    - If there was escalation, then take duration of the task to the moment of escalation."
  }

  measure: count_ea_sent {
    type: count
    label: "Count actions - EA sent"
    filters: [event_name: "EX Sends EA"]
    drill_fields: [detail*]
    description: "Count following events:
    EX Sends EA"
  }

  measure: count_additional_details_checks {
    type: count
    label: "Count actions - Additional info checks"
    filters: [event_name: "EX reviewed and approved additional details,
    EX reviewed and rejected additional details"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and approved additional details,
    EX reviewed and rejected additional details"
  }

  measure: count_work_eligibility_checks {
    type: count
    label: "Count actions - Work Eligibility checks"
    filters: [event_name: "EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and approved Work Eligibility,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold"
  }

  measure: count_compliance_docs_checks {
    type: count
    label: "Count actions - Compliance Docs checks"
    filters: [event_name: "EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and approved Compliance Docs,
    EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit"
  }

  measure: count_payroll_checks {
    type: count
    label: "Count actions - Payroll checks"
    filters: [event_name: "EX reviewed and approved Payroll and compliance details,
    EX reviewed and rejected Payroll and compliance details"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and approved Payroll and compliance details,
    EX reviewed and rejected Payroll and compliance details"
  }

  # Rejections per document category

  measure: count_additional_details_rejected {
    type: count
    label: "Count actions - Additional info rejections"
    group_label: "Docs measures"
    filters: [event_name: "EX reviewed and rejected additional details"]
    drill_fields: [detail*]
    description: "Count following events:,
    EX reviewed and rejected additional details"
  }

  measure: count_work_eligibility_rejected {
    type: count
    label: "Count actions - Work Eligibility rejections"
    group_label: "Docs measures"
    filters: [event_name: "EX reviewed and rejected Work Eligibility"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and rejected Work Eligibility"
  }

  measure: count_compliance_docs_rejected {
    type: count
    label: "Count actions - Compliance Docs rejections"
    group_label: "Docs measures"
    filters: [event_name: "EX reviewed and rejected Compliance Docs"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and rejected Compliance Docs"
  }

  measure: count_payroll_details_rejected {
    type: count
    label: "Count actions - Payroll details rejections"
    group_label: "Docs measures"
    filters: [event_name: "EX reviewed and rejected Payroll and compliance details"]
    drill_fields: [detail*]
    description: "Count following events:
    EX reviewed and rejected Payroll and compliance details"
  }

  measure: pct_additional_details_rejected {
    type: number
    label: "% additional details rejected"
    group_label: "Docs measures"
    sql: ${count_additional_details_rejected} / nullif(${count_additional_details_checks}, 0);;
    description: "% of additional details rejected out of all reviewed additional details"
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: pct_work_eligibility_rejected {
    type: number
    label: "% work eligibility rejected"
    group_label: "Docs measures"
    sql: ${count_work_eligibility_rejected} / nullif(${count_work_eligibility_checks}, 0);;
    description: "% of work eligibility docs rejected out of all reviewed work eligibility docs"
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: pct_compliance_docs_rejected {
    type: number
    label: "% compliance docs rejected"
    group_label: "Docs measures"
    sql: ${count_compliance_docs_rejected} / nullif(${count_compliance_docs_checks}, 0);;
    description: "% of compliance docs rejected out of all reviewed compliance docs"
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: pct_payroll_details_rejected {
    type: number
    label: "% payroll details rejected"
    group_label: "Docs measures"
    sql: ${count_payroll_details_rejected} / nullif(${count_payroll_checks}, 0);;
    description: "% of payroll details rejected out of all reviewed payroll details"
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  # General GCS measures - all docs reviews

  measure: count_docs_rejected {
    type: count
    label: "Count actions - docs rejections"
    group_label: "Docs measures"
    filters: [event_name: "EX reviewed and rejected additional details,
      EX reviewed and rejected Compliance Docs,
      EX reviewed and rejected Work Eligibility,
    EX reviewed and rejected Payroll and compliance details"]
    description: "Count following events:
    EX reviewed and rejected additional details,
    EX reviewed and rejected Compliance Docs,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and rejected Payroll and compliance details"
    drill_fields: [detail*]
  }

  measure: count_docs_reviewed {
    type: count
    label: "Count actions - docs reviews"
    group_label: "Docs measures"
    filters: [event_name: "EX reviewed and rejected additional details,
      EX reviewed and approved additional details,
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit,
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold,
      EX reviewed and approved Payroll and compliance details,
    EX reviewed and rejected Payroll and compliance details"]
    description: "Count following events:
    EX reviewed and rejected additional details,
    EX reviewed and approved additional details
    EX reviewed and approved Compliance Docs,
    EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit,
    EX reviewed and approved Work Eligibility,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold,
    EX reviewed and approved Payroll and compliance details,
    EX reviewed and rejected Payroll and compliance details"
    drill_fields: [detail*]
  }

  measure: pct_docs_rejected {
    type: number
    label: "% Docs rejected"
    group_label: "Docs measures"
    sql: ${count_docs_rejected} / nullif(${count_docs_reviewed}, 0);;
    description: "% of docs rejected out of all reviewed documents:
    - additional details
    - compliance docs
    - work eligibility
    - payroll and compliance details"
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: avg_docs_rejected_per_contract {
    type: number
    label: "AVG rejections per contract"
    group_label: "Docs measures"
    sql: ${count_docs_rejected} / nullif(${count_distinct_contracts_with_reviewed_docs}, 0);;
    drill_fields: [detail*]
  }

# First and last timestamps

  measure: employee_provided_additional_info_timestamp_first_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Min - employee provided additional info timestamp"
    sql: min(case when ${event_name} in ('Employee provided additional details - 1st attempt', 'Employee provided additional details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided additional details - 1st attempt, Employee provided additional details - next attempts, EX reviewed and approved additional details, EX reviewed and rejected additional details&"
    }
    description: "First timestamp out of following events:
    Employee provided additional details - 1st attempt,
    Employee provided additional details - next attempts"

  }

  measure: employee_provided_additional_info_timestamp_last_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Max - employee provided additional info timestamp"
    sql: max(case when ${event_name} in ('Employee provided additional details - 1st attempt', 'Employee provided additional details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided additional details - 1st attempt, Employee provided additional details - next attempts, EX reviewed and approved additional details, EX reviewed and rejected additional details&"
    }
    description: "Last timestamp out of following events:
    Employee provided additional details - 1st attempt,
    Employee provided additional details - next attempts"
  }

  measure: employee_provided_payroll_compliance_details_timestamp_first_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Min - employee provided payroll compliance details timestamp"
    sql: min(case when ${event_name} in ('Employee provided payroll compliance details - 1st attempt', 'Employee provided payroll compliance details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided payroll compliance details - 1st attempt, Employee provided payroll compliance details - next attempts, EX reviewed and approved Payroll and compliance details&"
    }
    description: "First timestamp out of following events:
    Employee provided payroll compliance details - 1st attempt,
    Employee provided payroll compliance details - next attempts"
  }

  measure: employee_provided_payroll_compliance_details_timestamp_last_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Max - employee provided payroll compliance details timestamp"
    sql: max(case when ${event_name} in ('Employee provided payroll compliance details - 1st attempt', 'Employee provided payroll compliance details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided payroll compliance details - 1st attempt, Employee provided payroll compliance details - next attempts, EX reviewed and approved Payroll and compliance details&"
    }
    description: "Last timestamp out of following events:
    Employee provided payroll compliance details - 1st attempt,
    Employee provided payroll compliance details - next attempts"
  }

  measure: employee_provided_work_eligibility_details_timestamp_first_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Min - employee provided work eligibility details timestamp"
    sql: min(case when ${event_name} in ('Employee provided work eligibility details - 1st attempt', 'Employee provided work eligibility details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided work eligibility details - 1st attempt, Employee provided work eligibility details - next attempts, EX reviewed and approved Work Eligibility, EX reviewed and rejected Work Eligibility, Work Eligibility put on-hold, EX reviewed and approved Work Eligibility after on-hold&"
    }
    description: "First timestamp out of following events:
    Employee provided work eligibility details - 1st attempt,
    Employee provided work eligibility details - next attempts"
  }

  measure: employee_provided_work_eligibility_details_timestamp_last_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Max - employee provided work eligibility details timestamp"
    sql: max(case when ${event_name} in ('Employee provided work eligibility details - 1st attempt', 'Employee provided work eligibility details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided work eligibility details - 1st attempt, Employee provided work eligibility details - next attempts, EX reviewed and approved Work Eligibility, EX reviewed and rejected Work Eligibility, Work Eligibility put on-hold, EX reviewed and approved Work Eligibility after on-hold&"
    }
    description: "Last timestamp out of following events:
    Employee provided work eligibility details - 1st attempt,
    Employee provided work eligibility details - next attempts"
  }

  measure: employee_provided_compliance_docs_timestamp_first_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Min - employee provided compliance docs timestamp"
    sql: min(case when ${event_name} in ('Employee provided compliance docs details - 1st attempt', 'Employee provided compliance docs details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided compliance docs details - 1st attempt, Employee provided compliance docs details - next attempts, EX reviewed and approved Compliance Docs, EX reviewed and rejected Compliance Docs, EX reviewed Compliance Docs and needs additional employee submit&"
    }
    description: "First timestamp out of following events:
    Employee provided compliance docs details - 1st attempt,
    Employee provided compliance docs details - next attempts"
  }

  measure: employee_provided_compliance_docs_timestamp_last_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Max - employee provided compliance docs timestamp"
    sql: max(case when ${event_name} in ('Employee provided compliance docs details - 1st attempt', 'Employee provided compliance docs details - next attempts') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided compliance docs details - 1st attempt, Employee provided compliance docs details - next attempts, EX reviewed and approved Compliance Docs, EX reviewed and rejected Compliance Docs, EX reviewed Compliance Docs and needs additional employee submit&"
    }
    description: "Last timestamp out of following events:
    Employee provided compliance docs details - 1st attempt,
    Employee provided compliance docs details - next attempts"
  }

  measure: employee_provided_bank_details_timestamp_first_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Min - employee provided bank details timestamp"
    sql: min(case when ${event_name} in ('Employee provided bank details') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided bank details&"
    }
    description: "First timestamp out of following events:
    Employee provided bank details"
  }

  measure: employee_provided_bank_details_timestamp_last_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Max - employee provided bank details timestamp"
    sql: max(case when ${event_name} in ('Employee provided bank details') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided bank details&"
    }
    description: "Last timestamp out of following events:
    Employee provided bank details"
  }

  measure: ex_sent_ea_timestamp_first_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Min - EX sent EA timestamp"
    sql: min(case when ${event_name} in ('EX Sends EA') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=EX Sends EA&"
    }
    description: "First timestamp out of following events:
    EX Sends EA"
  }

  measure: ex_sent_ea_timestamp_last_attempt {
    type: string
    group_label: "First and last timestamps"
    label: "Max - EX sent EA timestamp"
    sql: max(case when ${event_name} in ('EX Sends EA') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=EX Sends EA&"
    }
    description: "Last timestamp out of following events:
    EX Sends EA"
  }

  measure: ex_approved_additonal_info_timestamp {
    type: string
    group_label: "First and last timestamps"
    label: "Max - EX reviewed and approved additional details"
    sql: max(case when ${event_name} in ('EX reviewed and approved additional details') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided additional details - 1st attempt, Employee provided additional details - next attempts, EX reviewed and approved additional details, EX reviewed and rejected additional details&"
    }
    description: "Last timestamp out of following events:
    EX reviewed and approved additional details"
  }

  measure: ex_approved_payroll_compliance_details_timestamp {
    type: string
    group_label: "First and last timestamps"
    label: "Max - EX reviewed and approved Payroll and compliance details"
    sql: max(case when ${event_name} in ('EX reviewed and approved Payroll and compliance details') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided payroll compliance details - 1st attempt, Employee provided payroll compliance details - next attempts, EX reviewed and approved Payroll and compliance details&"
    }
    description: "Last timestamp out of following events:
    EX reviewed and approved Payroll and compliance details"
  }

  measure: ex_approved_compliance_docs_timestamp {
    type: string
    group_label: "First and last timestamps"
    label: "Max - EX reviewed and approved Compliance Docs"
    sql: max(case when ${event_name} in ('EX reviewed and approved Compliance Docs') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided compliance docs details - 1st attempt, Employee provided compliance docs details - next attempts, EX reviewed and approved Compliance Docs, EX reviewed and rejected Compliance Docs, EX reviewed Compliance Docs and needs additional employee submit&"
    }
    description: "Last timestamp out of following events:
    EX reviewed and approved Compliance Docs"
  }

  measure: ex_approved_work_eligibility_details_timestamp {
    type: string
    group_label: "First and last timestamps"
    label: "Max - EX reviewed and approved Work Eligibility"
    sql: max(case when ${event_name} in ('EX reviewed and approved Work Eligibility') then ${next_status_timestamp_time} end) ;;
    drill_fields: [detail*]
    link: {
      label: "Drill-down into steps involved"
      url: "{{ link }}&sorts=eor_employee_onboarding_logs.next_status_timestamp_time+asc
      &f[eor_employee_onboarding_logs.event_name]=Employee provided work eligibility details - 1st attempt, Employee provided work eligibility details - next attempts, EX reviewed and approved Work Eligibility, EX reviewed and rejected Work Eligibility, Work Eligibility put on-hold, EX reviewed and approved Work Eligibility after on-hold&"
    }
    description: "Last timestamp out of following events:
    EX reviewed and approved Work Eligibility"
  }



# Processing times

  # General processing time

  measure: avg_duration_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - all events [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time of all events"
  }

  measure: median_duration_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - all events [hours]"
    sql: median(${duration_in_hours}) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time of all events"
  }

  measure: avg_processing_duration_hours_excluding_escalations {
    type: average
    group_label: "GSC only"
    label: "[GSC] AVG duration - all events excluding escalations [hours]"
    sql: ${gsc_processing_duration_hours_excluding_escalations} ;;
    value_format_name: duration_hours
    drill_fields: [detail_gsc*]
    description: "Average processing time of GSC actions:
    - If there was no escalation on the task, then take task duration.
    - If there was escalation ,then take duration of the task to the moment of escalation."
  }

  measure: median_processing_duration_hours_excluding_escalations {
    type: number
    group_label: "GSC only"
    label: "[GSC] MEDIAN duration - all events excluding escalations [hours]"
    sql: median(${gsc_processing_duration_hours_excluding_escalations}) ;;
    value_format_name: duration_hours
    drill_fields: [detail_gsc*]
    description: "Median processing time of GSC actions:
    - If there was no escalation on the task, then take task duration.
    - If there was escalation ,then take duration of the task to the moment of escalation."
  }



  #General processing time (all EX actions)

  measure: avg_duration_ex_checks_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - EX checks [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold,
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit,
      EX reviewed and approved Payroll and compliance details,
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details,
    EX Sends EA"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
    EX reviewed and approved Work Eligibility,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold,
    EX reviewed and approved Compliance Docs,
    EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit,
    EX reviewed and approved Payroll and compliance details,
    EX reviewed and approved additional details,
    EX reviewed and rejected additional details,
    EX Sends EA"
  }

  measure: median_duration_ex_checks_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - EX checks [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Work Eligibility',
      'EX reviewed and rejected Work Eligibility',
      'EX reviewed and approved Work Eligibility after on-hold',
      'EX reviewed and approved Compliance Docs',
      'EX reviewed and rejected Compliance Docs',
      'EX reviewed Compliance Docs and needs additional employee submit',
      'EX reviewed and approved Payroll and compliance details',
      'EX reviewed and approved additional details',
      'EX reviewed and rejected additional details',
      'EX Sends EA') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time in hours based on following events:
    EX reviewed and approved Work Eligibility,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold,
    EX reviewed and approved Compliance Docs,
    EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit,
    EX reviewed and approved Payroll and compliance details,
    EX reviewed and approved additional details,
    EX reviewed and rejected additional details,
    EX Sends EA"
  }


  # EX sent EA - processing time
  measure: avg_duration_ea_sent_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - EA sent [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX Sends EA"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
    EX Sends EA"
  }

  measure: median_duration_ea_sent_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - EA sent [hours]"
    sql: median(case when ${event_name} in ('EX Sends EA') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time in hours based on following events:
    EX Sends EA"
  }

  # Additional details check - processing time
  measure: avg_duration_additional_details_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Additional Details check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved additional details,
    EX reviewed and rejected additional details"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
    EX reviewed and approved additional details,
    EX reviewed and rejected additional details"
  }

  measure: median_duration_additional_details_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Additional Details check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved additional details', 'EX reviewed and rejected additional details') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time in hours based on following events:
    EX reviewed and approved additional details,
    EX reviewed and rejected additional details"
  }

  # Work eligibility check - processing time
  measure: avg_duration_work_eligibility_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Work Eligibility check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
    EX reviewed and approved Work Eligibility,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold"
  }

  measure: median_duration_work_eligibility_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Work Eligibility check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Work Eligibility',
      'EX reviewed and rejected Work Eligibility',
      'EX reviewed and approved Work Eligibility after on-hold') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time in hours based on following events:
    EX reviewed and approved Work Eligibility,
    EX reviewed and rejected Work Eligibility,
    EX reviewed and approved Work Eligibility after on-hold"
  }

  # Compliance docs check - processing time
  measure: avg_duration_compliance_docs_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Compliance Docs check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
    EX reviewed and approved Compliance Docs,
    EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit"
  }

  measure: median_duration_compliance_docs_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Compliance Docs check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Compliance Docs',
      'EX reviewed and rejected Compliance Docs',
      'EX reviewed Compliance Docs and needs additional employee submit') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time in hours based on following events:
    EX reviewed and approved Compliance Docs,
    EX reviewed and rejected Compliance Docs,
    EX reviewed Compliance Docs and needs additional employee submit"
  }

  # Payroll check - processing time
  measure: avg_duration_payroll_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Payroll check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Payroll and compliance details"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
    EX reviewed and approved Payroll and compliance details"
  }

  measure: median_duration_payroll_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Payroll check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Payroll and compliance details') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Median processing time in hours based on following events:
    EX reviewed and approved Payroll and compliance details"
  }

################
#     SETS     #
################

  set: detail {
    fields: [
      eor_employee_onboarding_flows.eor_contract_id,
      contract.admin_dash_link,
      eor_employee_onboarding_flows.employee_manager_link,
      onboarding_flow_id,
      event_name,
      previous_status,
      previous_status_timestamp_time,
      next_status,
      next_status_timestamp_time,
      duration_in_hours,
      duration_in_minutes,
      actioner_email,
      is_actioner_deel_agent
    ]
  }

  set: detail_gsc {
    fields: [
      eor_employee_onboarding_flows.eor_contract_id,
      contract.admin_dash_link,
      eor_employee_onboarding_flows.employee_manager_link,
      onboarding_flow_id,
      event_name,
      previous_status,
      previous_status_timestamp_time,
      next_status,
      next_status_timestamp_time,
      duration_in_hours,
      duration_in_minutes,
      actioner_or_escalation_reporter_email,
      has_escalation,
      duration_to_escalate_in_hours,
      first_escalation_time,
      last_return_time
    ]
  }

################
#  PARAMETERS  #
################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Month"
  }

  parameter: sla_hours {
    label: "SLA hours"
    type: number
    default_value: "24"
  }
}
