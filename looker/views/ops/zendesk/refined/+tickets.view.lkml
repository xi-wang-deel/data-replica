include: "../base/tickets.view.lkml"
view: +tickets {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets extended table;;

#}

##################
#---SETS.     ---#
##################

#{


  set: dts_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, agent_filling_ticket_name, custom_was_screen_sharing_used, custom_is_the_relevant_information_available_in_open_deel, custom_would_you_suggest_adding_it_in_open_deel, custom_agent_feedback]
  }

  set: hygiene_detail {
    fields: [ticket_link , created_date, status, via_channel, agent_assigned_atm_incident_raised, team_assigned_atm_incident_raised, pod_agent_assigned_atm_incident_raised, incident_type, reason_for_incident_and_action, incident_comment, tag_l1_incident_at_time , tag_l1_incident_reviewed_at_time, avg_minutes_incident_to_review]
  }

  set: breached_at_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, subject, assignee.name, groups.name, first_reply_time_breached_at_time, resolution_time_breached_at_time, requester_wait_time_breached_at_time,  periodic_update_time_breached_at_time]
  }

  set: sla_resolution_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_resolution_time_sla_tickets, count_resolution_time_sla_breached_tickets, pct_resolution_time_sla_tickets_breach ]
  }

  set: sla_requester_wait_time_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_requester_wait_time_sla_tickets, count_requester_wait_time_sla_breached_tickets, pct_requester_wait_time_sla_tickets_breach, are_hours_between_ticket_breached_and_following_status_update_less_24, are_hours_between_ticket_breached_and_following_comment_less_24 ]
  }

  set: sla_periodic_update_time_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_periodic_update_time_sla_instances, count_periodic_update_time_sla_breaches, pct_periodic_update_time_sla_instances_breach]
  }

  set: sla_first_reply_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_first_reply_time_sla_tickets, count_first_reply_time_sla_breached_tickets, pct_first_reply_time_sla_tickets_breach ]
  }

  set: sla_next_reply_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_next_reply_time_sla_instances, count_next_reply_time_sla_breaches, pct_next_reply_time_sla_instances_breach]
  }

  set: sla_agent_work_time_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_agent_work_time_sla_tickets, count_agent_work_time_sla_breached_tickets]
  }

  set: autoclosed_detail {
    fields: [ticket_link , requester.email, recipient, created_time, has_autoclosed_tag, requester_previous_ticket_id, requester_previous_ticket_created_at_time, requester_previous_ticket_has_autoclosed_tag, requester_previous_ticket_recipient, hours_between_ticket_created_and_previous_autoclosed]
  }


  set: tickets_view_pure_set {
    fields: [created_date, created_month, priority, custom_root_cause_support, core_ops_program, ticket_escalated_from, escalated_side_ticket_id, was_resolution_time_sla_breached, was_requester_wait_time_sla_breached, was_first_reply_time_sla_breached,
      was_resolution_or_frt_breached, was_next_reply_time_sla_breached, average_business_minutes_first_reply_time, average_business_minutes_next_reply_time, resolution_time_breached_at_raw, requester_wait_time_breached_at_raw, domain, domain_product_team, custom_employee_country, standardised_custom_employee_country, days_since_updated,
      group_id, last_updated_raw, organization_id, priority_raw, priority_rank, recipient, status, subject, submitter_name, ticket_form_id, ticket_link, type, updated_raw, via_channel, via_channel_category, first_group_ever, second_group_ever, last_group_ever, form_name, request_type,
      last_agent_comment_created_at_raw, last_requester_comment_created_at_raw, hours_since_last_agent_public_comment, last_hrx_public_comment_created_at_raw, last_payroll_public_comment_created_at_raw, last_cx_public_comment_created_at_raw, last_hrx_or_payroll_public_comment_created_at_raw, number_of_public_comments, number_of_hrx_public_comments, times_reopened, times_l2_escalated,
      is_hold, is_pending, is_new, is_open, is_closed , is_deleted, is_isaac, is_layla, is_platform, pod_name, is_long_hold_exit, is_fastlane_approved, is_fastlane_declined, is_sent_to_fastlane, product_area, has_tag_client_churn_risk, has_tag_csm_to_call_client_or_request_to_call_client, has_tag_upset_client, has_tag_reviews_no_response_from_user, has_tag_dsat_no_involvement, has_tag_admin_reduced_trust, has_tag_dsat_remediation, has_tag_country_l2_escalated, has_tags_to_exclude_for_cx, first_escalated_raw, is_jira_active, custom_issue_type, manual_kyc_root_cause, country, escalator_name, escalator_team_lead, escalator_pod, what_is_your_request_or_inquiry_related_to_, why_did_the_user_reach_out, zd_profile_type, admin_tag, tags, agent_who_first_solved, first_ever_assignee_name, first_assignee_support_team_lead, first_assignee_pod_affiliation,
      first_assignee_age, count_incorrectly_escalated, has_tags_user_non_responsive, has_tags_escalated_from_support, has_tags_deescalated_to_support, has_tags_l2_misescalated, has_tags_l2_confirmed, was_first_reply_time_sla_breached, incorrect_level_raise_reason, was_incorrectly_escalated, has_incorrect_level_raise_reason,
      count, count_percent, count_and_percentage_hovering, count_distinct_tickets, is_escalated_by_cx, is_client_pod, is_norah, dynamic_timeframe_ticket_created, timeframe_picker

    ] #, weeks_csat_cohort_week_number, agent_csat_score, agent_csat_score_categories, agent_owning_csat, avg_agent_csat_score_positive, csat_agent_pod, csat_agent_team_lead, cx_csat_inserted_at_month
  }

  set: ticket_detail {
    fields: [ticket_link, created_date, status, via_channel, requester.name, subject, assignee.name, groups.name, custom_root_cause_support ]
  }

  set: first_solved_detail_hs {
    fields: [ticket_link , status, created_time, ex_hours_to_first_solve ]
  }

  set: HRX_ticket_detail {
    fields: [
      ticket_link,
      standardised_custom_employee_country,
      priority,
      created_time,
      requester.name,
      assignee.name,
      groups.name,
      status,
      times_reopened,
      number_of_public_comments,
      hours_since_last_agent_public_comment,
      hours_since_last_requester_public_comment,
      time_from_created_to_now_hours,
      time_from_created_to_now_business_hours
    ]
  }

  set: ticket_escalated_detail {
    fields: [ticket_link , created_date, status, via_channel, assignee.name, groups.name, escalated_from_group, ticket_escalated_from, is_incorrectly_escalated_ticket, escalation_decline_reason]
  }

  set: side_ticket_escalated_detail {
    fields: [ticket_link , created_date, status, assignee.name, groups.name, custom_root_cause_support, escalated_side_ticket_id, escalated_side_ticket_status, escalated_ticket_assignee, escalated_at_raw]
  }

  set: escalation_detail {
    fields: [ticket_link , created_date, status, via_channel, assignee.name, groups.name, direct_escalations, last_escalated_to_group]
  }

  set: deescalation_detail {
    fields: [ticket_link , created_date, status, via_channel, assignee.name, groups.name, direct_deescalations, escalated_from_group]
  }

  set: response_detail {
    fields: [
      ticket_link,
      created_date,
      status,
      via_channel,
      requester.name,
      subject,
      assignee.name,
      groups.name,
      speed_of_answer_business_hours,
      first_assigned_at_time,
      first_agent_public_comment_created_at_time,

    ]
  }

  set: response_detail2 {
    fields: [
      ticket_link,
      created_date,
      status,
      via_channel,
      requester.name,
      subject,
      tickets_first_ever_assignee.first_ever_assignee_id,
      tickets_first_ever_assignee.first_ever_assignee_name,
      groups.name,
      minutes_seconds_to_first_assigment,
      minutes_seconds_between_first_assigment_and_first_response,
      first_reply_time_calendar_minutes,
      requester_wait_time_calendar_hours,
      p90_calendar_hours_requester_wait_time,
      was_first_reply_time_sla_breached
    ]
  }

  set: response_detail3 {
    fields: [
      ticket_link,
      via_channel,
      minutes_seconds_to_first_assigment,
      minutes_seconds_between_first_assigment_and_first_response,
      first_reply_time_calendar_minutes,
      requester_wait_time_calendar_hours,
      resolution_time_calendar_minutes,
      tickets_history_fact.total_number_of_distinct_assignees

    ]
  }

  set: response_detail4 {
    fields: [
      ticket_link,
      via_channel,
      first_reply_time_calendar_minutes,
      hours_to_first_status_update,

    ]
  }

# set: csm_response_detail {
#   fields: [
#     ticket_link,
#     created_date,
#     status,
#     via_channel,
#     requester.name,
#     subject,
#     assignee.name,
#     groups.name,
#     csm_minutes_seconds_to_first_response
#   ]
# }


  #}

##################
#---PARAMETERS---#
##################

#{


  dimension: hrx_daily_tasks_is_high_time {
    group_label: "HRX dimensions"
    type: yesno
    sql: case
            when ${status} in ('open', 'new') and ${ex_first_response_raw} is null then ${time_from_created_to_now_business_hours} > 24
            when ${status} in ('open', 'new') and ${ex_first_response_raw} is not null and ${ex_first_resolution_raw} is null then ${time_from_created_to_now_business_hours} > 48
            when ${status} in ('open', 'new') and ${ex_first_response_raw} is not null and ${ex_first_resolution_raw} is not null then ${time_from_created_to_now_business_hours} > 120
        end ;;
    description: "Flag - is high time reached:
    - if not responded for over 24h
    - if responded but not first resolved for over 48h
    - if responded and firts resolved but still acitonable for over 5 days"
  }


  dimension: hrx_daily_tasks_is_aged_or_expired {
    group_label: "HRX dimensions"
    type: yesno
    sql: ${time_from_created_to_now_hours} > 14 * 24 and ${status} in ('open', 'new', 'hold', 'pending');;
    description: "Custom Filter to captura tickets that are aged or expired - created over 14 days ago."
  }

  #dimension: temp_coreops_exclude_certain_root_causes_prior_14th_november {
  #  type: yesno
  #  sql: case
  #        when ${TABLE}.custom_root_cause_support in ('eor__managing_existing_contract__payroll__payroll_adjustment_product_guidance', 'eor__managing_existing_contract__eor_invoices__off-cycle_invoice', 'eor__managing_existing_contract__payslip__item_clarification') and ${created_date} < '2022-11-14' then false
  #        else true
  #        end ;;
  #  description: "Requester: Anilcan, exclude following custom root causes prior 14th November 2022:
  #  eor__managing_existing_contract__payroll__payroll_adjustment_product_guidance,
  #  eor__managing_existing_contract__eor_invoices__off-cycle_invoice,
  #  eor__managing_existing_contract__payslip__item_clarification"
  #}

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_ticket_created {
    group_label: "CX Dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

  dimension: dynamic_timeframe_ticket_solved {
    group_label: "CX Dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${solved_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${solved_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${solved_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${solved_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - solved_at."
  }


  dimension: dynamic_timeframe_created {
    group_label: "HRX dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

  dimension: dynamic_timeframe_updated {
    group_label: "HRX dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${updated_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${updated_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${updated_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${updated_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - updated date."
  }

  dimension: dynamic_timeframe_resolved {
    group_label: "HRX dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${ex_resolution_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${ex_resolution_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${ex_resolution_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${ex_resolution_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - resolution date."
  }

  # parameter: name_select {
  #   type: string
  # }

  # dimension: sample_trigger {
  #   sql: random();;
  #   description: "Custom Randomizer to get a sample of tickets"
  # }

  ########################## Cohort CX EndUser Ager - LifeCycle Tickets ###############
  dimension: months_since_user_created{
    group_label: "CX Dimensions"
    type: number
    sql: datediff(month, ${enduser_profile.created_date}, ${created_date})  ;;
  }


  parameter: date_selector {
    group_label: "Parameters"
    type: date_time
    description: "Use this field to select a date to filter results by."
  }


  parameter: cohort_value_type {
    group_label: "Parameters"
    type: unquoted
    allowed_value: { label: "Active Contractors" value: "contractors"}
    allowed_value: {label: "Active Clients" value: "clients"}
    allowed_value: {label: "Active EOR Employees" value: "eor_contracts"}

  }

  measure: cohort_field_denom {
    group_label: "Parameter Fields"
    label_from_parameter: cohort_value_type
    type: number
    sql:  {% if cohort_value_type._parameter_value == 'contractors' %}
            ${zendesk_support_deel__tickets_support_rate.overall_contractors_active}
          {% elsif cohort_value_type._parameter_value == 'clients' %}
            ${zendesk_support_deel__tickets_support_rate.overall_clients_active}
          {% elsif cohort_value_type._parameter_value == 'eor_contracts' %}
            ${zendesk_support_deel__tickets_support_rate.overall_eor_contracts}
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }


  parameter: sla_time_threshold_in_minutes {
    type: number
    group_label: "SLA Time Thresholds"
    label: "1 - SLA Time Threshold (Minutes)"
    description: "Enter the threshold for time in minutes. Please input an integer value."
  }

  parameter: sla_time_threshold_in_hours {
    type: number
    group_label: "SLA Time Thresholds"
    label: "2 - SLA Time Threshold (Hours)"
    description: "Enter the threshold for time in hours. Please input an integer value."
  }

  parameter: sla_time_threshold_in_days {
    type: number
    group_label: "SLA Time Thresholds"
    label: "3 - SLA Time Threshold (Days)"
    description: "Enter the threshold for time in days. Please input an integer value."
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  # Customize: Configure your ticket priority settings
  dimension: priority{
    group_label: "Priority"
    type: string
    sql: case when LOWER(${priority_raw}) = 'low' then '2 - Low'
          when LOWER(${priority_raw}) = 'normal' then '3 - Normal'
          when LOWER(${priority_raw}) = 'high' then '4 - High'
          when LOWER(${priority_raw}) = 'urgent' then '5 - Urgent'
          when LOWER(${priority_raw}) is null then '1 - Not Assigned' end ;;
    html: {% if value == '1 - Not Assigned' %}
            <div style="color: black; background-color: grey; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == '2 - Low' %}
            <div style="color: black; background-color: lightgreen; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == '3 - Normal' %}
            <div style="color: black; background-color: yellow; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == '4 - High' %}
            <div style="color: white; background-color: darkred; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == '5 - Urgent' %}
            <div style="color: white; background-color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
            <div style="color: black; background-color: blue; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %}
    ;;
    description: "The urgency with which the ticket should be addressed. Possible values: urgent, high, normal, low"
  }

  # Customize: Define what makes a ticket solved
  dimension: is_solved {
    label: "Is Solved?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'solved' OR ${status} = 'closed' ;;
    description: "True if tickets status is in 'solved' or 'closed'"
  }

  dimension: priority_rank {
    group_label: "Priority"
    type: string
    sql: case when ${priority_raw} = 'low' THEN 1
              when ${priority_raw} = 'normal' THEN 2
              when ${priority_raw} = 'high' THEN 3
              when ${priority_raw} = 'urgent' THEN 4
         else null end;;
    description: "Priority scale from 1 (Low) to 4 (Urgent)"
  }

  dimension: ticket_age_days_tier {
    group_label: "» Tickets"
    type: tier
    tiers: [0, 30, 60, 90]
    style: integer
    sql: ${days_open} ;;
    description: "Tiered ticket age in days"
  }

  dimension_group: open {
    type: duration
    sql_end: CURRENT_TIMESTAMP ;;
    sql_start: ${created_raw} ;;
    description: "Ticket Age - Time betweeen creation and current timestamp"
  }

  dimension: is_binance_ticket {
    group_label: "CX Dimensions"
    type: yesno
    sql: ${organization_id} = '5888207063953' or ${requester.email} ilike '%@binance.com' or ${first_ever_form_name} in ('Binance Client Support', 'Binance Employee Support') or ${tags} ilike 'binance_%' ;;
    drill_fields: [ticket_detail*]
    description: "Custom Filter to capture tickets coming from Binance Form, ticket has a binance tag or requester has a binance email"
  }


  dimension: standardised_custom_employee_country {
    group_label: "Country"
    type: string
    sql: case
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Aland Islands' then 'Åland Islands'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Bolivia' then 'Bolivia, Plurinational State of'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Cocos Islands' then 'Cocos (Keeling) Islands'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Czech Republic' then 'Czechia'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Laos' then 'Lao People''s Democratic Republic'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Moldova' then 'Moldova, Republic of'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Russia' then 'Russian Federation'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'South Korea' then 'Korea, Republic of'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Taiwan' then 'Taiwan, Province of China'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Tanzania' then 'Tanzania, United Republic of'
            when initcap(replace(${custom_employee_country},'_',' ')) = 'Venezuela' then 'Venezuela, Bolivarian Republic of'
            else initcap(replace(${custom_employee_country},'_',' '))
        end;;
    description: "Custom Standarized Employee Country field to align name gaps"
  }

  dimension: days_since_updated {
    group_label: "Processing Times"
    type: number
    sql: 1.00 * DATEDIFF(DAY, CURRENT_DATE(), ${last_updated_date})  ;;
    html: {% if value > 60 %}
            <div style="color: white; background-color: darkred; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
            <div style="color: black; background-color: yellow; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %}
      ;;
    description: "Custom calculation to get the time between current date & last status update"
  }

  dimension: hs_since_resolution_time_breach{
    group_label: "SLAs - TRT"
    label: "Calendar Hs Since TRT Breach"
    type: number
    sql: datediff(hour, ${resolution_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
    description: "Hs since Resolution Time SLA breach Timestamp occured"
  }

  dimension: days_since_resolution_time_breach {
    group_label: "SLAs - TRT"
    label: "Calendar Days Since TRT Breach"
    type: number
    sql: datediff(day, ${resolution_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
    description: "Days since Resolution Time SLA breach Timestamp occured"
  }

  dimension: hs_since_first_reply_time_breach {
    group_label: "SLAs - FRT"
    label: "Calendar Hs Since FRT Breach"
    type: number
    sql: datediff(hour, ${first_reply_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
    description: "Hs since First Reply Time SLA breach Timestamp occured"
  }

  dimension: days_since_first_reply_time_breach {
    group_label: "SLAs - FRT"
    label: "Calendar Days Since FRT Breach"
    type: number
    sql: datediff(day, ${first_reply_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
    description: "Days since First Reply Time SLA breach Timestamp occured"
  }

  dimension: hs_since_next_reply_time_breach {
    group_label: "SLAs - NRT"
    label: "Calendar Hs Since NRT Breach"
    type: number
    sql: datediff(hour, ${next_reply_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
    description: "Hs since Next Reply Time SLA breach Timestamp occured"
  }

  dimension: is_unreplied_ticket{
    group_label: "Comments - Public"
    label: "Agent - Is Ticket Unreplied?"
    type: yesno
    sql: case when ${tickets_history_fact.first_response_raw} is null then true else false end  ;;
    description: "True if a ticket has no response/comments"
  }

  dimension: was_resolution_or_frt_breached {
    label: "Was Resolution or FRT Breached?"
    group_label: "SLAs - TRT"
    type: yesno
    sql: ${was_resolution_time_sla_breached} = 'Yes' or ${was_first_reply_time_sla_breached} = 'Yes' ;;
    description: "True if First Reply Time or Resolution Time was breached at least once."
  }



  dimension: hours_between_ticket_breached_and_following_status_update {
    label: "TPT First Status Update after Breach Hs"
    group_label: "SLAs - Actions after Breach"
    type: number
    sql:  datediff(hours, ${requester_wait_time_breached_at_time}, ${first_status_update_after_breach_at_time})  ;;
    value_format_name: duration_hours
    description: "Total Processing Time: Total hs between ticket TPT breached and following status update."
  }

  dimension: are_hours_between_ticket_breached_and_following_status_update_less_24 {
    label: "TPT is First Status Update after Breach within 24hs?"
    group_label: "SLAs - Actions after Breach"
    type: yesno
    sql: (datediff(hours, ${requester_wait_time_breached_at_time}, ${first_status_update_after_breach_at_time})< 24) ;;
    description: "Total Processing Time: True if less than 24hs between ticket breached and following status update."
  }

  dimension: hours_between_ticket_breached_and_following_comment {
    label: "TPT First Comment after Breach Hs"
    group_label: "SLAs - Actions after Breach"
    type: number
    sql:  datediff(hours, ${requester_wait_time_breached_at_time}, ${first_comment_after_breach_at_time})  ;;
    value_format_name: duration_hours
    description: "Total Processing Time: Total hs between ticket TPT breached and following Comment."
  }

  dimension: are_hours_between_ticket_breached_and_following_comment_less_24 {
    label: "TPT  is First Comment after Breach within 24hs?"
    group_label: "SLAs - Actions after Breach"
    type: yesno
    sql: (datediff(hours, ${requester_wait_time_breached_at_time}, ${first_comment_after_breach_at_time})< 24) ;;
    description: "Total Processing Time: True if less than 24hs between ticket TPT breached and following Comment."
  }

  #### CUSTOM ESCALATION DIMENSIONS ####

  dimension: is_escalated_l1_to_l2 {
    group_label: "[NEW] Escalations from this ticket"
    type: yesno
    sql: ${direct_escalations} > 0 and ${is_l1_customer_support_ticket} = true;;
    description: "True if ticket was escalated from L1"
  }

  dimension: has_escalations {
    label: "Has Any Escalations?"
    group_label: "[NEW] Escalations from this ticket"
    type: yesno
    sql: ${direct_escalations} > 0 ;;
    description: "True if ticket was escalated to either ZD or Jira"
  }

  dimension: has_zd_escalations {
    label: "Has ZD Escalations?"
    group_label: "[NEW] Escalations from this ticket"
    type: yesno
    sql: ${direct_zd_escalations} > 0 ;;
    description: "True if ticket was escalated to Zendesk"
  }

  dimension: has_jira_escalations {
    label: "Has Jira Escalations?"
    group_label: "[NEW] Escalations from this ticket"
    type: yesno
    sql: ${direct_jira_escalations} > 0 ;;
    description: "True if ticket was escalated to Jira"
  }


  #### CUSTOM ABSORPTION DIMENSIONS ####

  dimension: is_absorbed{
    label: "Is Ticket Absorbed?"
    group_label: "Absorption"
    type: yesno
    sql: ${TABLE}.ticket_absorbed_by is not null;;
    description: "True if ticket is 'inbound',RC is not 'other__random/spam__random/spam' & doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed'
    Business Owner: Hamdy Mohamed."
  }

  dimension: is_absorbed_v2 {
    label: "Is Ticket Absorbed?"
    group_label: "Absorption V2"
    type: yesno
    sql: ${absorbed_by_level} is not null;;
    description: "True if ticket is 'inbound',RC is not 'other__random/spam__random/spam' & doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed'
    Business Owner: Hamdy Mohamed."
  }

  dimension: is_l1_absorbed{
    label: "Is Ticket L1 Absorbed?"
    group_label: "Absorption"
    type: yesno
    sql: ${TABLE}.ticket_absorbed_by = 'L1';;
    description: "True if ticket is 'inbound',RC is not 'other__random/spam__random/spam' , doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed', 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'escalated_to_fintech' and solved by groups categories ('L1 Support', 'L2 Support')
    Business Owner: Hamdy Mohamed."
  }

  dimension: is_l1_absorbed_v2 {
    label: "Is Ticket L1 Absorbed?"
    group_label: "Absorption V2"
    type: yesno
    sql: ${absorbed_by_level} = 'L1';;
    description: "True if ticket is 'inbound',RC is not 'other__random/spam__random/spam' , doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed', 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'escalated_to_fintech' and solved by groups categories ('L1 Support', 'L2 Support')
    Business Owner: Hamdy Mohamed."
  }

  dimension: is_l2_absorbed{
    label: "Is Ticket L2 Absorbed?"
    group_label: "Absorption"
    type: yesno
    sql: ${TABLE}.ticket_absorbed_by = 'L2';;
    description: "True if ticket is 'inbound',RC is not 'other__random/spam__random/spam' , has 'escalated_from_support' tag but doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed' and not solved by groups categories ('L1 Support', 'L2 Support')
    Business Owner: Hamdy Mohamed."
  }

  dimension: is_l2_absorbed_v2 {
    label: "Is Ticket L2 Absorbed?"
    group_label: "Absorption V2"
    type: yesno
    sql: ${absorbed_by_level} = 'L2';;
    description: "True if ticket is 'inbound',RC is not 'other__random/spam__random/spam' , has 'escalated_from_support' tag but doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed' and not solved by groups categories ('L1 Support', 'L2 Support')
    Business Owner: Hamdy Mohamed."
  }

  dimension: status_description_ordered {
    label: "Status Categories"
    group_label: "Status"
    type: string
    sql: case
            when ${status} = 'new' then '1) New - (no action has been taken)'
            when ${status} = 'open' then '2) Open - (assigned and in progress)'
            when ${status} = 'pending' then '3) Pending - (waiting for customer)'
            when ${status} = 'hold' then '4) On-hold - (waiting for deel/partner)'
            when ${status} = 'solved' then '5) Solved - (done)'
            when ${status} = 'closed' then '6) Closed - (closed after being solved)'
          end;;
    description: "Descriptive information about statuses with organized numerical order."
  }

  ### ### ### TIME SINCE LAST COMMENTS  ### ### ###

  dimension: hours_since_last_agent_public_comment {
    group_label: "Comments - Public"
    group_item_label: "Agent - Hs since Last Public Comment"
    type: number
    sql: datediff(minute, ${last_agent_public_comment_created_at_time}, current_timestamp()) / 60  ;;
    value_format_name: duration_hours
    description: "Hs elapsed between the last agent public comment and the current timestamp. This dimension helps measure the time gap since the most recent public comment made by an agent."
  }

  dimension: hours_since_last_requester_public_comment {
    group_label: "Comments - Public"
    group_item_label: "Requester - Hs since Last Public Comment"
    type: number
    sql: datediff(minute, ${last_requester_public_comment_created_at_time}, current_timestamp()) / 60  ;;
    value_format_name: duration_hours
    description: "Hs elapsed between the last requester public comment and the current timestamp. This dimension helps measure the time gap since the most recent public comment made by an requester."
  }

  dimension: hours_since_last_public_comment {
    group_label: "Comments - Public"
    group_item_label: "All UserTypes - Hs since Last Public Comment"
    type: number
    sql: datediff(minute, ${last_public_comment_created_at_raw}, current_timestamp()) / 60  ;;
    value_format_name: duration_hours
    description: "Hs elapsed between the last public comment and the current timestamp. This dimension helps measure the time gap since the most recent public comment made by an any user type."
  }

  dimension: days_since_last_agent_public_comment {
    group_label: "Comments - Public"
    group_item_label: "Agent - Days since Last Public Comment"
    type: number
    sql: ${hours_since_last_agent_public_comment} / 24  ;;
    value_format_name: duration_days
    description: "Days elapsed between the last agent public comment and the current timestamp. This dimension helps measure the time gap since the most recent public comment made by an agent."
  }

  dimension: days_since_last_requester_comment {
    group_label: "Comments - Public"
    group_item_label: "Requester - Days since Last Public Comment"
    type: number
    sql: ${hours_since_last_requester_public_comment} / 24  ;;
    value_format_name: duration_days
    description: "Days elapsed between the last requester public comment and the current timestamp. This dimension helps measure the time gap since the most recent public comment made by an requester."
  }

  dimension: days_since_last_public_comment {
    group_label: "Comments - Public"
    group_item_label: "All UserTypes - Days since Last Public Comment"
    type: number
    sql: ${hours_since_last_public_comment} / 24  ;;
    value_format_name: duration_days
    description: "Days elapsed between the last public comment and the current timestamp. This dimension helps measure the time gap since the most recent public comment made by an any user type."
  }

  dimension: hours_since_last_comment {
    group_label: "Comments - All(Public/Internal)"
    group_item_label: "All UserTypes - Hours since Last Comment"
    type: number
    sql: datediff(minute, ${last_comment_created_at_raw}, current_timestamp()) / 60  ;;
    value_format_name: duration_hours
    description: "Hs elapsed between the last Comment by any User Type (Agent or Requester) on the ticket, whether internal or public and the current timestamp. This dimension helps measure the time gap since the most recent comment made by an any user type."
  }

  dimension: days_since_last_comment {
    group_label: "Comments - All(Public/Internal)"
    group_item_label: "All UserTypes - Days since Last Comment"
    type: number
    sql: ${hours_since_last_comment} / 24  ;;
    value_format_name: duration_days
    description: "Days elapsed between the last Comment by any User Type (Agent or Requester) on the ticket, whether internal or public and the current timestamp. This dimension helps measure the time gap since the most recent comment made by an any user type."
  }

  dimension: minutes_spent_on_last_ticket_update {
    label: "Minutes Actioning Last Update"
    group_item_label: "Minutes - Last Update"
    group_label: "Actioned Time"
    type: number
    sql:${seconds_spent_on_last_ticket_update}/60.0 ;;
    value_format_name: duration_minutes
    description: "Number of minutes spent on the last ticket update"
  }

  dimension: total_minutes_spent_on_ticket {
    label: "Total Minutes Actioning Ticket"
    group_item_label: "Minutes - Total"
    group_label: "Actioned Time"
    type: number
    sql:${total_seconds_spent_on_ticket}/60.0 ;;
    value_format_name: duration_minutes
    description: "Total number of minutes spent on this ticket"
  }

  dimension: hours_spent_on_last_ticket_update {
    label: "Hours Actioning Last Update"
    group_item_label: "Hours - Last Update"
    group_label: "Actioned Time"
    type: number
    sql:${seconds_spent_on_last_ticket_update}/3600.0 ;;
    value_format_name: duration_hours
    description: "Number of hours spent on the last ticket update"
  }

  dimension: total_hours_spent_on_ticket {
    label: "Total Hours Actioning Ticket"
    group_item_label: "Hours - Total"
    group_label: "Actioned Time"
    type: number
    sql:${total_seconds_spent_on_ticket}/3600.0 ;;
    value_format_name: duration_hours
    description: "Total number of hours spent on this ticket"
  }

  dimension: days_spent_on_last_ticket_update {
    label: "Days Actioning Last Update"
    group_item_label: "Days - Last Update"
    group_label: "Actioned Time"
    type: number
    sql:${seconds_spent_on_last_ticket_update}/86400.0 ;;
    value_format_name: duration_days
    description: "Number of days spent on the last ticket update"
  }

  dimension: total_days_spent_on_ticket {
    label: "Total Days Actioning Ticket"
    group_item_label: "Days - Total"
    group_label: "Actioned Time"
    type: number
    sql:${total_seconds_spent_on_ticket}/86400.0 ;;
    value_format_name: duration_days
    description: "Total number of days spent on this ticket"
  }

  #### TIME TO X fields ####

  dimension: trt_start_timestamp {
    label: "TRT Started At"
    group_label: "DEPRECATED SLAS"
    type: date_time
    sql:
        case
            when ${has_scheduled_call_tag} or ${via_channel} = 'calcom'
              then ${tickets_history_fact.first_open_raw}
            else ${created_raw}
        end;;
    hidden: yes
    description: "TRT start timestamp. Normally this is the ticket created timestamp, but for scheduled calls this is timestamp that the last (non cancelled) Calcom booking linked to the ticket started"
  }

  ######## SLAs - Timer Dimensions ########

  #### Requester Wait Time ####

  dimension: requester_wait_time_business_minutes {
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Business Minutes"
    type: number
    sql: ${requester_wait_time_business_seconds}/60 ;;
    description: "Total time spent working on a ticket, excluding weekends. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    value_format_name: decimal_2
  }

  dimension: requester_wait_time_calendar_minutes {
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Calendar Minutes"
    type: number
    sql: ${requester_wait_time_calendar_seconds}/60 ;;
    description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    value_format_name: decimal_2
  }

  dimension: requester_wait_time_business_hours {
    label: "TPT Business Hours"
    group_item_label: "Business Hours"
    group_label: "SLAs - TPT (excluding pending and solved)"
    type: number
    sql: ${requester_wait_time_business_minutes}/60.0 ;;
    description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    value_format: "0.00"
  }

  dimension: requester_wait_time_calendar_hours {
    label: "TPT Calendar Hours"
    group_item_label: "Calendar Hours"
    group_label: "SLAs - TPT (excluding pending and solved)"
    type: number
    sql: ${requester_wait_time_calendar_minutes}/60.0 ;;
    description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
  }

  #### Agent Work Time ####

  dimension: agent_work_time_business_minutes {
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Business Minutes"
    type: number
    sql: ${agent_work_time_business_seconds}/60 ;;
    description: "Total time spent working on a ticket, excluding weekends. Time from ticket created until finally solved. Excluding time spent in solved, hold and pending. If ticket is not in solved/closed then this is null."
    value_format_name: decimal_2
  }

  dimension: agent_work_time_calendar_minutes {
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Calendar Minutes"
    type: number
    sql: ${agent_work_time_calendar_seconds}/60 ;;
    description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved, hold and pending. If ticket is not in solved/closed then this is null."
    value_format_name: decimal_2
  }

  dimension: agent_work_time_business_hours {
    label: "Open/New Business Hours"
    group_item_label: "Business Hours"
    group_label: "SLAs - Actionable Time (Open/New)"
    type: number
    sql: ${agent_work_time_business_minutes}/60.0 ;;
    description: "Total business time spent working on a ticket, excluding weekends. Time spent in Open or New status. If ticket is not in solved/closed then this is null."
    value_format: "0.00"
  }

  dimension: agent_work_time_calendar_hours {
    label: "Open/New Calendar Hours"
    group_item_label: "Calendar Hours"
    group_label: "SLAs - Actionable Time (Open/New)"
    type: number
    sql: ${agent_work_time_calendar_minutes}/60.0 ;;
    description: "Total time spent working on a ticket. Time spent in Open or New status. If ticket is not in solved/closed then this is null."
    value_format: "0.00"
  }

  #### Periodic Wait Time ####

  dimension: avg_periodic_update_time_business_minutes {
    group_label: "SLAs - Periodic Update"
    group_item_label: "Avg Business Minutes per Ticket"
    type: number
    sql: ${avg_periodic_update_time_business_seconds}/60 ;;
    description: "Average Minutes spent in SLA Response, excluding weekends."
    value_format_name: decimal_2
  }

  dimension: avg_periodic_update_time_calendar_minutes {
    group_label: "SLAs - Periodic Update"
    group_item_label: "Avg Calendar Minutes per Ticket"
    type: number
    sql: ${avg_periodic_update_time_calendar_seconds}/60 ;;
    description: "Average Minutes spent in SLA Response."
    value_format_name: decimal_2
  }

  #### First Reply Time ####

  dimension: first_reply_time_business_minutes {
    group_label: "SLAs - FRT"
    group_item_label: "Business Minutes"
    type: number
    sql: ${first_reply_time_business_seconds}/60 ;;
    description: "In general, this is the time from ticket creation to first public comment from an agent excluding weekends."
    value_format_name: decimal_2
  }

  dimension: first_reply_time_calendar_minutes {
    group_label: "SLAs - FRT"
    group_item_label: "Calendar Minutes"
    type: number
    sql: ${first_reply_time_calendar_seconds}/60 ;;
    description: "In general, this is the time from ticket creation to first public comment from an agent."
    value_format_name: decimal_2
  }

  dimension: first_reply_time_business_hours {
    group_item_label: "Business Hours"
    type: number
    sql: ${first_reply_time_business_minutes}/60.0 ;;
    group_label: "SLAs - FRT"
    description: "Business hours until first response."
    value_format: "0.00"
  }

  dimension: first_reply_time_calendar_hours {
    group_item_label: "Calendar Hours"
    type: number
    sql: ${first_reply_time_calendar_minutes}/60.0 ;;
    group_label: "SLAs - FRT"
    description: "Calendar hours until first response."
    value_format: "0.00"
  }

  dimension: first_reply_time_business_days {
    group_item_label: "Business Days"
    type: number
    sql: ${first_reply_time_business_minutes}/1440.0 ;;
    group_label: "SLAs - FRT"
    description: "Business days until first response."
    value_format: "0.00"
  }

  dimension: first_reply_time_calendar_days {
    group_item_label: "Calendar Days"
    type: number
    sql: ${first_reply_time_calendar_minutes}/1440.0 ;;
    group_label: "SLAs - FRT"
    description: "Calendar days until first response."
    value_format: "0.00"
  }

  dimension: first_reply_time_calendar_minutes_seconds {
    group_item_label: "Calendar HH:MM:SS"
    type: number
    sql: ${first_reply_time_calendar_seconds}/86400.0 ;;
    group_label: "SLAs - FRT"
    description: "Time taken to first response in hh:mm:ss format"
    value_format: "[hh]:mm:ss"
  }

  #### Resolution Time ####

  dimension: resolution_time_business_minutes {
    group_item_label: "Business Minutes"
    group_label: "SLAs - TRT"
    type: number
    sql: ${resolution_time_business_seconds}/60 ;;
    description: "Total time to solve a ticket, excluding weekends. Time from ticket created until the last time it was moved to solved. Excluding time spend in solved ticket status. If ticket is not in solved/closed then this is null."
    value_format_name: decimal_2
  }

  dimension: resolution_time_calendar_minutes {
    group_item_label: "Calendar Minutes"
    group_label: "SLAs - TRT"
    type: number
    sql: ${resolution_time_calendar_seconds}/60 ;;
    description: "Total time to solve a ticket. Time from ticket created until the last time it was moved to solved. Excluding time spend in solved ticket status. If ticket is not in solved/closed then this is null."
    value_format_name: decimal_2
  }

  dimension: resolution_time_business_days {
    type: number
    sql: ${resolution_time_business_minutes}/1440.0 ;;
    group_label: "SLAs - TRT"
    description: "Business days taken for the ticket to be resolved. Days between ticket creation & solved (excluding time spent in solved)"
    value_format: "0.00"
  }

  dimension: resolution_time_calendar_days {
    type: number
    sql: ${resolution_time_calendar_minutes}/1440.0 ;;
    group_label: "SLAs - TRT"
    description: "Business days taken for the ticket to be resolved. Days between ticket creation & solved (excluding time spent in solved)"
    value_format: "0.00"
  }

  dimension: resolution_time_business_hours {
    label: "TRT Business Hours"
    group_item_label: "Business Hours"
    group_label: "SLAs - TRT"
    type: number
    sql: ${resolution_time_business_minutes}/60.0 ;;
    description: "Business hours taken to solve the ticket, excluding weekends and time spent in solved"
    value_format: "0.00"
  }

  dimension: resolution_time_calendar_hours {
    label: "TRT Calendar Hours"
    group_item_label: "Calendar Hours"
    group_label: "SLAs - TRT"
    type: number
    sql: ${resolution_time_calendar_minutes}/60.0 ;;
    description: "Calendar hours taken to solve the ticket, excluding weekends and time spent in solved"
    value_format: "0.00"
  }

  dimension: resolution_time_calendar_minutes_seconds {
    label: "TRT Calendar Hours"
    group_item_label: "Calendar [hh:mm:ss]"
    group_label: "SLAs - TRT"
    type: number
    sql: ${resolution_time_calendar_minutes}/86400.0 ;;
    description: "Calendar hours taken to solve the ticket, excluding weekends and time spent in solved"
    value_format: "[hh]:mm:ss"
  }

  #### Next Reply Time ####

  dimension: avg_next_reply_time_business_minutes {
    group_item_label: "Avg Business Minutes per Ticket"
    label: "Avg NRT Business Minutes per Ticket"
    group_label: "SLAs - NRT"
    type: number
    sql: ${avg_next_reply_time_business_seconds}/60 ;;
    description: "Average next reply time across the ticket, excluding weekends. NRT is defined as time between oldest unanswered customer comment and the next public comment from an agent."
    value_format_name: decimal_2
  }

  dimension: avg_next_reply_time_calendar_minutes {
    group_item_label: "Avg Calendar Minutes per Ticket"
    label: "Avg NRT Calendar Minutes per Ticket"
    group_label: "SLAs - NRT"
    type: number
    sql: ${avg_next_reply_time_calendar_seconds}/60 ;;
    description: "Average next reply time across the ticket, in calendar minutes. NRT is defined as time between oldest unanswered customer comment and the next public comment from an agent."
  }

  #### Speed of Answer ####

  dimension: speed_of_answer_business_minutes {
    label: "Speed of Answer Business Minutes"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Business Minutes"
    type: number
    sql: ${speed_of_answer_business_seconds}/60.0 ;;
    description: "Minutes from first assignment to first agent response, excluding weekends."
  }

  dimension: speed_of_answer_business_hours {
    label: "Speed of Answer Business Hours"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Business Hours"
    type: number
    sql: ${speed_of_answer_business_seconds}/3600.0 ;;
    description: "Hours from first assignment to first agent response, excluding weekends."
  }

  dimension: minutes_to_first_assigment {
    label: "First Assignment Calendar Minutes"
    group_label: "SLAs - First Assignment"
    group_item_label: "Calendar Minutes"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(minute, ${created_raw}, ${tickets_history_fact.initially_assigned_raw}) ;;
    description: "Minutes between ticket creation & 1st Assignement"
  }

  dimension: seconds_to_first_assigment {
    label: "First Assignment Calendar Seconds"
    group_label: "SLAs - First Assignment"
    group_item_label: "Calendar Seconds"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(seconds, ${created_raw}, ${tickets_history_fact.initially_assigned_raw}) ;;
    description: "Seconds between ticket creation & 1st Assignement"
  }

  dimension: minutes_seconds_to_first_assigment {
    label: "First Assignment Calendar [hh]:mm:ss"
    group_label: "SLAs - First Assignment"
    group_item_label: "Calendar [hh]:mm:ss"
    type: number
    value_format: "[hh]:mm:ss"
    sql: (1.00 * TIMESTAMPDIFF(seconds, ${created_time},  ${tickets_history_fact.initially_assigned_time}) )/ 86400.0;;
    description: "Time between ticket creation & 1st Assignement"
  }

  dimension: minutes_between_first_assigment_and_first_response {
    label: "Speed of Answer Calendar Minutes"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Calendar Minutes"
    type: number
    sql: case when (1.00 * TIMESTAMPDIFF(millisecond, ${tickets_history_fact.initially_assigned_raw},  ${tickets_history_fact.first_response_raw}) >= 0)
          then (1.00 * TIMESTAMPDIFF(minute, ${tickets_history_fact.initially_assigned_raw},  ${tickets_history_fact.first_response_raw}))
          else 0
          end;;
    description: "Minutes between ticket 1st Assignement & FRT"
  }

  dimension: seconds_between_first_assigment_and_first_response {
    label: "Speed of Answer Calendar Seconds"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Calendar Seconds"
    type: number
    sql: case when (1.00 * TIMESTAMPDIFF(millisecond, ${tickets_history_fact.initially_assigned_raw},  ${tickets_history_fact.first_response_raw}) >= 0)
          then (1.00 * TIMESTAMPDIFF(seconds, ${tickets_history_fact.initially_assigned_raw},  ${tickets_history_fact.first_response_raw}))
          else 0
          end;;
    description: "Seconds between ticket 1st Assignement & FRT"
  }

  dimension: minutes_seconds_between_first_assigment_and_first_response {
    label: "Speed of Answer Calendar [hh]:mm:ss"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Calendar [hh]:mm:ss"
    type: number
    value_format: "[hh]:mm:ss"
    sql: case when (1.00 * TIMESTAMPDIFF(seconds, ${tickets_history_fact.initially_assigned_raw},  ${tickets_history_fact.first_response_raw})/ 86400.0 >= 0)
          then (1.00 * TIMESTAMPDIFF(seconds, ${tickets_history_fact.initially_assigned_raw},  ${tickets_history_fact.first_response_raw})/ 86400.0)
          else 0
          end;;
    description: "Time between ticket 1st Assignement & FRT"
  }

  dimension: is_tpt_less_24 {
    label: "Is TPT less than 24hs?"
    group_label: "SLAs - TPT (excluding pending and solved)"
    type: yesno
    sql: ${requester_wait_time_calendar_hours} <= 24;;
    description: "Total Processing Time: Hs between ticket Creation & Solved excluding pending status & temporary inbetween Solved status until the ticket was finally Solved are less than 24hs"
  }


  ######## Calculation for CSM Inboxes

  #dimension: csm_minutes_to_first_response {
  #  group_label: "CS Ops dimensions"
  #  type: number
  #  #value_format: "0.00"
  #  sql: 1.00 * TIMESTAMPDIFF(minute,${created_raw}, ${tickets_history_fact.first_response_raw}) ;;
  #  description: "Minutes between ticket received & CSM FRT"
  #}

  #dimension: csm_minutes_seconds_to_first_response {
  #  group_label: "CS Ops dimensions"
  #  type: number
  #  value_format: "[hh]:mm:ss"
  #  sql: 1.00 * TIMESTAMPDIFF(seconds,${created_raw},${tickets_history_fact.first_response_raw})/ 86400.0 ;;
  #  description: "Time between ticket received & CSM FRT"
  #}

  #dimension: csm_hours_to_first_response {
  #  group_label: "CS Ops dimensions"
  #  type: number
  #  sql: 1.00 * TIMESTAMPDIFF(hour,${created_raw},${tickets_history_fact.first_response_raw}) ;;
  #  description: "Hs between ticket received & CSM FRT"
  #}

  ##############################

  dimension: is_hold {
    label: "Is on Hold?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'hold' ;;
    drill_fields: [ticket_detail*]
    description: "True if ticket is currently in 'hold' status"
  }

  dimension: is_pending {
    label: "Is Pending?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'pending' ;;
    drill_fields: [ticket_detail*]
    description: "True if ticket is currently in 'pending' status"
  }

  dimension: is_new {
    label: "Is New?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'new' ;;
    drill_fields: [ticket_detail*]
    description: "True if ticket is currently in 'new' status"
  }

  dimension: is_open {
    label: "Is Open?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'open' ;;
    drill_fields: [ticket_detail*]
    description: "True if ticket is currently in 'open' status"
  }

  dimension: is_closed {
    label: "Is Closed?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'closed' ;;
    drill_fields: [ticket_detail*]
    description: "True if ticket is currently in 'closed' status"
  }

  dimension: is_deleted {
    label: "Is Deleted?"
    group_label: "Status"
    type: yesno
    sql: ${status} = 'deleted' ;;
    drill_fields: [ticket_detail*]
    description: "True if ticket is currently in 'deleted' status"
  }

# dimension: hours_between_escalated_to_l2_support_and_first_solved {
#   hidden: yes
#   label: "Minutes between Ticket escalated to L2 Support and First Solved"
#   type: number
#   sql:  datediff(hours, ${l1_escalated_to_l2_support_at_raw},  ${first_solved_after_escalated_to_l2_support_at_raw})  ;;
#   value_format_name: duration_hours
#   drill_fields: [autoclosed_detail*]
#   description: "Total hs between escalated to L2 support and 1st solved."
# }
#
  dimension: has_ai_sentiment_and_negative_sentiment_tag{
    group_label: "Tags"
    label: "Has AI-Sentiment & Negative Sentiment Tags?"
    type: yesno
    sql: ${has_ai_sentiment_tag} = true and ${has_negative_sentiment_tag} = true;;
    description: "True if ticket was has both tags: 'ai-sentiment' & 'negative_sentiment'."
  }

############################################################################################
  #          Fields (both dimensions and measures) FOR CS OPS NORAH      #
  ############################################################################################

  dimension: is_internal_help_ticket {
    label: "Is Internal Help Ticket?"
    group_label: "Internal Help"
    type: yesno
    sql: ${form_name} = "Support Internal requests" ;;
  }

  measure: count_requested_internal_help_tickets {
    label: "Count Internal Help Requested Tickets (any Type)"
    group_label: "Internal Help"
    type: count_distinct
    sql: ${id};;
    filters: [is_internal_help_ticket: "Yes"]
    drill_fields: [ticket_detail*]
    description: "Count Internal Help Requested Tickets (indicated by using 'Support Internal request' form"
  }

  measure: count_requested_internal_help_assistance_tickets {
    label: "Count Internal Help Assistance Requested Tickets "
    group_label: "Internal Help"
    type: count_distinct
    sql: ${id};;
    filters: {
      field: support_internal_help_request_type
      value: "assistance_request"
    }
    drill_fields: [tickets.ticket_link]
    description: "Count Internal tickets where Help Requested was of type 'assistance_request'"
  }

  measure: agent_assistance_rate {
    label: "Assistance Rate %"
    group_label: "Internal Help"
    type: number
    value_format: "0.00\%"
    sql: ${count_requested_internal_help_assistance_tickets}/nullif(${count_distinct_tickets},0) * 100;;
    drill_fields: [count_requested_internal_help_assistance_tickets, count_distinct_tickets]
    description: "Internal Assistance help tickets an agent raises compared to the amount of tickets they handle"
  }

  measure: agent_help_requested_rate {
    label: "Help Requested Rate %"
    group_label: "Internal Help"
    type: number
    value_format: "0.00\%"
    sql: ${count_requested_internal_help_tickets}/nullif(${count_distinct_tickets},0) * 100;;
    drill_fields: [count_requested_internal_help_assistance_tickets, count_distinct_tickets]
    description: "Internal help tickets (any Type) an agent raises compared to the amount of tickets they handle"
  }

  dimension_group: initially_assigned{
    group_label: "CX Dimensions"
    #hidden:  yes
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time
    ]
    sql: ${tickets_history_fact.initially_assigned_raw} ;;
    description: "Time when agent was initially assigned."
  }

  dimension_group: first_status_update_by_agent{
    group_label: "CX Dimensions"
    #hidden:  yes
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time
    ]
    sql: ${tickets_history_fact.first_updated_status_raw} ;;
    description: "Time when status was updated from 'open' status for the first time."
  }

  dimension: minutes_to_first_status_update {
    group_label: "CX Dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(minute, ${initially_assigned_raw}, ${first_status_update_by_agent_raw}) ;;
    description: "Time in minutes from ticket being assigned to CX to first  status change."
  }

  dimension: hours_to_first_status_update {
    group_label: "CX Dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(hour, ${initially_assigned_raw}, ${first_status_update_by_agent_raw}) ;;
    description: "Time in minutes from ticket being assigned to CX to first  status change."
  }

  measure: count_distinct_created_dates {
    label: "Count Distinct Created Dates"
    group_label: "Count"
    type: count_distinct
    sql: ${created_date} ;;
    drill_fields: [ticket_link, created_date ]
    description: "Count distinct Dates of tickets created"
  }


##############################################################
#          DIMENSIONS FOR EMPLOYEE EXPERIENCE DASHBOARD.     #
##############################################################

  dimension_group: ex_created_or_escalated {
    group_label: "HRX dimensions"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${created_raw} ;;
    description: "Date of ticket being created directly for EX team or escalated to EX team."
  }

  dimension_group: ex_resolution {
    group_label: "HRX dimensions"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: coalesce(${tickets_history_fact.solved_raw},${tickets_history_fact.closed_raw}) ;;
    description: "Date of ticket being solved or closed without solving."
  }

  dimension_group: ex_first_resolution {
    group_label: "First Solve"
    label: "First Solved At"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: coalesce(${tickets_history_fact.first_solved_raw},${tickets_history_fact.first_closed_raw}) ;;
    description: "Date of ticket being solved or closed for the first time."
  }

  dimension_group: ex_first_response {
    group_label: "HRX dimensions"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${tickets_history_fact.first_response_raw} ;;
    description: "Date of first response from EX specialist."
  }

  dimension_group: ex_first_assigned {
    group_label: "HRX dimensions"
    type: time
    datatype: timestamp
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${tickets_history_fact.initially_assigned_raw} ;;
    description: "Date of ticket being assigned for the first time to EX agent."
  }

## Time zone converted milestones

  dimension_group: assignee_timezone_ticket_created_at {
    label: "TZ Ticket Created"
    group_label: "Assignee Timezone conversions"
    type: time
    datatype: timestamp
    timeframes: [
      time,
      hour_of_day
    ]
    sql: convert_timezone(${assignee.standard_timezone}, ${tickets.created_raw}) ;;
    description: "Time when the ticket was created in the timezone of the current assignee"
  }

  dimension_group: assignee_timezone_initially_assigned_at {
    label: "TZ Initially Assigned"
    group_label: "Assignee Timezone conversions"
    type: time
    datatype: timestamp
    timeframes: [
      time,
      hour_of_day
    ]
    sql: convert_timezone(${assignee.standard_timezone}, ${tickets_history_fact.initially_assigned_raw}) ;;
    description: "Time when the ticket was initially assigned in the timezone of the current assignee"
  }

  dimension_group: assignee_timezone_solved_at {
    label: "TZ Solved"
    group_label: "Assignee Timezone conversions"
    type: time
    datatype: timestamp
    timeframes: [
      time,
      hour_of_day
    ]
    sql: convert_timezone(${assignee.standard_timezone}, ${tickets_history_fact.solved_raw}) ;;
    description: "Time when the ticket was solved in the timezone of the current assignee"
  }

  dimension_group: assignee_timezone_first_response_at {
    label: "TZ First Response"
    group_label: "Assignee Timezone conversions"
    type: time
    datatype: timestamp
    timeframes: [
      time,
      hour_of_day
    ]
    sql: convert_timezone(${assignee.standard_timezone}, ${tickets_history_fact.first_response_raw}) ;;
    description: "Time when the ticket was first responded to in the timezone of the current assignee"
  }


  ################################################################################################


  #}

##################
#---MEASURES. ---#
##################

#{

  measure: count {
    label: "Count Tickets"
    group_label: "Count"
    type: count
    drill_fields: [ticket_detail*]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=tickets.time_from_created_to_now_business_hours+desc"}
    link: {label: "Side Escalated Ticket Detail"  url: "{{ side_escalated_tickets._link }}&sorts=tickets.time_from_created_to_now_business_hours+desc"}
  }

  measure: count_percent {
    label: "Count & %"
    group_label: "Count"
    type: percent_of_total
    sql: ${count} ;;
    drill_fields: [ticket_detail*]
    description: "Displays the count & percent"
  }

  measure: count_and_percentage_hovering {
    label: "Count & % (Hover)"
    group_label: "Count"
    type: count
    drill_fields: [ticket_detail*]
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    description: "Displays the count & shows percent when is hovered"
  }

  measure: count_distinct_tickets {
    label: "Count Distinct Tickets"
    group_label: "Count"
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [ticket_detail*]
    description: "Count distinct tickets IDs"
  }

  measure: count_pending_tickets {
    label: "Count Pending"
    group_label: "Status"
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: is_pending
      value: "Yes"
    }
    description: "Count tickets currently in 'pending' status"
  }

  measure: count_new_tickets {
    label: "Count New"
    group_label: "Status"
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: is_new
      value: "Yes"
    }
    description: "Count tickets currently in 'new' status"
  }

  measure: count_tickets_on_hold {
    label: "Count Hold"
    group_label: "Status"
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: is_hold
      value: "Yes"
    }
    description: "Count tickets currently in 'hold' status"
  }

  measure: count_open_tickets {
    label: "Count Open"
    group_label: "Status"
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: is_open
      value: "Yes"
    }
    description: "Count tickets currently in 'open' status"
  }

  measure: count_solved_tickets {
    label: "Count Solved"
    group_label: "Status"
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    description: "Count tickets currently in 'solved' status"
  }

  measure: count_closed_tickets {
    label: "Count Closed"
    group_label: "Status"
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: tickets.is_closed
      value: "Yes"
    }
    description: "Count tickets currently in 'closed' status"
  }

  measure: count_solved_escalated_tickets {
    group_label: "Status"
    type: count
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [ticket_detail*]
    description: "Count tickets in 'solved' status that have any of the CX Escalated tags: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'escalated_to_fintech', 'l2_slack_consult', , 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx'"
  }

  measure: count_solved_not_escalated_tickets {
    group_label: "Status"
    type: count
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [ticket_detail*]
    description: "Count tickets in 'solved' status that don't have any of the CX Escalated tags: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'escalated_to_fintech', 'l2_slack_consult', , 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx'"
  }

  measure: count_not_solved_tickets {
    group_label: "Status"
    type: count
    filters: [is_solved: "No"]
    drill_fields: [ticket_detail*]
    description: "Count tickets not in 'solved' status"
  }

  measure: first_resolution_rate {
    label: "FRR - First Resolution Rate"
    group_label: "CX measures"
    type: number
    value_format: "0.00%"
    sql: ${count_solved_not_escalated_tickets} / (${count_solved_escalated_tickets} + ${count_solved_not_escalated_tickets} + ${count_not_solved_tickets});;
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets in 'solved' status with no Escalated by CX tags: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'escalated_to_fintech', 'l2_slack_consult', , 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx'"
  }


  ######### SLAs - Embedded ######################

  ######### SLA Breaches by Ticket Count ############

  measure: count_resolution_time_sla_breached_tickets {
    label: "Resolution Time Breach Count"
    group_label: "SLAs - TRT"
    group_item_label: "Breached Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [was_resolution_time_sla_breached: "yes"]
    description: "Count Tickets with 'resolution time' SLA breached at least once"
  }

  measure: count_requester_wait_time_sla_breached_tickets {
    label: "TPT (excl pending, solved) Breach Ticket Count"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Breached Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [was_requester_wait_time_sla_breached: "yes"]
    description: "Count Tickets with 'requester wait time' SLA breached at least once"
  }

  measure: count_first_reply_time_sla_breached_tickets {
    label: "FRT Breach Ticket Count"
    group_label: "SLAs - FRT"
    group_item_label: "Breached Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [was_first_reply_time_sla_breached: "yes"]
    description: "Count Tickets with 'first reply time' SLA breached at least once"
  }

  measure: count_next_reply_time_sla_breached_tickets {
    label: "NRT Breach Ticket Count"
    group_label: "SLAs - NRT"
    group_item_label: "Breached Tickets"
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [breached_at_detail*]
    filters: [was_next_reply_time_sla_breached: "Yes"]
    description: "Count Tickets with 'next reply time' SLA breached at least once"
  }

  measure: count_agent_work_time_sla_breached_tickets {
    label: "Open/New Time Breach Ticket Count"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Breached Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [was_agent_work_time_sla_breached: "yes"]
    description: "Count Tickets with 'first reply time' SLA breached at least once"
  }

  measure: count_periodic_update_time_sla_breached_tickets {
    label: "Periodic Update Breach Ticket Count"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Breached Tickets"
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [breached_at_detail*]
    filters: [was_periodic_update_time_sla_breached: "Yes"]
    description: "Count Tickets with 'periodic update time' SLA breached at least once"
  }

  ######### SLA Breaches ############

  measure: count_next_reply_time_sla_breaches {
    label: "NRT Breach Ticket Count"
    group_label: "SLAs - NRT"
    group_item_label: "Breach Instances"
    type: sum
    sql: ${next_reply_time_sla_breaches} ;;
    drill_fields: [breached_at_detail*]
    description: "Count total 'next reply time' SLA Breaches"
  }

  measure: count_periodic_update_time_sla_breaches {
    label: "Periodic Update Breach Ticket Count"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Breach Instances"
    type: sum
    sql: ${periodic_update_time_sla_breaches} ;;
    drill_fields: [breached_at_detail*]
    description: "Count total 'periodic update time' SLA Breaches"
  }

  ######### SLA Instances by Ticket Count ############

  measure: count_resolution_time_sla_tickets {
    label: "Resolution Time SLA Ticket Count"
    group_label: "SLAs - TRT"
    group_item_label: "SLA Applied Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [resolution_time_sla_instances: "> 0"]
    description: "Count Tickets with 'resolution time' SLA applied"
  }

  measure: count_requester_wait_time_sla_tickets {
    label: "Requester Wait Time SLA Ticket Count"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "SLA Applied Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [requester_wait_time_sla_instances: "> 0"]
    description: "Count Tickets with 'requester wait time' SLA applied"
  }

  measure: count_first_reply_time_sla_tickets {
    label: "FRT SLA Ticket Count"
    group_label: "SLAs - FRT"
    group_item_label: "SLA Applied Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [first_reply_time_sla_instances: "> 0"]
    description: "Count Tickets with 'first reply time' SLA applied"
  }

  measure: count_next_reply_time_sla_tickets {
    label: "NRT SLA Ticket Count"
    group_label: "SLAs - NRT"
    group_item_label: "SLA Applied Tickets"
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [breached_at_detail*]
    filters: [next_reply_time_sla_instances: "> 0"]
    description: "Count Tickets with 'next reply time' SLA applied"
  }

  measure: count_agent_work_time_sla_tickets {
    label: "Open/New Time SLA Ticket Count"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "SLA Applied Tickets"
    type: count_distinct
    drill_fields: [breached_at_detail*]
    sql: ${id} ;;
    filters: [agent_work_time_sla_instances: "> 0"]
    description: "Count Tickets with 'first reply time' SLA applied"
  }

  measure: count_periodic_update_time_sla_tickets {
    label: "Periodic Update SLA Ticket Count"
    group_label: "SLAs - Periodic Update"
    group_item_label: "SLA Applied Tickets"
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [breached_at_detail*]
    filters: [periodic_update_time_sla_instances: "> 0"]
    description: "Count Tickets with 'next reply time' SLA applied"
  }

  ######### SLA by Instances ############

  measure: count_next_reply_time_sla_instances {
    label: "NRT Instances Count"
    group_label: "SLAs - NRT"
    group_item_label: "Applied Instances Count"
    type: sum
    sql:  ${next_reply_time_sla_instances} ;;
    drill_fields: [sla_next_reply_detail*]
    description: "Count each Instance in a Ticket where 'next reply time' SLA was applied"
  }

  measure: count_periodic_update_time_sla_instances {
    label: "Periodic Update Time Instances Count"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Applied Instances Count"
    type: sum
    sql:  ${periodic_update_time_sla_breaches} ;;
    drill_fields: [sla_periodic_update_time_detail*]
    description: "Count each Instance in a Ticket where 'periodic update time' SLA was breached"
  }

  ######### SLA Instances Breach % ############

  measure: pct_next_reply_time_sla_instances_breach {
    label: "Next Reply Instances Breach %"
    group_label: "SLAs - NRT"
    group_item_label: "Instances Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_next_reply_time_sla_breaches}/nullif(${count_next_reply_time_sla_instances},0) * 100 ;;
    drill_fields: [sla_next_reply_detail*]
    description: "Percentage of Instances in a Ticket where 'next reply time' SLA was breached"
  }

  measure: pct_periodic_update_time_sla_instances_breach {
    label: "Periodic Update Time Instances Breach %"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Instances Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_periodic_update_time_sla_breaches}/nullif(${count_periodic_update_time_sla_instances},0) * 100 ;;
    drill_fields: [sla_periodic_update_time_detail*]
    description: "Percentage of Instances in a Ticket where 'periodic update time' SLA was breached"
  }

  ######### SLA Ticket Breach % ############

  measure: pct_next_reply_time_sla_tickets_breach {
    label: "Next Reply Tickets Breach %"
    group_label: "SLAs - NRT"
    group_item_label: "Tickets Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_next_reply_time_sla_breached_tickets}/nullif(${count_next_reply_time_sla_tickets},0) * 100 ;;
    drill_fields: [sla_next_reply_detail*]
    description: "Percentage of Tickets where 'next reply time' SLA was applied and breached"
  }

  measure: pct_periodic_update_time_sla_tickets_breach {
    label: "Periodic Update Time Tickets Breach %"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Tickets Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_periodic_update_time_sla_breached_tickets}/nullif(${count_periodic_update_time_sla_tickets},0) * 100 ;;
    drill_fields: [sla_periodic_update_time_detail*]
    description: "Percentage of Tickets where 'periodic update time' SLA was applied and breached"
  }

  measure: pct_agent_work_time_sla_tickets_breach {
    label: "Open/New Time Tickets Breach %"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Tickets Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_agent_work_time_sla_breached_tickets}/nullif(${count_agent_work_time_sla_tickets},0) * 100 ;;
    drill_fields: [sla_agent_work_time_detail*]
    description: "Percentage of Tickets where 'agent work time' SLA was applied and breached"
  }

  measure: pct_requester_wait_time_sla_tickets_breach {
    label: "TPT (excl pending, solved) Tickets Breach %"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Tickets Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_requester_wait_time_sla_breached_tickets}/nullif(${count_requester_wait_time_sla_tickets},0) * 100 ;;
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Percentage of Tickets where 'requester wait time' SLA was applied and breached"
  }

  measure: pct_first_reply_time_sla_tickets_breach {
    label: "FRT Tickets Breach %"
    group_label: "SLAs - FRT"
    group_item_label: "Tickets Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_first_reply_time_sla_breached_tickets}/nullif(${count_first_reply_time_sla_tickets},0) * 100 ;;
    drill_fields: [sla_first_reply_detail*]
    description: "Percentage of Tickets where 'first reply time' SLA was applied and breached"
  }

  measure: pct_resolution_time_sla_tickets_breach {
    label: "TRT Tickets Breach %"
    group_label: "SLAs - TRT"
    group_item_label: "Tickets Breach %"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_resolution_time_sla_breached_tickets}/nullif(${count_resolution_time_sla_tickets},0) * 100 ;;
    drill_fields: [sla_resolution_detail*]
    description: "Percentage of Tickets where 'resolution time' SLA was applied and breached"
  }

  ######### SLA Instances Adherence % ############

  measure: pct_periodic_update_time_sla_instances_adherence {
    label: "Periodic Update Time Instances Adherence %"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Instances Adherence %"
    value_format: "0.00\%"
    type: number
    sql: 100 - ${pct_periodic_update_time_sla_instances_breach} ;;
    drill_fields: [sla_periodic_update_time_detail*]
    description: "Percentage of Instances in a Ticket where 'periodic update time' SLA was not breached"
  }

  measure: pct_next_reply_time_sla_instances_adherence {
    label: "Next Reply Instances Adherence %"
    group_label: "SLAs - NRT"
    group_item_label: "Instances Adherence %"
    value_format: "0.00\%"
    type: number
    sql: 100 - ${pct_next_reply_time_sla_instances_breach};;
    drill_fields: [sla_next_reply_detail*]
    description: "Percentage of Instances in a Ticket where 'next reply time' SLA was not breached"
  }

  ######### SLA Tickets Adherence % ############

  measure: pct_resolution_time_sla_tickets_adherence {
    label: "Resolution Time Tickets Adherence %"
    group_label: "SLAs - TRT"
    group_item_label: "Tickets Adherence %"
    value_format: "0.00\%"
    type: number
    sql: 100 - ${pct_resolution_time_sla_tickets_breach} ;;
    drill_fields: [sla_resolution_detail*]
    description: "Percentage of Tickets where 'resolution time' SLA was not breached"
  }

  measure: pct_agent_work_time_sla_tickets_adherence {
    label: "Open/New Time Tickets Adherence %"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Tickets Adherence %"
    value_format: "0.00\%"
    type: number
    sql: 100 - ${pct_agent_work_time_sla_tickets_breach} ;;
    drill_fields: [sla_agent_work_time_detail*]
    description: "Percentage of Tickets where 'agent work time' SLA was not breached"
  }

  measure: pct_requester_wait_time_sla_tickets_adherence {
    label: "TPT (excluding pending, solved) Tickets Adherence %"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Tickets Adherence %"
    value_format: "0.00\%"
    type: number
    sql: 100 - ${pct_requester_wait_time_sla_tickets_breach} ;;
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Percentage of Tickets where 'requester wait time' SLA was not breached"
  }

  measure: pct_first_reply_time_sla_tickets_adherence {
    label: "FRT Tickets Adherence %"
    group_label: "SLAs - FRT"
    group_item_label: "Tickets Adherence %"
    value_format: "0.00\%"
    type: number
    sql: 100 - ${pct_first_reply_time_sla_tickets_breach} ;;
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Percentage of Tickets where 'first reply time' SLA was not breached"
  }

  ######### SLA timer Measure ############

  ##### Agent Work Time ########

  measure: average_calendar_minutes_agent_work_time {
    label: "TPT Avg Calendar Minutes (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Avg Calendar Minutes"
    type: average
    value_format: "0.00"
    sql: ${agent_work_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg calendar Minutes to complete 'Agent Work Time' SLA."
  }

  measure: average_calendar_hours_agent_work_time {
    label: "TPT Avg Calendar Hs (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Avg Calendar Hours"
    type: average
    value_format: "0.00"
    sql: ${agent_work_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Hours to complete 'Agent Work Time' SLA."
  }

  measure: average_business_minutes_agent_work_time {
    label: "TPT Avg Business Minutes (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Avg Business Minutes"
    type: average
    value_format: "0.00"
    sql: ${agent_work_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Minutes to complete 'Agent Work Time' SLA."
  }

  measure: average_business_hours_agent_work_time {
    label: "TPT Avg Business Hs (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Avg Business Hours"
    type: average
    value_format: "0.00"
    sql: ${agent_work_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Hours to complete 'Agent Work Time' SLA."
  }

  measure: median_business_minutes_agent_work_time {
    label: "TPT Median Business Minutes (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Median Business Minutes"
    type: median
    value_format: "0.00"
    sql: ${agent_work_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'Agent Work Time' SLA."
  }

  measure: median_business_hours_agent_work_time {
    label: "TPT Median Business Minutes (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Median Business Hours"
    type: median
    value_format: "0.00"
    sql: ${agent_work_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median Hours to complete 'Agent Work Time' SLA."
  }

  measure: median_calendar_hours_agent_work_time {
    label: "TPT Median Calendar Minutes (excl pending, hold, solved)"
    group_label: "SLAs - Actionable Time (Open/New)"
    group_item_label: "Median Calendar Hours"
    type: median
    value_format: "0.00"
    sql: ${agent_work_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median calendar Hours to complete 'Agent Work Time' SLA."
  }

  ##### Requester Wait Time ########

  measure: average_business_minutes_requester_wait_time {
    label: "TPT Avg Business Minutes (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Avg Business Minutes"
    type: average
    value_format: "0.00"
    sql: ${requester_wait_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Minutes to complete 'Requester Wait Time' SLA."
  }

  measure: average_business_hours_requester_wait_time {
    label: "TPT Avg Business Hs (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Avg Business Hours"
    type: average
    value_format: "0.00"
    sql: (${requester_wait_time_business_minutes}/60) ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Hours to complete 'Requester Wait Time' SLA."
  }

  measure: average_calendar_minutes_requester_wait_time {
    label: "TPT Avg Calendar Minutes (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Avg Calendar Minutes"
    type: average
    value_format: "0.00"
    sql: ${requester_wait_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Minutes to complete 'Requester Wait Time' SLA."
  }

  measure: average_calendar_hours_requester_wait_time {
    label: "TPT Avg Calendar Minutes (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Avg Calendar Minutes"
    type: average
    value_format: "0.00"
    sql: ${requester_wait_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Hours to complete 'Requester Wait Time' SLA."
  }

  measure: median_business_minutes_requester_wait_time {
    label: "TPT Median Business Minutes (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Median Business Minutes"
    type: median
    value_format: "0.00"
    sql: ${requester_wait_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'Requester Wait Time' SLA."
  }

  measure: median_business_hours_requester_wait_time {
    label: "TPT Median Business Hs (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Median Business Hours"
    type: median
    value_format: "0.00"
    sql: (${requester_wait_time_business_minutes}/60) ;;
    drill_fields: [breached_at_detail*]
    description: "Median Hs to complete 'Requester Wait Time' SLA."
  }

  measure: median_calendar_hours_requester_wait_time {
    label: "TPT Median Calendar Hs (excl pending, solved)"
    group_label: "SLAs - TPT (excluding pending and solved)"
    group_item_label: "Median Calendar Hours"
    type: median
    value_format: "0.00"
    sql: (${requester_wait_time_calendar_minutes}/60) ;;
    drill_fields: [breached_at_detail*]
    description: "Median Calendar Hs to complete 'Requester Wait Time' SLA."
  }

  measure: p90_calendar_hours_requester_wait_time {
    label: "TPT (excluding pending, solved) p90 Calendar Hs"
    group_label: "SLAs - TPT (excluding pending and solved)"
    type: percentile
    percentile: 90
    sql: ${requester_wait_time_calendar_hours};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Processing Time: 90 percentile of hours distribution from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved"
    value_format: "0.00"
  }

  ##### Resolution Time ########

  measure: average_business_minutes_resolution_time {
    label: "TRT Avg Business Minutes"
    group_label: "SLAs - TRT"
    group_item_label: "Avg Business Minutes"
    type: average
    value_format: "0.00"
    sql: ${resolution_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Minutes to complete 'Resolution Time' SLA."
  }

  measure: average_business_hours_resolution_time {
    label: "TRT Avg Business Hours"
    group_label: "SLAs - TRT"
    group_item_label: "Avg Business Hours"
    type: average
    value_format: "0.00"
    sql: (${resolution_time_business_minutes}/60) ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Hours to complete 'Resolution Time' SLA."
  }

  measure: average_calendar_minutes_resolution_time {
    label: "Resolution Time Avg Calendar Minutes"
    group_label: "SLAs - TRT"
    group_item_label: "Avg Calendar Minutes"
    type: average
    value_format: "0.00"
    sql: ${resolution_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Minutes to complete 'Resolution Time' SLA."
  }

  measure: average_calendar_hours_resolution_time {
    label: "Resolution Time Avg Calendar Hs"
    group_label: "SLAs - TRT"
    group_item_label: "Avg Calendar Hours"
    type: average
    value_format: "0.00"
    sql: ${resolution_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Hs to complete 'Resolution Time' SLA."
  }

  measure: average_calendar_days_resolution_time {
    label: "TRT Avg Calendar Days"
    group_item_label: "Avg Calendar Days"
    group_label: "SLAs - TRT"
    type: average
    sql: ${resolution_time_calendar_days} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Total Resolution Time or Time to Solve:  Average days from ticket creation to solved"
    value_format: "0.00"
  }

  measure: median_business_minutes_resolution_time {
    label: "TRT Median Business Minutes"
    group_label: "SLAs - TRT"
    group_item_label: "Median Business Minutes"
    type: median
    value_format: "0.00"
    sql: ${resolution_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'Resolution Time' SLA."
  }

  measure: median_business_hours_resolution_time {
    label: "TRT Median Business Hs"
    group_label: "SLAs - TRT"
    group_item_label: "Median Business Hours"
    type: median
    value_format: "0.00"
    sql: (${resolution_time_business_minutes}/60) ;;
    drill_fields: [breached_at_detail*]
    description: "Median Hs to complete 'Resolution Time' SLA."
  }

  measure: median_calendar_minutes_resolution_time {
    label: "TRT Median Calendar Minutes"
    group_label: "SLAs - TRT"
    group_item_label: "Median Calendar Minutes"
    type: median
    value_format: "0.00"
    sql: ${resolution_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'Resolution Time' SLA."
  }

  measure: median_calendar_hours_resolution_time {
    label: "TRT Median Calendar Hs"
    group_label: "SLAs - TRT"
    group_item_label: "Median Calendar Hours"
    type: median
    value_format: "0.00"
    sql: (${resolution_time_calendar_minutes}/60) ;;
    drill_fields: [breached_at_detail*]
    description: "Median Hs to complete 'Resolution Time' SLA."
  }

  ##### Periodic Update Time ########

  measure: average_business_minutes_periodic_update_time {
    label: "Periodic Update Time Avg Business Minutes"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Avg Business Minutes"
    type: average
    value_format: "0.00"
    sql: ${avg_periodic_update_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Minutes to complete 'Periodic Wait Time' SLA."
  }

  measure: average_business_hours_periodic_update_time {
    label: "Periodic Update Time Avg Business Hours"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Avg Business Hours"
    type: average
    value_format: "0.00"
    sql: ${avg_periodic_update_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Hours to complete 'Periodic Wait Time' SLA."
  }

  measure: median_business_minutes_periodic_update_time {
    label: "Periodic Update Time Median Business Minutes"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Median Business Minutes"
    type: median
    value_format: "0.00"
    sql: ${avg_periodic_update_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'Periodic Wait Time' SLA."
  }

  measure: median_business_hours_periodic_update_time {
    label: "Periodic Update Time Median Business Hours"
    group_label: "SLAs - Periodic Update"
    group_item_label: "Median Business Hours"
    type: median
    value_format: "0.00"
    sql: ${avg_periodic_update_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median Hours to complete 'Periodic Wait Time' SLA."
  }

  ##### First Reply Time ########

  measure: average_business_minutes_first_reply_time {
    label: "First Reply Avg Business Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Avg Business Minutes"
    type: average
    value_format: "0.00"
    sql: ${first_reply_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Minutes to complete 'First Reply Time' SLA."
  }

  measure: average_business_hours_first_reply_time {
    label: "First Reply Avg Business Hs"
    group_label: "SLAs - FRT"
    group_item_label: "Avg Business Hours"
    type: average
    value_format: "0.00"
    sql: ${first_reply_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Business Hs to complete 'First Reply Time' SLA."
  }

  measure: average_calendar_minutes_first_reply_time {
    label: "First Reply Avg Calendar Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Avg Calendar Minutes"
    type: average
    value_format: "0.00"
    sql: ${first_reply_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Minutes to complete 'First Reply Time' SLA."
  }

  measure: average_calendar_hours_first_reply_time {
    label: "First Reply Avg Calendar Hs"
    group_label: "SLAs - FRT"
    group_item_label: "Avg Calendar Hours"
    type: average
    value_format: "0.00"
    sql: ${first_reply_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Hs to complete 'First Reply Time' SLA."
  }

  measure: median_business_minutes_first_reply_time {
    label: "First Reply Median Business Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Median Business Minutes"
    type: median
    value_format: "0.00"
    sql: ${first_reply_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'First Reply Time' SLA."
  }

  measure: median_business_hours_first_reply_time {
    label: "First Reply Median Business Hs"
    group_label: "SLAs - FRT"
    group_item_label: "Median Business Hours"
    type: median
    value_format: "0.00"
    sql: ${first_reply_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median BusinessHs to complete 'First Reply Time' SLA."
  }

  measure: median_calendar_minutes_first_reply_time {
    label: "First Reply Median Calendar Minutes"
    group_label: "SLAs - FRT"
    group_item_label: "Median Calendar Minutes"
    type: median
    value_format: "0.00"
    sql: ${first_reply_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Calendar Minutes to complete 'First Reply Time' SLA."
  }

  measure: median_calendar_hours_first_reply_time {
    label: "FRT Median Calendar Hs"
    group_label: "SLAs - FRT"
    group_item_label: "Median Calendar Hours"
    type: median
    value_format: "0.00"
    sql: ${first_reply_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median Calendar Hs to complete 'First Reply Time' SLA."
  }

  measure: median_calendar_minutes_seconds_first_reply_time {
    label: "FRT Median Calendar Time"
    group_label: "SLAs - FRT"
    group_item_label: "Median Calendar HH:MM:SS"
    type: median
    value_format: "[hh]:mm:ss"
    sql: ${first_reply_time_calendar_minutes_seconds} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Calendar Hs to complete 'First Reply Time' SLA."
  }

  ##### Next Reply Time ########

  measure: average_business_minutes_next_reply_time {
    label: "NRT Avg Business Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Avg Business Minutes"
    type: average
    value_format: "0.00"
    sql: ${avg_next_reply_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Minutes to complete 'Next Reply Time' SLA."
  }

  measure: average_business_hours_next_reply_time {
    label: "NRT Avg Business Hs"
    group_label: "SLAs - NRT"
    group_item_label: "Avg Business Hours"
    type: average
    value_format: "0.00"
    sql: ${avg_next_reply_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Hs to complete 'Next Reply Time' SLA."
  }

  measure: average_calendar_minutes_next_reply_time {
    label: "Next Reply Avg Calendar Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Avg Calendar Minutes"
    type: average
    value_format: "0.00"
    sql: ${avg_next_reply_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Minutes to complete 'Next Reply Time' SLA."
  }

  measure: average_calendar_hours_next_reply_time {
    label: "Next Reply Avg Calendar Hs"
    group_label: "SLAs - NRT"
    group_item_label: "Avg Calendar Hours"
    type: average
    value_format: "0.00"
    sql: ${avg_next_reply_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Avg Calendar Hs to complete 'Next Reply Time' SLA."
  }

  measure: median_business_minutes_next_reply_time {
    label: "NRT Median Business Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Median Business Minutes"
    type: median
    value_format: "0.00"
    sql: ${avg_next_reply_time_business_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Minutes to complete 'Next Reply Time' SLA."
  }

  measure: median_business_hours_next_reply_time {
    label: "NRT Median Business Hs"
    group_label: "SLAs - NRT"
    group_item_label: "Median Business Hours"
    type: median
    value_format: "0.00"
    sql: ${avg_next_reply_time_business_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median Hs to complete 'Next Reply Time' SLA."
  }

  measure: median_calendar_minutes_next_reply_time {
    label: "Next Reply Median Calendar Minutes"
    group_label: "SLAs - NRT"
    group_item_label: "Median Calendar Minutes"
    type: median
    value_format: "0.00"
    sql: ${avg_next_reply_time_calendar_minutes} ;;
    drill_fields: [breached_at_detail*]
    description: "Median Calendar Minutes to complete 'Next Reply Time' SLA."
  }

  measure: median_calendar_hours_next_reply_time {
    label: "NRT Median Calendar Hs"
    group_label: "SLAs - NRT"
    group_item_label: "Median Calendar Hours"
    type: median
    value_format: "0.00"
    sql: ${avg_next_reply_time_calendar_minutes}/60 ;;
    drill_fields: [breached_at_detail*]
    description: "Median Calendar Hs to complete 'Next Reply Time' SLA."
  }

  ## DEPRECATED

  # dimension: is_resolution_agent_work_time_breached {
  #   label: "Is Resolution Instances Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   hidden: yes
  #   type: yesno
  #   sql: ${agent_work_time_sla_breaches} > 0 ;;
  #   description: "Flags if  any Response Instance in a Ticket with 'agent work time' SLA was breached"
  # }


  # measure: count_responses_resolution_sla_breached {
  #   label: "Resolution Instances Breach Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${agent_work_time_sla_breaches};;
  #   filters: [is_resolution_agent_work_time_breached: "Yes"]
  #   drill_fields: [sla_resolution_detail*]
  #   description: "Count each Instance in a Ticket where 'agent work time' SLA was breached"
  # }

  # dimension: is_requester_wait_time_breached {
  #   label: "Is Requester Wait Time Instances Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   hidden: yes
  #   type: yesno
  #   sql: ${requester_wait_time_sla_breaches} > 0 ;;
  #   description: "Flags if  any Response Instance in a Ticket with 'requester wait time' SLA was breached"
  # }

  # measure: count_responses_requester_wait_time_sla_breached {
  #   label: "Requester Wait Time Instances Breach Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${requester_wait_time_sla_breaches} ;;
  #   filters: [is_requester_wait_time_breached: "Yes"]
  #   drill_fields: [sla_requester_wait_time_detail*]
  #   description: "Count each Instance in a Ticket where 'requester wait time' SLA was breached"
  # }

  # dimension: is_first_reply_time_breached {
  #   label: "Is First Reply Instances Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   hidden: yes
  #   type: yesno
  #   sql: ${first_reply_time_sla_breaches} > 0 ;;
  #   description: "Flags if  any Response Instance in a Ticket with 'first reply time' SLA was breached"
  # }

  # measure: count_responses_first_reply_sla_breached {
  #   label: "First Reply Instances Breach Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${first_reply_time_sla_breaches} ;;
  #   drill_fields: [sla_first_reply_detail*]
  #   description: "Count each Response Instance in a Ticket where 'first reply time' SLA was breached"
  # }

  # dimension: is_next_reply_time_breached {
  #   label: "Next Reply Instances Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   hidden: yes
  #   type: yesno
  #   sql: ${next_reply_time_sla_breaches} > 0 ;;
  #   description: "Flags if  any Response Instance in a Ticket with 'next reply time' SLA was breached"
  # }

  # dimension: is_periodic_update_time_breached {
  #   label: "Periodic Update Time Instances Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   hidden: yes
  #   type: yesno
  #   sql: ${periodic_update_time_sla_breaches} > 0 ;;
  #   description: "Flags if  any Response Instance in a Ticket with 'periodic update time' SLA was breached"
  # }

  # measure: count_responses_resolution_sla {
  #   label: "Resolution Instances Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${agent_work_time_sla_instances} ;;
  #   drill_fields: [sla_resolution_detail*]
  #   description: "Count total Instances in a Ticket for 'agent work time' SLA"
  # }

  # measure: count_responses_requester_wait_time_sla {
  #   label: "Requester Wait Time Instances Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${requester_wait_time_sla_instances} ;;
  #   drill_fields: [sla_requester_wait_time_detail*]
  #   description: "Count total Instances in a Ticket for 'requester wait time' SLA"
  # }

  # measure: count_responses_first_reply_sla{
  #   label: "First Reply Instances Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${first_reply_time_sla_instances} ;;
  #   drill_fields: [sla_first_reply_detail*]
  #   description: "Count total Instances in a Ticket for 'first reply time' SLA"
  # }

  # measure: count_responses_next_reply_sla {
  #   label: "Next Reply Instances Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   sql:  ${next_reply_time_sla_instances} ;;
  #   drill_fields: [sla_next_reply_detail*]
  #   description: "Count total Instances in a Ticket for 'next reply time' SLA"
  # }

  # measure: count_responses_periodic_update_time_sla {
  #   label: "Periodic Update Time Instances Count"
  #   group_label: "DEPRECATED SLAS"
  #   group_item_label: "Instances Count"
  #   type: sum
  #   sql:  ${periodic_update_time_sla_instances} ;;
  #   drill_fields: [sla_periodic_update_time_detail*]
  #   description: "Count total Instances in a Ticket for 'periodic update time' SLA"
  # }

  # measure: pct_resolution_sla_responses_breached {
  #   label: "Resolution Instances Breach %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 1.00 * ${count_responses_resolution_sla_breached}/nullif(${count_responses_resolution_sla},0) * 100 ;;
  #   drill_fields: [sla_resolution_detail*]
  #   description: "Percentage of Instances in a Ticket where 'agent work time' SLA was breached"
  # }

  # measure: pct_resolution_sla_responses_adherence {
  #   label: "Resolution Instances Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 100 - 1.00 * ${count_responses_resolution_sla_breached}/nullif(${count_responses_resolution_sla},0) * 100 ;;
  #   drill_fields: [sla_resolution_detail*]
  #   description: "Percentage of Instances in a Ticket where 'agent work time' SLA was not breached"
  # }

  # measure: pct_requester_wait_time_sla_responses_breached {
  #   label: "Requester Wait Time Instances Breach %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 1.00 * ${count_responses_requester_wait_time_sla_breached}/nullif(${count_responses_requester_wait_time_sla},0) * 100 ;;
  #   drill_fields: [sla_requester_wait_time_detail*]
  #   description: "Percentage of Instances in a Ticket where 'requester wait time' SLA was breached"
  # }

  # measure: pct_requester_wait_time_sla_responses_adherence {
  #   label: "Requester Wait Time Instances Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 100 - 1.00 * ${count_responses_requester_wait_time_sla_breached}/nullif(${count_responses_requester_wait_time_sla},0) * 100 ;;
  #   drill_fields: [sla_requester_wait_time_detail*]
  #   description: "Percentage of Instances in a Ticket where 'requester wait time' SLA was not breached"
  # }

  # measure: pct_first_reply_sla_responses_breached {
  #   label: "First Reply Instances Breach %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 1.00 * ${count_responses_first_reply_sla_breached}/nullif(${count_responses_first_reply_sla},0) * 100 ;;
  #   drill_fields: [sla_first_reply_detail*]
  #   description: "Percentage of Instances in a Ticket where 'first reply time' SLA was breached"
  # }

  # measure: pct_first_reply_sla_responses_adherence {
  #   label: "First Reply Instances Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 100 - 1.00 * ${count_responses_first_reply_sla_breached}/nullif(${count_responses_first_reply_sla},0) * 100 ;;
  #   drill_fields: [sla_first_reply_detail*]
  #   description: "Percentage of Instances in a Ticket where 'first reply time' SLA was  not breached"
  # }

  ###################  ###################  ###################  ###################

  measure: count_inbound {
    group_label: "Count"
    type: count
    drill_fields: [ticket_detail*]
    filters: [inbound_or_outbound: "inbound"]
    description: "Count tickets where inbound_or_outbound = 'inbound'"
  }

  measure: count_outbound {
    group_label: "Count"
    type: count
    drill_fields: [ticket_detail*]
    filters: [inbound_or_outbound: "outbound"]
    description: "Count tickets where inbound_or_outbound = 'outbound'"
  }

###############

  measure: escalation_rate2 {
    label: "Escalation Rate (CX to L2)"
    group_label: "Escalations"
    type: number
    value_format: "0.00%"
    sql: ${count_cx_escalated_tickets} / nullif(${count},0);;
    drill_fields: [ticket_detail*]
    description: "Percentage of Ticket with a CX escalation tag: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'slack_consult', 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx'"
  }

  measure: escalation_rate_cx_to_any_team {
    label: "Escalation Rate to any Team (CX Country Specs Or L2 External Teams)"
    group_label: "Escalations"
    type: number
    value_format: "0.00%"
    sql: ${count_cx_escalated_to_any_team} / nullif(${count},0);;
    drill_fields: [ticket_detail*]
    description: "Percentage of Ticket with a CX escalation tag: 'escalated_to_l2_support', 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'slack_consult', 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx'"
  }

  measure: count_mtd_tickets {
    group_label: "Count"
    type: count_distinct
    sql: CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${created_raw})
      THEN ${id} ELSE NULL END ;;
    drill_fields: [ticket_detail*]
    description: "Count distinct tickets created month to date"
  }

  measure: prio_rank {
    label: "Max Priority Rank"
    group_label: "Piority"
    type: max
    sql: ${priority_rank} ;;
    description: "Priority rank order bas on custom priority field"
  }

  measure: average_calendar_days_resolution_time {
    label: "TRT Avg Calendar Days"
    group_item_label: "Avg Calendar Days"
    group_label: "SLAs - TRT"
    type: average
    sql: ${resolution_time_calendar_days} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Total Resolution Time or Time to Solve:  Average days from ticket creation to solved"
    value_format: "0.00"
  }

  # measure: avg_days_to_solve {
  #   label: "TRT Avg Days"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql: ${days_to_solve} ;;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: tickets.is_solved
  #     value: "Yes"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time or Time to Solve:  Average days from ticket creation to solved"
  # }

  # measure: avg_minutes_to_solve {
  #   label: "TRT Avg Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql:  ${minutes_to_solve} ;;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: tickets.is_solved
  #     value: "Yes"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time or Time to Solve: Average minutes from ticket creation to solved"
  # }

  # measure: avg_minutes_to_solve_escalated {
  #   label: "TRT Escalated Avg Minutes"
  #   group_label: "SLAs - TRT"
  #   group_item_label: "Escalated Avg Minutes"
  #   type: average
  #   sql:  ${resolution_time_calendar_minutes} ;;
  #   value_format_name: decimal_2
  #   filters: [is_escalated_by_cx: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time or Time to Solve: Average days from ticket creation to solved for tickets with CX escalated tags: CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility'"
  # }

  # measure: median_minutes_to_solve {
  #   label: "TRT Median Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql:${minutes_to_solve};;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: tickets.is_solved
  #     value: "Yes"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time or Time to Solve:  Median minutes from ticket creation to solved"
  # }

  # measure: median_hs_to_solve {
  #   label: "TRT Median Hs"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql:${hours_to_solve};;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: tickets.is_solved
  #     value: "Yes"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time or Time to Solve: Median hours from ticket creation to solved"
  # }

  measure: median_minutes_to_solve_escalated {
    label: "TRT Escalated Median Minutes"
    group_label: "SLAs - TRT"
    type: median
    sql:  ${resolution_time_calendar_minutes} ;;
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time or Time to Solve: Median minutes from ticket creation to solved for tickets with CX escalated tags: CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility'"
  }

  measure: average_minutes_to_solve_escalated {
    label: "TRT Escalated Avg Minutes"
    group_label: "SLAs - TRT"
    type: average
    sql:  ${resolution_time_calendar_minutes} ;;
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time or Time to Solve: Average minutes from ticket creation to solved for tickets with CX escalated tags: CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility'"
  }

  measure: median_minutes_to_solve_not_escalated {
    label: "TRT Escalated Avg Minutes"
    group_label: "SLAs - TRT"
    type: median
    sql:  ${resolution_time_calendar_minutes} ;;
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time: Median minutes from ticket creation to solved for tickets with no CX escalated tags: CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility'"
  }

  measure: average_minutes_to_solve_not_escalated {
    label: "TRT Not Escalated Avg Minutes"
    group_label: "SLAs - TRT"
    type: average
    sql:  ${resolution_time_calendar_minutes} ;;
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time: Average minutes from ticket creation to solved for tickets with no CX escalated tags: CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility'"
  }

  measure: minutes_to_solve_p25 {
    label: "TRT p25 Calendar Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 25
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time: 25 percentile of tickets in time from created to solved"
  }

  measure: minutes_to_solve_p50 {
    label: "TRT p50 Calendar Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 50
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time: Total Resolution Time: 50 percentile of tickets in time from created to solved"
  }

  measure: minutes_to_solve_p75 {
    label: "TRT p75 Calendar Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 75
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Resolution Time: Total Resolution Time: 75 percentile of tickets in time from created to solved"
  }

  measure: minutes_to_solve_p90 {
    label: "TRT p90 Calendar Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 90
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail3*]
    description: "Total Resolution Time: 90 percentile of tickets in time from created to solved"
  }

  measure: minutes_to_solve_p95 {
    label: "TRT p95 Calendar Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 95
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail3*]
    description: "95 percentile of tickets in time from created to solved"
  }

  measure: hours_to_solve_p90 {
    label: "TRT p90 Hs"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 90
    sql: ${resolution_time_calendar_minutes}/60;;
    value_format_name: decimal_2
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail3*]
    description: "Total Resolution Time: 90 percentile of tickets in time from created to solved"
  }

  # measure: days_to_solve_p90 {
  #   label: "TRT p90 Days"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 90
  #   value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
  #   sql: ${resolution_time_calendar_minutes}/60/24;;
  #   filters: [is_solved: "Yes"]
  #   drill_fields: [response_detail3*]
  #   description: "Total Resolution Time: 90 percentile of tickets in time from created to solved"
  #   #link: {label: "p90"  url: "{{ minutes_to_solve_p90._link }}&f[tickets.minutes_to_solve_p90]>p90&sorts=tickets.minutes_to_solve+desc"}
  # }

  # measure: minutes_to_solve_escalated_p10 {
  #   label: "TRT Escalated p10 Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 10
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 10 percentile of CX escalated tickets in time from created to solved"
  # }

  # measure: minutes_to_solve_escalated_p25 {
  #   label: "TRT Escalated p25 Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 25
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 25 percentile of CX escalated tickets in time from created to solved"
  # }

  # measure: minutes_to_solve_escalated_p50 {
  #   label: "TRT Escalated p50(median) Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 50
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 50 percentile of CX escalated tickets in time from created to solved"
  # }

  # measure: minutes_to_solve_escalated_p75 {
  #   label: "TRT Escalated p75 Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 75
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 75 percentile of CX escalated tickets in time from created to solved"
  # }

  measure: minutes_to_solve_escalated_p90 {
    label: "TRT Escalated p90 Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 90
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail3*]
    description: "Total Resolution Time: 90 percentile of CX escalated tickets in time from created to solved"
    #link: {label: "p90 Detail"  url: "{{ sort_by_p90._link }}&sorts=tickets.minutes_to_solve+desc"}
  }

  measure: minutes_to_solve_escalated_p95 {
    label: "TRT Escalated p95 Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 95
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail3*]
    description: "Total Resolution Time: 95 percentile of CX escalated tickets in time from created to solved"
  }

  # measure: minutes_to_solve_not_escalated_p10 {
  #   label: "TRT Not Escalated p10 Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 10
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 10 percentile of not CX escalated tickets in time from created to solved"
  # }

  # measure: minutes_to_solve_not_escalated_p25 {
  #   label: "TRT Not Escalated p25 Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 25
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 25 percentile of not CX escalated tickets in time from created to solved"
  # }

  # measure: minutes_to_solve_not_escalated_p50 {
  #   label: "TRT Not Escalated p50(median) Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 50
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 50 percentile of not CX escalated tickets in time from created to solved"
  # }

  # measure: minutes_to_solve_not_escalated_p75 {
  #   label: "TRT Not Escalated p75 Minutes"
  #   group_label: "SLAs - TRT"
  #   type: percentile
  #   percentile: 75
  #   sql: ${resolution_time_calendar_minutes};;
  #   filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
  #   drill_fields: [response_detail*]
  #   description: "Total Resolution Time: 75 percentile of not CX escalated tickets in time from created to solved"
  # }

  measure: minutes_to_solve_not_escalated_p90 {
    label: "TRT Not Escalated p90 Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 90
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail3*]
    description: "Total Resolution Time: 90 percentile of not CX escalated tickets in time from created to solved"
    #link: {label: "p90"  url: "{{ sort_by_p90._link }}&sorts=tickets.minutes_to_solve+desc"}
  }

  measure: minutes_to_solve_not_escalated_p95 {
    label: "TRT Not Escalated p95 Minutes"
    group_label: "SLAs - TRT"
    type: percentile
    percentile: 95
    sql: ${resolution_time_calendar_minutes};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail3*]
    description: "Total Resolution Time: 95 percentile of not CX escalated tickets in time from created to solved"
  }

  # measure: median_minutes_to_close {
  #   label: "Time to Close Median Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql:${minutes_to_close};;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: tickets.is_solved
  #     value: "Yes"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "50 percentile of tickets in time from created to closed"
  # }

  # measure: avg_minutes_handling_time {
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql:  1.00 * datediff(minute, ${tickets_history_fact.initially_assigned_raw}, ${tickets_history_fact.solved_raw}) ;;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: tickets.is_solved
  #     value: "Yes"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Average minutes from initially assigned to solved or closed"
  # }

  # measure: avg_hours_to_solve {
  #   label: "TRT Avg Hs"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql:  ${minutes_to_solve}/60 ;;
  #   filters: [is_solved: "Yes"]
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Average hours from initially assigned to solved or closed"
  # }

  # measure: avg_hours_to_solve_excluding_onhold {
  #   label: "Time to Solve Avg Hs Excluding On Hold"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql:  1.00 * ${hours_to_solve_excluding_onhold} ;;
  #   filters: [is_solved: "Yes"]
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Average hours from initially assigned to solved or closed excluding the time in 'hold'"
  # }

# measure: avg_hs_to_solve_after_escalation_to_l2_support {
#   group_label: "Processing Times"
#   label: "AVG Hours to solve after Escalation to L2 Support"
#   type: average
#   sql:  1.00 * ${hours_between_escalated_to_l2_support_and_first_solved} ;;
#   filters: [is_solved: "Yes"]
#   value_format_name: duration_hours
#   drill_fields: [response_detail*]
#   description: "Average Hours from Escalation to L2 Support until first Solved"
# }

# measure: median_hs_to_solve_after_escalation_to_l2_support {
#   group_label: "Processing Times"
#   label: "Median Hours to solve after Escalation to L2 Support"
#   type: median
#   sql:  1.00 * ${hours_between_escalated_to_l2_support_and_first_solved} ;;
#   value_format_name: duration_hours
#   drill_fields: [response_detail*]
#   description: "Median Hours from Escalation to L2 Support until first Solved"
# }

  # measure: avg_hours_to_solve_excluding_onhold_and_pending {
  #   label: "DPT Avg Hs to solve excluding onhold & pending"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql:  1.00 * ${hours_to_solve_excluding_onhold_and_pending} ;;
  #   filters: [is_solved: "Yes"]
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Department Processing Time: Average hours from initially assigned to solved or closed excluding the time in 'onhold' & 'pending'"
  # }

  # measure: median_hours_to_solve_excluding_onhold_and_pending {
  #   label: "DPT p50 (median) Hs to solve excluding onhold & pending"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql:  1.00 * ${hours_to_solve_excluding_onhold_and_pending} ;;
  #   filters: [is_solved: "Yes"]
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Department Processing Time: Median hours from initially assigned to solved or closed excluding the time in 'onhold' & 'pending'"
  # }

  # measure: avg_hours_to_solve_excluding_pending_and_partial_inbetween_solved {
  #   label: "TPT Avg Hs to solve excluding pending & Partial Inbetween Solved"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql:  1.00 * ${hours_to_solve_excluding_pending_and_partial_inbetween_solved} ;;
  #   filters: [is_solved: "Yes"]
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Total Processing Time: Average hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved"
  # }

  # measure: median_hours_to_solve_excluding_pending_and_partial_inbetween_solved {
  #   label: "TPT p50 (median) Hs to solve excluding pending & Partial Inbetween Solved"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql:  1.00 * ${hours_to_solve_excluding_pending_and_partial_inbetween_solved} ;;
  #   filters: [is_solved: "Yes"]
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Total Processing Time: Median hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved"
  # }

  # measure: p90_hours_to_solve_excluding_onhold_and_pending {
  #   label: "DPT p90 Hs to solve excluding onhold and pending"
  #   group_label: "DEPRECATED SLAS"
  #   type: percentile
  #   percentile: 90
  #   sql: ${hours_to_solve_excluding_onhold_and_pending};;
  #   filters: [is_solved: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Department Processing Time: 90 percentile of hours distribution from initially assigned to solved or closed excluding the time in 'hold'&'pending'"
  # }

  measure: count_tpt_less_than_24_hours {
    label: "TPT (24hs) Adherence Count"
    group_label: "SLAs - TPT (excluding pending and solved)"
    type: count
    filters: [is_solved: "Yes", is_tpt_less_24: "Yes"]
    drill_fields: [response_detail*]
    description: "Total Processing Time: Count tickets in 'solved' status that took less than 24 hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved"
  }

  measure: pct_tpt_solved_within_24hs {
    label: "TPT (24hs) Adherence % excluding pending & Partial Inbetween Solved"
    group_label: "SLAs - TPT (excluding pending and solved)"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_tpt_less_than_24_hours}/nullif(${count_solved_tickets},0) * 100 ;;
    drill_fields: [response_detail*]
    description: "Total Processing Time: Percentage of tickets that took less than 24 hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved over total solved tickets"
  }

  measure: pct_tpt_breached_within_24hs {
    label: "TPT (24hs) Breach % excluding pending & Partial Inbetween Solved"
    group_label: "SLAs - TPT (excluding pending and solved)"
    value_format: "0.00\%"
    type: number
    sql: 100 - (${count_tpt_less_than_24_hours}/nullif(${count_solved_tickets},0) * 100) ;;
    drill_fields: [response_detail*]
    description: "Total Processing Time: Percentage of tickets that took longer than 24 hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved over total solved tickets"
  }

  # dimension: hours_to_solve_excluding_pending_and_partial_inbetween_solved {
  #   label: "TPT Hs to solve excluding pending & Partial Inbetween Solved"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   sql: case when(1.00 * DATEDIFF(hour,${created_raw},coalesce(${tickets_history_fact.solved_raw}, ${tickets_history_fact.closed_raw})) - coalesce(${tickets_status_duration.pending_status_duration_hours},0) - coalesce(${tickets_status_duration.partial_inbetween_solved_status_duration_hours},0)>=0)
  #         then (1.00 * DATEDIFF(hour, ${created_raw},coalesce(${tickets_history_fact.solved_raw}, ${tickets_history_fact.closed_raw})) - coalesce(${tickets_status_duration.pending_status_duration_hours},0) - coalesce(${tickets_status_duration.partial_inbetween_solved_status_duration_hours},0))
  #         else 0
  #         end;;
  #   description: "Total Processing Time: Hs between ticket Creation & Solved excluding pending status & temporary inbetween Solved status until the ticket was finally Solved"
  # }

  # dimension: is_tpt_less_24_old {
  #   label: "OLD Is TPT less than 24hs?"
  #   group_label: "SLAs - TPT (excluding pending and solved)"
  #   type: yesno
  #   sql: ${hours_to_solve_excluding_pending_and_partial_inbetween_solved} <= 24;;
  #   description: "Total Processing Time: Hs between ticket Creation & Solved excluding pending status & temporary inbetween Solved status until the ticket was finally Solved are less than 24hs"
  # }

  # measure: count_tpt_less_than_24_hours_old {
  #   label: "OLD TPT (24hs) Adherence Count"
  #   group_label: "SLAs - TPT (excluding pending and solved)"
  #   type: count
  #   filters: [is_solved: "Yes", is_tpt_less_24_old: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Total Processing Time: Count tickets in 'solved' status that took less than 24 hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved"
  # }

  # measure: pct_tpt_solved_within_24hs_old {
  #   label: "OLD TPT (24hs) Adherence % excluding pending & Partial Inbetween Solved"
  #   group_label: "SLAs - TPT (excluding pending and solved)"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 1.00 * ${count_tpt_less_than_24_hours_old}/nullif(${count_solved_tickets},0) * 100 ;;
  #   drill_fields: [response_detail*]
  #   description: "Total Processing Time: Percentage of tickets that took less than 24 hours from initially assigned to solved or closed excluding the time in 'pending' & Partial Inbetween Solved over total solved tickets"
  # }


  # dimension: are_hours_to_solve_less_6 {
  #   label: "TRT (6hs) is not breached?"
  #   group_label: "DEPRECATED SLAS"
  #   type: yesno
  #   sql: ${hours_minutes_seconds_to_solve} <= 0.2511;;
  #   description: "Hs between ticket Creation & Solved are less than 6hs"
  # }

  # measure: count_less_than_6_hs_to_solve {
  #   label: "TRT (6hs) Adherence Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count
  #   filters: [is_solved: "Yes", are_hours_to_solve_less_6: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Count tickets in 'solved' status that took less than 6 hours from created to solved or closed"
  # }

  # measure: pct_solved_within_6hs {
  #   label: "TRT (6hs) Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 1.00 * ${count_less_than_6_hs_to_solve}/nullif(${count_solved_tickets},0) * 100 ;;
  #   drill_fields: [response_detail*, hours_minutes_seconds_to_solve]
  #   description: "Percentage of tickets that took less than 6 hours from created to solved or closed "
  # }

  # dimension: are_hours_to_solve_less_24 {
  #   label: "TRT (24hs) is not breached?"
  #   group_label: "DEPRECATED SLAS"
  #   type: yesno
  #   sql: ${hours_minutes_seconds_to_solve} <= 1.00;;
  #   description: "Hs between ticket Creation & Solved are less than 24hs"
  # }

  # measure: count_less_than_24_hs_to_solve {
  #   label: "TRT (24hs) Adherence Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count
  #   filters: [is_solved: "Yes", are_hours_to_solve_less_24: "Yes"]
  #   drill_fields: [response_detail*]
  #   description: "Count tickets in 'solved' status that took less than 24 hours from created to solved or closed"
  # }

  # measure: pct_solved_within_24hs {
  #   label: "TRT (24hs) Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   value_format: "0.00\%"
  #   type: number
  #   sql: 1.00 * ${count_less_than_24_hs_to_solve}/nullif(${count_solved_tickets},0) * 100 ;;
  #   drill_fields: [response_detail*, hours_minutes_seconds_to_solve]
  #   description: "Percentage of tickets that took less than 24 hours from created to solved or closed "
  # }

  measure: avg_hs_to_first_assigment {
    label: "First Assignment Avg Calendar Hs"
    group_label: "SLAs - First Assignment"
    group_item_label: "Avg Calendar Hours"
    type: average
    sql: coalesce(${minutes_to_first_assigment}/60, 0) ;;
    value_format_name: decimal_2
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail*]
    description: "Average hours from created to initially assigned"
  }

  measure: median_hs_to_first_assigment {
    label: "First Assignment Median Calendar Hs"
    group_label: "SLAs - First Assignment"
    group_item_label: "Median Calendar Hours"
    type: median
    sql: coalesce(${minutes_to_first_assigment}/60, 0) ;;
    value_format_name: decimal_2
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail2*]
    description: "median hours from created to initially assigned"
  }

  measure: avg_minutes_to_first_assigment {
    label: "First Assignment Avg Calendar Minutes"
    group_label: "SLAs - First Assignment"
    group_item_label: "Avg Calendar Minutes"
    type: average
    sql: ${minutes_to_first_assigment} ;;
    value_format_name: decimal_2
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail*]
    description: "Average minutes from created to initially assigned"
  }

  measure: median_minutes_seconds_to_first_assigment {
    label: "First Assignment Median Calendar [hh]:mm:ss"
    group_label: "SLAs - First Assignment"
    group_item_label: "Median Calendar [hh]:mm:ss"
    type: median
    sql: ${minutes_seconds_to_first_assigment} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail2*]
    description: "Median created from created to initially assigned"
  }

  measure: median_seconds_to_first_assigment {
    label: "First Assignment Median Calendar Seconds"
    group_label: "SLAs - First Assignment"
    group_item_label: "Median Calendar Seconds"
    type: median
    sql: ${seconds_to_first_assigment} ;;
    value_format: "0.00"
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail2*]
    description: "Median seconds from created to initially assigned"
  }

  measure: calculated_minutes_to_first_assigment_responded {
    type: number
    hidden:  yes
    sql: case when ${is_unreplied_ticket} = false then ((${seconds_to_first_assigment})/60) end;;
    value_format: "0.00"
    drill_fields: [response_detail*]
  }

  measure: median_calculated_minutes_to_first_assigment {
    label: "First Assignment Median Calendar Minutes"
    group_label: "SLAs - First Assignment"
    group_item_label: "Median Calendar Minutes"
    type: number
    sql: median(${calculated_minutes_to_first_assigment_responded});;
    value_format: "0.00"
    drill_fields: [response_detail*]
    description: "Median minutes from created to initially assigned"
  }

  # measure: avg_minutes_to_first_response {
  #   label: "FRT Avg Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql: ${minutes_to_first_response} ;;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: is_unreplied_ticket
  #     value: "No"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Average minutes from created to first response"
  # }

  measure: avg_minutes_between_assigment_and_first_response {
    label: "Speed of Answer Avg Calendar Minutes"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Avg Calendar Minutes"
    type: average
    sql: ${minutes_between_first_assigment_and_first_response} ;;
    value_format_name: decimal_2
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail*]
    description: "Average minutes from assigned to first response"
  }

  measure: median_calculated_minutes_between_assigment_and_first_response {
    label: "Speed of Answer Median Calendar [hh]:mm:ss"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Median Calendar [hh]:mm:ss"
    type: median
    sql: ${minutes_seconds_between_first_assigment_and_first_response} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_unreplied_ticket
      value: "No"
    }
    drill_fields: [response_detail2*]
    description: "Median time from assigned to first response"
  }

  measure: avg_business_minutes_speed_of_answer {
    label: "Speed of Answer Avg Business Minutes"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Avg Business Minutes"
    type: average
    sql: ${speed_of_answer_business_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Average business minutes from assigned to first response"
  }

  measure: avg_business_hours_speed_of_answer {
    label: "Speed of Answer Avg Business Hours"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Avg Business Hours"
    type: average
    sql: ${speed_of_answer_business_hours} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Average business hours from assigned to first response"
  }

  measure: median_business_minutes_speed_of_answer {
    label: "Speed of Answer Median Business Minutes"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Median Business Minutes"
    type: median
    sql: ${speed_of_answer_business_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Median business minutes from assigned to first response"
  }

  measure: median_business_hours_speed_of_answer {
    label: "Speed of Answer Median Business Hours"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "Median Business Hours"
    type: median
    sql: ${speed_of_answer_business_hours} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Median business hours from assigned to first response"
  }

  # measure: avg_hours_to_first_response {
  #   label: "FRT Avg Hs"
  #   group_label: "DEPRECATED SLAS"
  #   type: average
  #   sql: ${hours_to_first_response} ;;
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Average hours from created to first response"
  # }

  # measure: median_minutes_to_first_response {
  #   label: "FRT p50 (median) Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql: ${minutes_to_first_response} ;;
  #   value_format_name: decimal_2
  #   filters: {
  #     field: is_unreplied_ticket
  #     value: "No"
  #   }
  #   drill_fields: [response_detail*]
  #   description: "Median minutes from created to first response"
  # }

  # measure: median_minutes_seconds_to_first_response {
  #   label: "FRT p50 (median) [hh]:mm:ss"
  #   group_label: "DEPRECATED SLAS"
  #   type: median
  #   sql: ${minutes_seconds_to_first_response} ;;
  #   value_format: "[hh]:mm:ss"
  #   filters: {
  #     field: is_unreplied_ticket
  #     value: "No"
  #   }
  #   drill_fields: [response_detail2*]
  #   description: "Median time from created to first response"
  # }

  # measure: median_hours_to_first_response {
  #   label: "FRT p50 (median) Hs"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   sql: median(${hours_to_first_response}) ;;
  #   value_format_name: decimal_2
  #   drill_fields: [response_detail*]
  #   description: "Median hours from created to first response"
  # }

  # measure: minutes_to_first_response_p10 {
  #   label: "FRT p10 Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: percentile
  #   percentile: 10
  #   sql: ${minutes_to_first_response};;
  #   drill_fields: [ticket_detail*]
  #   description: "10 percentile minutes from created to first response"
  # }

  # measure: minutes_to_first_response_p25 {
  #   label: "FRT p25 Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: percentile
  #   percentile: 25
  #   sql: ${minutes_to_first_response};;
  #   drill_fields: [ticket_detail*]
  #   description: "25 percentile minutes from created to first response"
  # }

  # measure: minutes_to_first_response_median {
  #   label: "FRT p50 (median) Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   sql: median(${minutes_to_first_response};;
  #   drill_fields: [ticket_detail*]
  #   description: "50 percentile minutes from created to first response"
  # }

  # measure: minutes_to_first_response_p75 {
  #   label: "FRT p75 Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: percentile
  #   percentile: 75
  #   sql: ${minutes_to_first_response};;
  #   drill_fields: [ticket_detail*]
  #   description: "75 percentile minutes from created to first response"
  # }

  # measure: minutes_to_first_response_p90 {
  #   label: "FRT p90 Minutes"
  #   group_label: "DEPRECATED SLAS"
  #   type: percentile
  #   percentile: 90
  #   sql: ${minutes_to_first_response};;
  #   drill_fields: [ticket_detail*]
  #   description: "90 percentile minutes from created to first response"
  # }

  # measure: days_to_first_response_p90 {
  #   label: "FRT p90 Days"
  #   group_label: "DEPRECATED SLAS"
  #   type: percentile
  #   percentile: 90
  #   value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
  #   sql: ${minutes_to_first_response}/60/24;;
  #   drill_fields: [ticket_detail*]
  #   description: "90 percentile time from created to first response"
  # }

##############################################################
#                         CX MEASURES                        #
##############################################################


  dimension: is_dts_difficult {
    group_label: "CX DTS"
    type: yesno
    hidden: yes
    sql: ${custom_how_easy_difficult_was_this_to_handle} in ('4 - difficult', '5 - very difficult');;
    drill_fields: [dts_detail*]
  }

  measure: count_dts_score_4_or_5  {
    group_label: "CX DTS"
    label: "Count Difficult (4&5)"
    type: count_distinct
    filters: {
      field: is_dts_difficult
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [dts_detail*]
    description: "Total tickets with Deel difficulty DTS score of 4 or 5"
  }

  measure: count_dts_responses {
    type: count_distinct
    group_label: "CX DTS"
    sql: case
            when ${custom_how_easy_difficult_was_this_to_handle} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
    description: "Total tickets with Deel difficulty DTS score"
  }

  measure: pct_dts_difficult {
    group_label: "CX DTS"
    label: "% DTS Difficult (4&5)"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_dts_score_4_or_5}/nullif(${count_dts_responses},0) * 100 ;;
    drill_fields: [dts_detail*]
    description: "Percentage of tickets with Deel difficulty DTS score of 4 or 5"
  }

  measure: count_screen_shared  {
    group_label: "CX DTS"
    label: "Count Screenshared"
    type: count_distinct
    filters: {
      field: custom_was_screen_sharing_used
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [dts_detail*]
    description: "Total tickets where screenshare was used"
  }

  measure: count_screenshared_responses {
    type: count_distinct
    group_label: "CX DTS"
    sql: case
            when ${custom_was_screen_sharing_used} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
    description: "Total tickets where screenshare question was answered"
  }

  measure: pct_screenshared {
    group_label: "CX DTS"
    label: "% Screenshared"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_screen_shared}/nullif(${count_screenshared_responses},0) * 100 ;;
    drill_fields: [dts_detail*]
    description: "Percentage of tickets where screenshare was used"
  }

  measure: count_is_there_relevant_opendeel_article_responses {
    type: count_distinct
    group_label: "CX DTS"
    sql: case
            when ${custom_is_there_a_relevant_open_deel_article} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
    description: "Total tickets where is_there_relevant_opendeel_article_responses was answered"
  }

  measure: count_is_the_relevant_information_available_in_open_deel {
    type: count_distinct
    group_label: "CX DTS"
    sql: case
            when ${custom_is_the_relevant_information_available_in_open_deel} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
    description: "Total tickets where is_the_relevant_information_available_in_open_deel was answered"
  }

  measure: count_would_you_suggest_adding_it_in_open_deel {
    type: count_distinct
    group_label: "CX DTS"
    sql: case
            when ${custom_would_you_suggest_adding_it_in_open_deel} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
    description: "Total tickets where would_you_suggest_adding_it_in_open_deel was answered"
  }



  ################ CUSTOM SLAS #################################

  dimension: is_chats_breach_higher_1m {
    label: "Speed of Answer (1m Calendar) is Breached?"
    group_label: "SLAs - Speed of Answer"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_unreplied_ticket} = false then ((${seconds_between_first_assigment_and_first_response})/60) end)>1 then true else false end;;
  }

  dimension: is_speed_of_answer_higher_24_business_hs {
    label: "Speed of Answer (24hs Business) is Breached?"
    group_label: "SLAs - Speed of Answer"
    type: yesno
    hidden: yes
    sql: ${speed_of_answer_business_hours} > 24 and ${is_unreplied_ticket} = false;;
  }

  measure: count_speed_of_answer_breach_higher_24_business_hs {
    label: "Speed Of Answer (24hs Business) Breach Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs Business) Breach Count"
    type: count_distinct
    value_format: "0"
    filters: [is_speed_of_answer_higher_24_business_hs: "Yes"]
    sql: ${id};;
    drill_fields: [response_detail2*]
    description: "Total tickets where speed of answer was higher than 24 business hours"
  }
  measure: count_speed_of_answer_adherence_higher_24_business_hs {
    label: "Speed Of Answer (24hs Business) Adherence Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs Business) Adherence Count"
    type: count_distinct
    value_format: "0"
    filters: [is_speed_of_answer_higher_24_business_hs: "No"]
    sql: ${id};;
    drill_fields: [response_detail2*]
    description: "Total emails where speed of answer was lower than 24 hours"
  }

  measure: pct_speed_of_answer_breach_higher_24_business_hs {
    label: "Speed Of Answer (24hs Business) Breach %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs Business) Breach %"
    type: number
    value_format: "0.00\%"
    sql: coalesce(${count_speed_of_answer_breach_higher_24_business_hs}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was higher than 24 hours"
  }

  measure: pct_speed_of_answer_adherence_higher_24_business_hs {
    label: "Speed Of Answer (24hs Business) Adherence %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs Business) Adherence %"
    type: number
    value_format: "0.00\%"
    sql: coalesce(${count_speed_of_answer_adherence_higher_24_business_hs}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was lower than 24 hours"
  }

  measure: count_chats_breach_higher_1m {
    label: "Speed Of Answer (1m Calendar) Breach Count"
    group_item_label: "(1m) Breach Count"
    group_label: "SLAs - Speed of Answer"
    type: count_distinct
    value_format: "0"
    filters: [is_chats_breach_higher_1m: "Yes"]
    sql:case when ${is_chats_breach_higher_1m} = 'Yes' then ${id} end;;
    drill_fields: [response_detail2*]
    description: "Total tickets where speed of answer was higher than 1 minute"
  }

  measure: count_chats_adherence_higher_1m {
    label: "Speed Of Answer (1m Calendar) Adherence Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(1m) Adherence Count"
    type: count_distinct
    value_format: "0"
    filters: [is_chats_breach_higher_1m: "No"]
    sql:case when ${is_chats_breach_higher_1m} = 'No' then ${id} end;;
    drill_fields: [response_detail2*]
    description: "Total tickets where speed of answer was lower than 1 minute"
  }

  measure: pct_breach_higher_1m {
    label: "Speed Of Answer (1m Calendar) Breach %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(1m) Breach %"
    type: number
    value_format: "0.00\%"
    sql:
    coalesce(${count_chats_breach_higher_1m}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was higher than 1 minute"
  }

  measure: pct_adherence_higher_1m {
    label: "Speed Of Answer (1m Calendar) Adherence %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(1m) Adherence %"
    type: number
    value_format: "0.00\%"
    sql:
    coalesce(${count_chats_adherence_higher_1m}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was lower than 1 minute"
  }

  dimension: is_email_breach_higher_8hs {
    label: "Speed of Answer (8hs Calendar) is Breached?"
    group_label: "SLAs - Speed of Answer"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_unreplied_ticket} = false then ((${seconds_between_first_assigment_and_first_response})/60) end)>480 then true else false end;;
  }

  measure: count_email_breach_higher_8hs {
    label: "Speed Of Answer (8hs Calendar) Breach Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(8hs) Breach Count"
    type: count_distinct
    value_format: "0"
    filters: [is_email_breach_higher_8hs: "Yes"]
    sql:case when ${is_email_breach_higher_8hs} = 'Yes' then ${id} end;;
    drill_fields: [response_detail2*]
    description: "Total tickets where speed of answer was higher than 8 hours"
  }

  measure: count_email_adherence_higher_8hs {
    label: "Speed Of Answer (8hs Calendar) Adherence Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(8hs) Adherence Count"
    type: count_distinct
    value_format: "0"
    filters: [is_email_breach_higher_8hs: "No"]
    sql:case when ${is_email_breach_higher_8hs} = 'No' then ${id} end;;
    drill_fields: [response_detail2*]
    description: "Total tickets where speed of answer was lower than 8 hours"
  }

  measure: pct_breach_higher_8hs {
    label: "Speed Of Answer (8hs Calendar) Breach %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(8hs) Breach %"
    type: number
    value_format: "0.00\%"
    sql: coalesce(${count_email_breach_higher_8hs}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was higher than 8 hours"
  }

  measure: pct_adherence_higher_8hs {
    label: "Speed Of Answer (8hs Calendar) Adherence %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(8hs) Adherence %"
    type: number
    value_format: "0.00\%"
    sql: coalesce(${count_email_adherence_higher_8hs}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was lower than 8 hours"
  }

  dimension: is_email_breach_higher_24hs {
    label: "Speed of Answer (24hs Calendar) is Breached?"
    group_label: "SLAs - Speed of Answer"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_unreplied_ticket} = false then ((${seconds_between_first_assigment_and_first_response})/60) end)>1440 then true else false end;;
  }

  measure: count_email_breach_higher_24hs {
    label: "Speed Of Answer (24hs Calendar) Breach Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs) Breach Count"
    type: count_distinct
    value_format: "0"
    filters: [is_email_breach_higher_24hs: "Yes"]
    sql: case when ${is_email_breach_higher_24hs} = 'Yes'then ${id} end;;
    drill_fields: [response_detail2*]
    description: "Total tickets where speed of answer was higher than 24 hours"
  }
  measure: count_email_adherence_higher_24hs {
    label: "Speed Of Answer (24hs Calendar) Adherence Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs) Adherence Count"
    type: count_distinct
    value_format: "0"
    filters: [is_email_breach_higher_24hs: "No"]
    sql: case when ${is_email_breach_higher_24hs} = 'No' then ${id} end;;
    drill_fields: [response_detail2*]
    description: "Total emails where speed of answer was lower than 24 hours"
  }

  measure: pct_breach_higher_24hs {
    label: "Speed Of Answer (24hs Calendar) Breach %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs) Breach %"
    type: number
    value_format: "0.00\%"
    sql: coalesce(${count_email_breach_higher_24hs}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was higher than 24 hours"
  }

  measure: pct_adherence_higher_24hs {
    label: "Speed Of Answer (24hs Calendar) Adherence %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(24hs) Adherence %"
    type: number
    value_format: "0.00\%"
    sql: coalesce(${count_email_adherence_higher_24hs}/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where speed of answer was lower than 24 hours"
  }

  dimension: is_speed_of_answer_higher_than_threshold {
    hidden: yes
    type: yesno
    sql:(case when ${is_unreplied_ticket} = false then ((${seconds_between_first_assigment_and_first_response})/60) end) > coalesce({% parameter sla_time_threshold_in_minutes %}, {% parameter sla_time_threshold_in_hours %}*60, {% parameter sla_time_threshold_in_days %}*24*60) ;;
    description: "True if Speed of Answer is higher than threshold Parameter"
  }

  measure: count_tickets_breach_speed_of_answer_threshold {
    label: "Speed Of Answer (Manual Threshold Calendar) Breach Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(Manual Threshold) Breach Count"
    type: count_distinct
    filters:  [is_speed_of_answer_higher_than_threshold: "Yes"]
    sql: ${ticket_link} ;;
    drill_fields: [response_detail2*]
    description: "Count tickets where response time for Speed of Answer is higher than threshold Parameter"
  }

  measure: pct_tickets_breach_speed_of_answer_threshold {
    label: "Speed Of Answer (Manual Threshold Calendar) Breach %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(Manual Threshold) Breach %"
    type: number
    value_format_name: percent_2
    sql: ${count_tickets_breach_speed_of_answer_threshold}/nullif(${count},0);;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where Speed of Answer is higher than threshold Parameter"
  }

  measure: count_tickets_adherence_speed_of_answer_threshold {
    label: "Speed Of Answer (Manual Threshold Calendar) Adherence Count"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(Manual Threshold) Adherence Count"
    type: count_distinct
    filters:  [is_speed_of_answer_higher_than_threshold: "No"]
    sql: ${ticket_link} ;;
    drill_fields: [response_detail2*]
    description: "Count tickets where response time for Speed of Answer is within the threshold Parameter"
  }

  measure: pct_tickets_adherence_speed_of_answer_threshold {
    label: "Speed Of Answer (Manual Threshold Calendar) Adherence %"
    group_label: "SLAs - Speed of Answer"
    group_item_label: "(Manual Threshold) Adherence %"
    type: number
    value_format_name: percent_2
    sql: ${count_tickets_adherence_speed_of_answer_threshold}/nullif(${count},0);;
    drill_fields: [response_detail2*]
    description: "Percentage of tickets where Speed of Answer is compliant with threshold Parameter"
  }




  ######### CUSTOM FRT SLA ########

  # dimension: is_chats_frt_breach_higher_2m {
  #   label: "FRT (2m) is Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   type: yesno
  #   #hidden: yes
  #   sql: case when(case when ${is_unreplied_ticket} = false then ((${seconds_to_first_response})/60) end)>2 then true else false end;;
  # }

  # measure: count_chats_breach_higher_2m {
  #   label: "FRT (2m) Breach Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count_distinct
  #   value_format: "0"
  #   filters: [is_chats_frt_breach_higher_2m: "Yes"]
  #   sql:case when ${is_chats_frt_breach_higher_2m} = 'Yes' then ${id} end;;
  #   drill_fields: [response_detail2*]
  #   description: "Total chats where speed of answer was higher than 2 minutes"
  # }

  # measure: count_chats_adherence_higher_2m {
  #   label: "FRT (2m) Adherence Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count_distinct
  #   value_format: "0"
  #   filters: [is_chats_frt_breach_higher_2m: "No"]
  #   sql:case when ${is_chats_frt_breach_higher_2m} = 'No' then ${id} end;;
  #   drill_fields: [response_detail2*]
  #   description: "Total chats where speed of answer was lower than 2 minutes"
  # }

  # measure: pct_breach_higher_2m {
  #   label: "FRT (2m) Breach %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql: coalesce(${count_chats_breach_higher_2m}/nullif(${count_distinct_tickets},0),0) * 100;;
  #   drill_fields: [response_detail2*]
  #   description: "Percentage of chats where speed of answer was higher than 2 minutes"
  # }

  # measure: pct_adherence_higher_2m {
  #   label: "FRT (2m) Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql: coalesce(${count_chats_adherence_higher_2m}/nullif(${count_distinct_tickets},0),0) * 100;;
  #   drill_fields: [response_detail2*]
  #   description: "Percentage of chats where speed of answer was lower than 2 minutes"
  # }

  # dimension: is_email_frt_breach_higher_8hs {
  #   label: "FRT (8hs) is Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   type: yesno
  #   #hidden: yes
  #   sql: case when(case when ${is_unreplied_ticket} = false then ((${seconds_to_first_response})/60) end)>480 then true else false end;;
  #   description: "True if tickets first response was after 8 hours"
  # }

  # measure: count_email_frt_breach_higher_8hs {
  #   label: "FRT (8hs) Breach Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   value_format: "0"
  #   filters: [is_email_frt_breach_higher_8hs: "Yes"]
  #   sql:case when ${is_email_frt_breach_higher_8hs} = 'Yes' then 1 end;;
  #   drill_fields: [response_detail2*]
  #   description: "Total tickets  where first response was higher than 8 hours"
  # }

  # measure: count_email_frt_adherence_higher_8hs {
  #   label: "FRT (8hs) Adherence Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: sum
  #   value_format: "0"
  #   filters: [is_email_frt_breach_higher_8hs: "No"]
  #   sql:case when ${is_email_frt_breach_higher_8hs} = 'No' then 1 end;;
  #   drill_fields: [response_detail2*]
  #   description: "Total tickets where first response was lower than 8 hours"
  # }

  # measure: pct_breach_frt_higher_8hs {
  #   label: "FRT (8hs) Breach %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql: coalesce(${count_email_frt_breach_higher_8hs}/nullif(${count_distinct_tickets},0),0) * 100;;
  #   drill_fields: [response_detail2*]
  #   description: "Percentage of tickets where first response was higher than 8 hours"
  # }

  # measure: pct_adherence_frt_higher_8hs {
  #   label: "FRT (8hs) Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql: coalesce(${count_email_frt_adherence_higher_8hs}/nullif(${count_distinct_tickets},0),0) * 100;;
  #   drill_fields: [response_detail2*]
  #   description: "Percentage of tickets where first response was lower than 8 hours"
  # }

  # dimension: is_frt_higher_24hs {
  #   label: "FRT (24hs) is Breached?"
  #   group_label: "DEPRECATED SLAS"
  #   type: yesno
  #   hidden: yes
  #   sql: case when(case when ${is_unreplied_ticket} = false then ((${seconds_to_first_response})/60) end)>1440 and (${minutes_to_first_status_update})>1440 then true else false end;;
  # }

  # measure: count_frt_breach_higher_24hs {
  #   label: "FRT (24hs) Breach Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count_distinct
  #   value_format: "0"
  #   filters: [is_frt_higher_24hs: "Yes"]
  #   sql:case when ${is_frt_higher_24hs} = 'Yes' then ${id} end;;
  #   drill_fields: [response_detail4*]
  #   description: "Total tickets where first response was higher than 24 hours"
  # }

  # measure: count_frt_adherence_higher_24hs {
  #   label: "FRT (24hs) Adherence Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count_distinct
  #   value_format: "0"
  #   filters: [is_frt_higher_24hs: "No"]
  #   sql:case when ${is_frt_higher_24hs} = 'No' then ${id} end;;
  #   drill_fields: [response_detail4*]
  #   description: "Total tickets where first response was lower than 24 hours"
  # }

  # measure: pct_frt_breach_higher_24hs {
  #   label: "FRT (24hs) Breach %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql:coalesce(${count_frt_breach_higher_24hs}/nullif(${count_distinct_tickets},0),0) * 100;;
  #   drill_fields: [response_detail4*]
  #   description: "Percentage of tickets where first response was higher than 24 hours"
  # }

  # measure: pct_frt_adherence_higher_24hs {
  #   label: "FRT (24hs) Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql:coalesce(${count_frt_adherence_higher_24hs}/nullif(${count_distinct_tickets},0),0) * 100;;
  #   drill_fields: [response_detail4*]
  #   description: "Percentage of tickets where first response was lower than 24 hours"
  # }

##############################################################
#          MEASURES FOR EMPLOYEE EXPERIENCE DASHBOARD        #
##############################################################

  measure: ex_avg_minutes_to_first_assignment {
    group_label: "HRX measures"
    type: average
    sql: ${ex_minutes_to_first_assignment} ;;
    value_format_name: duration_minutes
    drill_fields: [response_detail*]
    description: "AVG Time in minutes from ticket being created for EX to first assignment."
  }

  measure: ex_median_minutes_to_first_assignment {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_minutes_to_first_assignment}) ;;
    value_format_name: duration_minutes
    drill_fields: [response_detail*]
    description: "Median Time in minutes from ticket being created for EX to first assignment."
  }

  measure: ex_avg_hours_to_first_assignment {
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_to_first_assignment} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from ticket being created for EX to first assignment."
  }

  measure: ex_median_hours_to_first_assignment {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_to_first_assignment}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from ticket being created for EX to first assignment."
  }

  measure: ex_avg_minutes_to_first_response {
    group_label: "HRX measures"
    type: average
    sql: ${ex_minutes_to_first_response} ;;
    value_format_name: duration_minutes
    drill_fields: [response_detail*]
    description: "AVG Time in minutes from ticket being created for EX to first response from EX."
  }

  measure: ex_median_minutes_to_first_response {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_minutes_to_first_response}) ;;
    value_format_name: duration_minutes
    drill_fields: [response_detail*]
    description: "Median Time in minutes from ticket being created for EX to first response from EX."
  }

  measure: ex_avg_hours_to_first_response {
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_to_first_response} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from ticket being created for EX to first response from EX."
  }

  measure: ex_median_hours_to_first_response {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_to_first_response}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from ticket being created for EX to first response from EX."
  }

  measure: ex_avg_minutes_to_solve {
    group_label: "HRX measures"
    type: average
    sql: ${ex_minutes_to_solve} ;;
    value_format_name: duration_minutes
    drill_fields: [response_detail*]
    description: "AVG Time in minutes from first response from EX to ticket being solved."
  }

  measure: ex_median_minutes_to_solve {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_minutes_to_solve}) ;;
    value_format_name: duration_minutes
    drill_fields: [response_detail*]
    description: "Median Time in minutes from first response from EX to ticket being solved."
  }

  measure: ex_avg_hours_to_solve {
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_to_solve} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from first response from EX to ticket being solved."
  }

  measure: ex_avg_hours_to_first_solve {
    group_label: "First Solve"
    label: "Avg Hs to First Solved"
    type: average
    sql: ${ex_hours_to_first_solve} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from ticket created to ticket being solved for the first time."
  }

  measure: ex_median_hours_to_first_solve {
    group_label: "First Solve"
    label: "Median Hs to First Solved"
    type: number
    sql: median(${ex_hours_to_first_solve}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from ticket created to ticket being solved for the first time."
  }

  measure: ex_median_hours_to_solve {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_to_solve}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from first response from EX to ticket being solved."
  }

# measure: ex_avg_hours_from_created_to_now {
#   group_label: "HRX measures"
#   type: average
#   sql: ${ex_hours_from_created_or_escalated_to_now} ;;
#   value_format_name: duration_hours
#   drill_fields: [response_detail*]
#   description: "AVG Time in hours from ticket being created for EX to now."
# }

# measure: ex_median_hours_from_created_to_now {
#   group_label: "HRX measures"
#   type: number
#   sql: median(${ex_hours_from_created_or_escalated_to_now}) ;;
#   value_format_name: duration_hours
#   drill_fields: [response_detail*]
#   description: "Median Time in hours from ticket being created for EX to now."
# }

# measure: ex_avg_hours_from_last_update_to_now {
#   group_label: "HRX measures"
#   type: average
#   sql: ${ex_hours_from_last_update_to_now} ;;
#   value_format_name: duration_hours
#   drill_fields: [response_detail*]
#   description: "AVG Time in hours from last update to now."
# }

# measure: ex_avg_days_from_last_comment_or_update_to_now {
#   group_label: "HRX measures"
#   type: average
#   sql: ${ex_days_from_last_public_comment_or_update_to_now} ;;
#   value_format_name: duration_days
#   drill_fields: [response_detail*]
#   description: "AVG Time in hours from last comment or update to now."
# }

# measure: ex_median_hours_from_last_update_to_now {
#   group_label: "HRX measures"
#   type: number
#   sql: median(${ex_hours_from_last_update_to_now}) ;;
#   value_format_name: duration_hours
#   drill_fields: [response_detail*]
#   description: "Median Time in hours from last update to now."
# }

#measure: ex_count_distinct_one_touch_solved {
#  group_label: "HRX measures"
#  label: "Count Distinct one touch solved"
#  type: count_distinct
#  filters: {
#    field: ex_is_one_touch_solved
#    value: "Yes"
#  }
#  sql: ${id};;
#  drill_fields: [ticket_detail*]
#  description: "Count tickets solved after only one response from EX specialist."
#}

#measure: ex_pct_one_touch_solved {
#  group_label: "HRX measures"
#  label: "% one touch solved"
#  type: number
#  sql: 1.00 * ${ex_count_distinct_one_touch_solved}/nullif(${count_solved_tickets},0) ;;
#  drill_fields: [ticket_detail*]
#  description: "Percentage of tickets solved after only one response from EX specialist."
#}

  #measures first assignement inside/outside SLA
  measure: ex_count_first_assignment_inside_sla {
    group_label: "HRX measures"
    label: "Count Distinct first assignment inside SLA"
    type: count_distinct
    filters: {
      field: ex_is_first_assignment_inside_sla
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with first EX assignment inside SLA (3h)."
  }

  measure: ex_count_first_assignment_outside_sla {
    group_label: "HRX measures"
    label: "Count Distinct first assignment outside SLA"
    type: count_distinct
    filters: {
      field: ex_is_first_assignment_inside_sla
      value: "No"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with first EX assignment outside SLA (3h)."
  }

  measure: ex_pct_first_assignment_inside_sla {
    group_label: "HRX measures"
    label: "% first assignment inside SLA"
    type: number
    sql: 1.00 * ${ex_count_first_assignment_inside_sla}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

  measure: ex_pct_first_assignment_outside_sla {
    group_label: "HRX measures"
    label: "% first assignment outside SLA"
    type: number
    sql: 1.00 * ${ex_count_first_assignment_outside_sla}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

  measure: avg_time_from_created_to_now_business_hours {
    type: average
    sql: ${time_from_created_to_now_business_hours};;
    group_label: "HRX measures"
    value_format_name: duration_hours
    description: "AVG Time in business hours (weekends excluded) from created to now."
    drill_fields: [HRX_ticket_detail*]
  }

  #measures first response inside/outside SLA
# measure: ex_count_first_response_inside_sla {
#   group_label: "HRX measures"
#   label: "Count Distinct first response inside SLA"
#   type: count_distinct
#   filters: {
#     field: ex_is_first_response_inside_sla
#     value: "Yes"
#   }
#   sql: ${id};;
#   drill_fields: [ticket_detail*]
#   description: "Count tickets with first EX response inside SLA (24h)."
# }

  measure: ex_count_first_response_outside_sla {
    hidden: yes
    group_label: "HRX measures"
    label: "Count Distinct first response outside SLA"
    type: count_distinct
    filters: {
      field: ex_is_first_response_inside_sla
      value: "No"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with first EX response outside SLA (24h)."
  }

# measure: ex_pct_first_response_inside_sla {
#   group_label: "HRX measures"
#   label: "% first response inside SLA"
#   type: number
#   sql: 1.00 * ${ex_count_first_response_inside_sla}/nullif(${count},0) ;;
#   drill_fields: [ticket_detail*]
#   value_format_name: percent_1
# }

  measure: ex_pct_first_response_outside_sla {
    group_label: "HRX measures"
    label: "% first response outside SLA"
    type: number
    sql: 1.00 * ${ex_count_first_response_outside_sla}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }


  # measures - solved inside/outside SLA
  measure: ex_count_solved_inside_sla {
    group_label: "HRX measures"
    label: "Count Distinct solved inside SLA"
    type: count_distinct
    filters: {
      field: ex_is_solved_inside_sla
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets solved inside SLA (5d)."
  }

  measure: ex_count_solved_outside_sla {
    group_label: "HRX measures"
    label: "Count Distinct solved outside SLA"
    type: count_distinct
    filters: {
      field: ex_is_solved_inside_sla
      value: "No"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets solved outside SLA (5d)."
  }

  measure: ex_pct_solved_inside_sla {
    group_label: "HRX measures"
    label: "% solved inside SLA"
    type: number
    sql: 1.00 * ${ex_count_solved_inside_sla}/nullif(${count_solved_tickets},0) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

  measure: ex_pct_solved_outside_sla {
    group_label: "HRX measures"
    label: "% solved outside SLA"
    type: number
    sql: 1.00 * ${ex_count_solved_outside_sla}/nullif(${count_solved_tickets},0) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

# measures - first solved inside/outside SLA
  measure: ex_count_first_solved_inside_sla {
    group_label: "First Solve"
    label: "Count Distinct First Solved inside SLA (48hs)"
    type: count_distinct
    filters: {
      field: ex_is_first_solved_inside_sla
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets first solved inside SLA (48h)."
  }

  measure: ex_count_first_solved_outside_sla {
    group_label: "First Solve"
    label: "Count Distinct First Solved outside SLA (48hs)"
    type: count_distinct
    filters: {
      field: ex_is_first_solved_inside_sla
      value: "No"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets first solved outside SLA (48h)."
  }

  measure: ex_pct_first_solved_inside_sla {
    group_label: "First Solve"
    label: "% First Solved inside SLA(48hs)"
    type: number
    sql: 1.00 * ${ex_count_first_solved_inside_sla}/(coalesce(${ex_count_first_solved_inside_sla}, 0) + coalesce(${ex_count_first_solved_outside_sla},0)) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

  measure: ex_pct_first_solved_outside_sla {
    group_label: "First Solve"
    label: "% First Solved outside SLA(48hs)"
    type: number
    sql: 1.00 * ${ex_count_first_solved_outside_sla}/(coalesce(${ex_count_first_solved_inside_sla}, 0) + coalesce(${ex_count_first_solved_outside_sla},0)) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

  measure: count_tickets_breach_first_solved_threshold {
    group_label: "First Solve"
    label: "Count Tickets Breach First Solved Threshold Parameter"
    type: count_distinct
    filters:  [ex_is_first_solved_higher_than_threshold: "Yes"]
    sql: ${ticket_link} ;;
    drill_fields: [first_solved_detail_hs*]
    description: "Count tickets where response time for CX Interaction is higher than threshold Parameter"
  }

  measure: pct_tickets_breach_first_solved_threshold {
    group_label: "First Solve"
    label: "% Tickets Breach First Solved Threshold Parameter "
    type: number
    value_format_name: percent_2
    sql: ${count_tickets_breach_first_solved_threshold}/nullif(${count},0);;
    drill_fields: [first_solved_detail_hs*]
    description: "Percentage of tickets where First Solved is higher than threshold Parameter"
  }

### TIME FROM Incident TO INcident ASSIGNED ###
  measure: avg_minutes_incident_to_review {
    type: average
    label: "AVG minutes from Incident to Review"
    group_label: "CX Hygiene"
    value_format: "[hh]:mm:ss"
    sql: datediff('seconds', ${tag_l1_incident_at_raw}, ${tag_l1_incident_reviewed_at_raw})/ 86400.0 ;;
    drill_fields: [hygiene_detail*]
    description: "Average time between incident flagged & review done by Manager"
  }

  measure: median_minutes_incident_to_review {
    type: number
    label: "Median minutes from Incident to Review"
    group_label: "CX Hygiene"
    value_format: "[hh]:mm:ss"
    sql: median(datediff('second', ${tag_l1_incident_at_raw}, ${tag_l1_incident_reviewed_at_raw})/ 86400.0) ;;
    drill_fields: [hygiene_detail*]
    description: "Median time between incident flagged & review done by Manager"
  }

  measure: count_hygiene_incidents {
    type: count_distinct
    label: "Count Incidents"
    group_label: "CX Hygiene"
    value_format: "0"
    filters: [has_hygiene_incident: "Yes"]
    sql:case when ${has_hygiene_incident} = 'Yes' then ${id} end;;
    drill_fields: [hygiene_detail*]
    description: "Total Hygiene Incidents (with incident tag)"
  }

  measure: count_hygiene_incidents_reviewed {
    type: count_distinct
    label: "Count Incidents Reviewed"
    group_label: "CX Hygiene"
    value_format: "0"
    filters: [has_manager_reviewed: "Yes"]
    sql:case when ${has_manager_reviewed} = 'Yes' then ${id} end;;
    drill_fields: [hygiene_detail*]
    description: "Total Hygiene Incidents Reviewed by Manager (checkbox in ticket is marked)"
  }

  measure: count_hygiene_incidents_not_reviewed {
    type: count_distinct
    label: "Count Incidents Not Reviewed"
    group_label: "CX Hygiene"
    value_format: "0"
    filters: [has_manager_reviewed: "No"]
    sql:case when ${has_manager_reviewed} = 'No' then ${id} end;;
    drill_fields: [hygiene_detail*]
    description: "Total Hygiene Incidents Reviewed by Manager (checkbox in ticket is blank)"
  }

  dimension: is_pooled_scale{
    group_label: "Tags"
    label: "Is Pooled Scale?"
    type: yesno
    sql: ${has_smb_pooled_scale_tag} = true and ${has_pooled_scale_tx_to_support_tag} = true and ${has_smb_tag} = true;;
    description: "True if ticket was has all 3 following tags: smb_-_pooled_scale, pooled_scale_tx_to_support & smb."
  }

  ###################AUTOCLOSED DIMENSIONS/MEASURES   ###################

  dimension: is_ticket_created_after_previous_autoclosed{
    group_label: "Autoclosed"
    label: "Is Ticket Created after previous ticket autoclosed?"
    type: yesno
    sql: ${has_autoclosed_tag} = false and ${requester_previous_ticket_has_autoclosed_tag} = true;;
    description: "True if ticket was created after requesters' previous ticket was autoclosed."
  }

  dimension: are_hours_between_ticket_created_and_previous_autoclosed_less_48 {
    group_label: "Autoclosed"
    label: "Total Hs between Ticket Created after previous ticket autoclosed are less than 48hs?"
    type: yesno
    sql: (${is_ticket_created_after_previous_autoclosed} = 'Yes' and (datediff(hours, ${requester_previous_ticket_created_at_time}, ${created_time})< 48)) ;;
    description: "True if less than 48hs between new ticket created after requesters' previous ticket was autoclosed."
  }

  dimension: are_hours_between_ticket_created_and_previous_autoclosed_less_72 {
    group_label: "Autoclosed"
    label: "Total Hs between Ticket Created after previous ticket autoclosed are less than 72hs?"
    type: yesno
    sql: (${is_ticket_created_after_previous_autoclosed} = 'Yes' and (datediff(hours, ${requester_previous_ticket_created_at_time}, ${created_time})< 72)) ;;
    description: "True if less than 72hs between new ticket created after requesters' previous ticket was autoclosed."
  }

  dimension: are_hours_between_ticket_created_and_previous_autoclosed_less_96 {
    group_label: "Autoclosed"
    label: "Total Hs between Ticket Created after previous ticket autoclosed are less than 96hs?"
    type: yesno
    sql: (${is_ticket_created_after_previous_autoclosed} = 'Yes' and (datediff(hours, ${requester_previous_ticket_created_at_time}, ${created_time})< 96)) ;;
    description: "True if less than 96hs between new ticket created after requesters' previous ticket was autoclosed."
  }

  dimension: hours_between_ticket_created_and_previous_autoclosed {
    group_label: "Autoclosed"
    label: "Hs between Ticket Created after previous ticket autoclosed"
    type: number
    sql:  datediff(hours, ${requester_previous_ticket_created_at_time}, ${created_time})  ;;
    value_format_name: duration_hours
    drill_fields: [autoclosed_detail*]
    description: "Total hs between new ticket created after requesters' previous ticket was autoclosed."
  }

  dimension: minutes_between_ticket_created_and_previous_autoclosed {
    group_label: "Autoclosed"
    label: "Minutes between Ticket Created after previous ticket autoclosed"
    type: number
    sql:  datediff(minutes, ${requester_previous_ticket_created_at_time},  ${created_time})  ;;
    value_format_name: duration_minutes
    drill_fields: [autoclosed_detail*]
    description: "Total minutes between new ticket created after requesters' previous ticket was autoclosed."
  }

  measure: average_hours_between_ticket_created_and_previous_autoclosed {
    group_label: "Autoclosed"
    label: "Average Hs between Ticket Created after previous ticket autoclosed"
    type: average
    sql: ${hours_between_ticket_created_and_previous_autoclosed} ;;
    value_format_name: duration_hours
    drill_fields: [autoclosed_detail*]
    description: "Total hs between new ticket created after requesters' previous ticket was autoclosed."
  }

  measure: average_minutes_between_ticket_created_and_previous_autoclosed {
    group_label: "Autoclosed"
    label: "Average Minutes between Ticket Created after previous ticket autoclosed"
    type: average
    sql: ${minutes_between_ticket_created_and_previous_autoclosed} ;;
    value_format_name: duration_minutes
    drill_fields: [autoclosed_detail*]
    description: "Total minutes between new ticket created after requesters' previous ticket was autoclosed."
  }

  dimension: ex_minutes_to_first_assignment {
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_assigned_time}) ;;
    group_label: "HRX dimensions"
    value_format_name: duration_minutes
  }

  dimension: ex_hours_to_first_assignment {
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_assigned_time}) / 60 ;;
    group_label: "HRX dimensions"
    value_format_name: duration_hours
  }

  dimension: ex_minutes_to_first_response {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_response_time}) ;;
    description: "Time in minutes from ticket created to first response from EX."
    value_format_name: duration_minutes
  }

  dimension: ex_hours_to_first_response {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_response_time})/60 ;;
    description: "Time in hours from ticket created to first response from EX."
    value_format_name: duration_hours
  }

  dimension: ex_minutes_to_solve {
    group_label: "HRX dimensions"
    type: number
    sql: TIMESTAMPDIFF(minute, ${created_time}, ${ex_resolution_time}) ;;
    description: "Time in minutes from ticket created to ticket being solved."
    value_format_name: duration_minutes
  }

  dimension: ex_hours_to_solve {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${created_time}, ${ex_resolution_time}) / 60 ;;
    description: "Time in hours from ticket created to ticket being solved."
    value_format_name: duration_hours
  }

  dimension: ex_hours_to_first_solve {
    group_label: "First Solve"
    label: "Hs to First Solve"
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_resolution_time}) / 60  ;;
    description: "Time in hours from ticket created to ticket being solved for the first time."
    value_format_name: duration_hours
  }

  dimension: ex_minutes_to_first_solve {
    group_label: "First Solve"
    label: "Minutes to First Solve"
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_resolution_time})  ;;
    description: "Time in minutes from ticket created to ticket being solved for the first time."
    value_format_name: duration_minutes
  }

#dimension: ex_is_one_touch_solved {
#  group_label: "HRX dimensions"
#  type: yesno
#  sql: coalesce(${tickets.number_of_hrx_public_comments}, 0) = 1 and ${is_solved} = true;;
#  description: "Ticket is solved after only one response from EX specialist."
#}

  dimension: ex_is_first_assignment_inside_sla {
    group_label: "HRX dimensions"
    type: yesno
    sql: ${ex_hours_to_first_assignment} <= 3;;
    description: "EX first response within SLA (3h)."
  }

  dimension: ex_is_first_response_inside_sla {
    group_label: "HRX dimensions"
    type: yesno
    sql: ${ex_hours_to_first_response} <= 24;;
    description: "EX first response took place within SLA (24h)."
  }

  dimension: ex_is_solved_inside_sla {
    group_label: "HRX dimensions"
    type: yesno
    sql: ${ex_hours_to_solve} <= 24 * 5 and ${is_solved} = true;;
    description: "EX ticket is solved within SLA (5d)."
  }

# dimension: ex_is_solved_inside_poa_sla {
#   group_label: "HRX dimensions"
#   type: yesno
#   sql: ${ex_hours_to_solve} <= 3 and ${is_solved} = true;;
#   description: "EX ticket is solved within POA SLA (3h)."
# }

# dimension: ex_is_solved_inside_gp_deposit_sla {
#   group_label: "HRX dimensions"
#   type: yesno
#   sql: ${ex_hours_to_solve} <= 24 and ${is_solved} = true;;
#   description: "EX ticket is solved within GP Deposit SLA (24h)."
# }

# dimension: ex_is_solved_inside_quotes_sla {
#   group_label: "HRX dimensions"
#   type: yesno
#   sql: ${ex_hours_to_solve} <= 0.5 and ${is_solved} = true;;
#   description: "EX ticket is solved within GP Deposit SLA (30min)."
# }

  dimension: ex_is_first_solved_inside_sla {
    group_label: "First Solve"
    label: "Is First Solved below 48hs?"
    type: yesno
    sql: ${ex_hours_to_first_solve} <= 48;;
    description: " ticket is solved for the first time within SLA (48h)."
  }

  dimension: ex_is_first_solved_higher_than_threshold {
    hidden: yes
    type: yesno
    sql:(${ex_minutes_to_first_solve} > coalesce({% parameter sla_time_threshold_in_minutes %}, {% parameter sla_time_threshold_in_hours %}*60, {% parameter sla_time_threshold_in_days %}*24*60)) ;;
    description: "True if response time for First Solve is higher than threshold Parameter"
  }

  dimension: ex_hours_from_created_or_escalated_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${created_raw}, current_timestamp())/60 ;;
    description: "Time in hours from ticket being created for EX to now."
    value_format_name: duration_hours
  }

  dimension: ex_hours_from_last_update_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${updated_raw}, current_timestamp())/60 ;;
    description: "Time in hours from ticket last update to now."
    value_format_name: duration_hours
  }

  dimension: ex_hours_from_last_public_comment_or_update_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, coalesce(${last_hrx_or_payroll_public_comment_created_at_time}, ${updated_raw}), current_timestamp())/60 ;;
    description: "Time in hours from last HRX Public comment or update to now."
    value_format_name: duration_hours
  }

  dimension: ex_days_from_last_public_comment_or_update_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(hour, coalesce(${last_hrx_or_payroll_public_comment_created_at_time}, ${updated_raw}), current_timestamp())/24 ;;
    description: "Time in days from last HRX Public comment or update to now."
    value_format_name: duration_days
  }

  dimension: hours_from_last_agent_public_comment_or_update_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, coalesce(${last_agent_public_comment_created_at_time}, ${updated_raw}), current_timestamp())/60 ;;
    description: "Time in hours from last agent Public comment or update to now."
    value_format_name: duration_hours
  }

  ############################### CX Reporting Filters for Specific Dashes #######################################################

  dimension: is_created_last_2_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${created_raw} is not null
            and ${created_raw} between date_trunc('day', {% parameter date_selector %}) - interval '1 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_created_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${created_raw} is not null
            and ${created_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_closed_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${tickets_history_fact.closed_raw} is not null
            and ${tickets_history_fact.closed_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_created_last_14_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${created_raw} is not null
            and ${created_raw} between date_trunc('day', {% parameter date_selector %}) - interval '13 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_created_last_30_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${created_raw} is not null
            and ${created_raw} between date_trunc('day', {% parameter date_selector %}) - interval '29 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
  }


  dimension: is_created_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${created_raw} is not null
            and ${created_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
  }

  dimension: is_updated_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${zendesk_support_deel__events_history_handling.event_started_at_raw} is not null
            and ${zendesk_support_deel__events_history_handling.event_started_at_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
  }

  dimension: is_created_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${created_raw} is not null
            and ${created_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_closed_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${tickets_history_fact.closed_raw} is not null
            and ${tickets_history_fact.closed_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_updated_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${zendesk_support_deel__events_history_handling.event_started_at_raw} is not null
            and ${zendesk_support_deel__events_history_handling.event_started_at_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_solved_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${tickets_history_fact.solved_raw} is not null
            and ${tickets_history_fact.solved_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
  }

  dimension: is_solved_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${tickets_history_fact.solved_raw} is not null
            and ${tickets_history_fact.solved_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
  }

  dimension: is_solved_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${tickets_history_fact.solved_raw} is not null
            and ${tickets_history_fact.solved_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
  }


  dimension_group: solved {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql:${tickets_history_fact.solved_raw} ;;
  }

##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Actionable by Deel

  measure: HRX_daily_tasks {
    drill_fields: [HRX_ticket_detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: side_escalated_tickets {
    drill_fields: [side_ticket_escalated_detail*]
    hidden:yes
    sql: 1=1 ;;
  }



  measure: days_since_last_updated {
    group_label: "Processing Times"
    type: number
    sql: datediff(hour, max(${last_updated_time}), current_timestamp())/24;;
    value_format: "0.0"
    description: "Custom calculation to get the time between current date & last status update"
  }

  measure: average_hours_between_ticket_breached_and_following_status_update {
    label: "TPT Status Update after Breach Avg Hs"
    group_label: "SLAs - Actions after Breach"
    type: average
    sql: ${hours_between_ticket_breached_and_following_status_update} ;;
    value_format_name: duration_hours
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Total hs between ticket TPT breached and following status update."
  }

  measure: count_status_updated_after_breach_within_24hs {
    label: "TPT Status Update after breach within 24hs Count"
    group_label: "SLAs - Actions after Breach"
    type: count_distinct
    sql: case
            when ${are_hours_between_ticket_breached_and_following_status_update_less_24} = 'Yes' then ${id}
         end ;;
    filters: [are_hours_between_ticket_breached_and_following_status_update_less_24: "Yes"]
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Total Processing Time: Count TPT SLAs with status Update after breach within 24hs"
  }

  measure: pct_status_updated_after_breach_within_24hs {
    label: "TPT Status Update after breach within 24hs %"
    group_label: "SLAs - Actions after Breach"
    type: number
    sql: 1.00 * ${count_status_updated_after_breach_within_24hs}/nullif(${count},0) ;;
    drill_fields: [sla_requester_wait_time_detail*]
    value_format_name: percent_1
    description: "Total Processing Time: Percentage TPT SLAs with status Update after breach within 24hs"
  }

  measure: average_hours_between_ticket_breached_and_following_comment {
    label: "TPT Comment after Breach Avg Hs"
    group_label: "SLAs - Actions after Breach"
    type: average
    sql: ${hours_between_ticket_breached_and_following_comment} ;;
    value_format_name: duration_hours
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Total hs between ticket TPT breached and following Comment."
  }

  measure: count_comment_after_breach_within_24hs {
    label: "TPT Comment after breach within 24hs Count"
    group_label: "SLAs - Actions after Breach"
    type: count_distinct
    sql: case
            when ${are_hours_between_ticket_breached_and_following_comment_less_24} = 'Yes' then ${id}
         end ;;
    filters: [are_hours_between_ticket_breached_and_following_comment_less_24: "Yes"]
    drill_fields: [sla_requester_wait_time_detail*]
    description: "Count TPT SLAs with Comment after breach within 24hs"
  }

  measure: pct_comment_after_breach_within_24hs {
    label: "TPT Comment after breach within 24hs %"
    group_label: "SLAs - Actions after Breach"
    type: number
    sql: 1.00 * ${count_comment_after_breach_within_24hs}/nullif(${count},0) ;;
    drill_fields: [sla_requester_wait_time_detail*]
    value_format_name: percent_1
    description: "Percentage TPT SLAs with Comment after breach within 24hs"
  }

  measure: count_absorbed{
    label: "Count Absorbed"
    group_label: "Absorption"
    type: count_distinct
    filters: {
      field: is_absorbed
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets that are considered L1 or L2 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: count_absorbed_v2{
    label: "Count Absorbed"
    group_label: "Absorption V2"
    type: count_distinct
    filters: {
      field: is_absorbed_v2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets that are considered L1 or L2 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: count_l1_absorbed{
    label: "Count L1 Absorbed"
    group_label: "Absorption"
    type: count_distinct
    filters: {
      field: is_l1_absorbed
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets that are considered L1 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: count_l1_absorbed_v2 {
    label: "Count L1 Absorbed"
    group_label: "Absorption V2"
    type: count_distinct
    filters: {
      field: is_l1_absorbed_v2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets that are considered L1 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: count_l2_absorbed{
    label: "Count L2 Absorbed"
    group_label: "Absorption"
    type: count_distinct
    filters: {
      field: is_l2_absorbed
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets that are considered L2 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: count_l2_absorbed_v2 {
    label: "Count L2 Absorbed"
    group_label: "Absorption V2"
    type: count_distinct
    filters: {
      field: is_l2_absorbed_v2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets that are considered L2 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: pct_l1_absorbed {
    label: "% L1 Absorbed"
    group_label: "Absorption"
    type: number
    sql: ${count_l1_absorbed} / nullif(${count_absorbed}, 0) ;;
    value_format_name: percent_1
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets L1 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: pct_l1_absorbed_v2 {
    label: "% L1 Absorbed"
    group_label: "Absorption V2"
    type: number
    sql: ${count_l1_absorbed_v2} / nullif(${count_absorbed_v2}, 0) ;;
    value_format_name: percent_1
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets L1 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: pct_l2_absorbed {
    label: "% L2 Absorbed"
    group_label: "Absorption"
    type: number
    sql: ${count_l2_absorbed} / nullif(${count_absorbed}, 0) ;;
    value_format_name: percent_1
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets L2 absorbed
    Business Owner: Hamdy Mohamed."
  }

  measure: pct_l2_absorbed_v2 {
    label: "% L2 Absorbed"
    group_label: "Absorption V2"
    type: number
    sql: ${count_l2_absorbed_v2} / nullif(${count_absorbed_v2}, 0) ;;
    value_format_name: percent_1
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets L2 absorbed
    Business Owner: Hamdy Mohamed."
  }

  ##### NEW ESCALATIONS MEASURES #####

  measure: count_l1_to_l2_escalated_tickets {
    label: "Count L1 Escalated to L2"
    group_label: "[NEW] Escalation Counts"
    type: count_distinct
    filters: {
      field: is_escalated_l1_to_l2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [escalation_detail*]
    description: "Count of tickets that were escalated from L1"
  }

  measure: count_l1_customer_support_tickets {
    label: "Count L1 Support Tickets"
    group_label: "Count"
    type: count_distinct
    filters: {
      field: is_l1_customer_support_ticket
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count of tickets that are L1 Support tickets"
  }

  measure: count_tickets_with_escalations {
    label: "Count Tickets with Any Escalations"
    group_label: "[NEW] Escalation Counts"
    type: count_distinct
    filters: {
      field: has_escalations
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [escalation_detail*]
    description: "Count of tickets that were escalated"
  }

  measure: count_tickets_with_zd_escalations {
    label: "Count Tickets with ZD Escalations"
    group_label: "[NEW] Escalation Counts"
    type: count_distinct
    filters: {
      field: has_zd_escalations
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [escalation_detail*]
    description: "Count of tickets that were escalated to Zendesk"
  }

  measure: count_tickets_with_jira_escalations {
    label: "Count Tickets with Jira Escalations"
    group_label: "[NEW] Escalation Counts"
    type: count_distinct
    filters: {
      field: has_jira_escalations
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [escalation_detail*]
    description: "Count of tickets that were escalated to Jira"
  }

  measure: escalation_rate_cx_to_l2_v2 {
    label: "Escalation Rate (CX to L2)"
    group_label: "[NEW] Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_l1_to_l2_escalated_tickets} / nullif(${count_l1_customer_support_tickets},0);;
    drill_fields: [escalation_detail*]
    description: "Number of tickets that started in L1 Support, that were escalated (this is the opposite of Absorption Rate)"
  }

  measure: count_escalations {
    label: "Count All Escalations"
    group_label: "[NEW] Escalation Counts"
    type: sum
    sql: ${direct_escalations};;
    drill_fields: [escalation_detail*]
    description: "Total number of escalations, including ZD and Jira"
  }

  measure: count_escalations_to_zd {
    label: "Count Escalations to ZD"
    group_label: "[NEW] Escalation Counts"
    type: sum
    sql: ${direct_zd_escalations};;
    drill_fields: [escalation_detail*]
    description: "Total number of escalations to ZD"
  }

  measure: count_escalations_to_jira {
    label: "Count Escalations to Jira"
    group_label: "[NEW] Escalation Counts"
    type: sum
    sql: ${direct_jira_escalations};;
    drill_fields: [escalation_detail*]
    description: "Total number of escalations to Jira"
  }

  measure: count_incorrect_escalations {
    label: "Count Incorrect Escalations"
    group_label: "[NEW] Escalation Counts"
    type: sum
    sql: ${incorrect_escalations_from_this_ticket};;
    drill_fields: [escalation_detail*]
    description: "Total number of incorrect escalations from these tickets, including ZD and Jira"
  }

  measure: count_incorrect_escalations_to_zd {
    label: "Count Incorrect Escalations to ZD"
    group_label: "[NEW] Incorrect Escalation Counts"
    type: sum
    sql: ${incorrect_zd_escalations_from_this_ticket};;
    drill_fields: [escalation_detail*]
    description: "Total number of incorrect escalations to Zfrom these tickets"
  }

  measure: count_incorrect_escalations_to_jira {
    label: "Count Incorrect Escalations to Jira"
    group_label: "[NEW] Incorrect Escalation Counts"
    type: sum
    sql: ${incorrect_jira_escalations_from_this_ticket};;
    drill_fields: [escalation_detail*]
    description: "Total number of incorrect escalations to Jira from these tickets"
  }

  measure: count_incorrectly_escalated_tickets {
    hidden: yes
    label: "Count Incorrectly Escalated Tickets"
    group_label: "[NEW] Incorrect Escalation Counts"
    type: count_distinct
    sql: ${id};;
    filters: {
      field: is_incorrectly_escalated_ticket
      value: "Yes"
    }
    drill_fields: [ticket_escalated_detail*]
    description: "Total number of tickets that were escalated incorrectly"
  }

  measure: count_escalated_tickets {
    label: "Count Escalated ZD Tickets"
    group_label: "[NEW] Escalation Counts"
    type: count_distinct
    sql: ${id};;
    filters: {
      field: is_this_an_escalated_ticket
      value: "Yes"
    }
    drill_fields: [ticket_escalated_detail*]
    description: "Total number of tickets that were escalated"
  }

  measure: pct_incorrect_escalations {
    label: "Incorrect Escalation Rate"
    group_label: "[NEW] Incorrect Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_incorrect_escalations} / nullif(${count_escalations},0);;
    drill_fields: [ticket_escalated_detail*]
    description: "Number of escalations that that were declined and de-escalated"
  }

  measure: pct_incorrect_zd_escalations {
    label: "Incorrect Zendesk Escalation Rate"
    group_label: "[NEW] Incorrect Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_incorrect_escalations_to_zd} / nullif(${count_escalations_to_zd},0);;
    drill_fields: [ticket_escalated_detail*]
    description: "Number of ZD escalations that that were declined and de-escalated"
  }

  measure: pct_incorrect_jira_escalations {
    label: "Incorrect Jira Escalation Rate"
    group_label: "[NEW] Incorrect Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_incorrect_escalations_to_jira} / nullif(${count_escalations_to_jira},0);;
    drill_fields: [ticket_escalated_detail*]
    description: "Number of Jira escalations that that were declined and de-escalated"
  }

  measure: pct_tickets_with_escalations {
    label: "Escalation Rate (any team)"
    group_label: "[NEW] Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_tickets_with_escalations} / nullif(${count},0);;
    drill_fields: [escalation_detail*]
    description: "Number of tickets that have an escalation out of all tickets"
  }

  measure: pct_tickets_with_zd_escalations {
    label: "Escalation Rate to ZD"
    group_label: "[NEW] Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_tickets_with_zd_escalations} / nullif(${count},0);;
    drill_fields: [escalation_detail*]
    description: "Number of tickets that have escalations to Zendesk out of all tickets"
  }

  measure: pct_tickets_with_jira_escalations {
    label: "Escalation Rate to Jira"
    group_label: "[NEW] Escalation Rates"
    type: number
    value_format: "0.00%"
    sql: ${count_tickets_with_jira_escalations} / nullif(${count},0);;
    drill_fields: [escalation_detail*]
    description: "Number of tickets that have escalations to Jira out of all tickets"
  }


  ###############

  measure: median_times_reopened {
    group_label: "Reopens"
    type: number
    sql: median(${times_reopened}) ;;
    drill_fields: [ticket_detail*]
    description: "Median times a Ticket was reopened."
  }

  measure: avg_times_reopened {
    group_label: "Reopens"
    type: average
    value_format: "0.00"
    sql: ${times_reopened} ;;
    drill_fields: [ticket_detail*]
    description: "Average times a Ticket was reopened."
  }

  measure: count_cx_escalated_tickets {
    label: "Count Cx Escalated to L2"
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_l1_to_l2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count Tickets Escalated by CX to any external team . Are considered tickets with any of these tags: ('escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'l2_slack_consult', 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx')"
  }

  #measure: count_l1_escalated_to_l2_support{
  #  group_label: "Escalations"
  #  type: count_distinct
  #  filters: {
  #    field: has_tag_l1_escalated_to_l2_support
  #    value: "Yes"
  #  }
  #  sql: ${id};;
  #  drill_fields: [ticket_detail*]
  #  description: "Count  tickets with any of these tags: ('escalated_to_l2_support')"
  #}

  measure: count_cx_escalated_to_any_team {
    label: "Count L1 Escalated to any Team (CX Country Specs Or L2 External Teams)"
    group_label: "Escalations"
    type: count_distinct
    filters: [is_escalated_by_cx: "Yes"]
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count Tickets Escalated by CX to external teams or other CX Groups. Are considered tickets with any of these tags: ('escalated_to_l2_support', 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'l2_slack_consult', 'escalate_to_emp_exp', 'sent_to_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', pop_request_dlocal')"
  }

  measure: count_escalated_from_support_tag {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: has_tags_escalated_from_support
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with 'escalated_from_support' tag"
  }

  measure: count_cx_l2_misescalated {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: has_tags_l2_misescalated
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'l2_misescalated'"
  }

  # measure: count_tickets_with_tag_frt_is_breached{
  #   label: "FRT Breached Count"
  #   group_label: "DEPRECATED SLAS"
  #   type: count_distinct
  #   filters: {
  #     field: has_tags_frt_is_breached
  #     value: "Yes"
  #   }
  #   sql: ${id};;
  #   drill_fields: [ticket_detail*]
  #   description: "Count tickets with tag 'frt_is_breached' & 'notify_control_1' - SoP v2"
  # }

  # measure: pct_with_tag_frt_is_breached {
  #   label: "FRT Breached %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   sql: ${count_tickets_with_tag_frt_is_breached} / nullif(${count}, 0) ;;
  #   value_format_name: percent_1
  #   drill_fields: [ticket_detail*]
  #   description: "Percentage of tickets with tag 'frt_is_breached' & 'notify_control_1' - SoP v2"
  # }

  # measure: pct_without_tag_frt_is_breached {
  #   label: "FRT Adherence %"
  #   group_label: "DEPRECATED SLAS"
  #   type: number
  #   value_format: "0.00\%"
  #   sql: 100 - (${count_tickets_with_tag_frt_is_breached} / nullif(${count}, 0)) ;;
  #   drill_fields: [ticket_detail*]
  #   description: "Percentage of tickets without tag 'frt_is_breached' & 'notify_control_1' - SoP v2"
  # }



  ######## Escalations #################

  measure: count_cx_escalated_to_fincrime {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_fincrime
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'escalate_to_kyc'"
  }

  measure: count_cx_escalated_to_mobility {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_mobility
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'escalated_to_mobility', 'l2_escalated_to_mobility'"
  }

  measure: count_cx_escalated_to_ex {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_ex
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tags: ('escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalated_to_mobility')"
  }

  measure: count_cx_escalated_to_sales {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_sales
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'escalate_to_sales'"
  }

  measure: count_cx_escalated_to_payroll{
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_payroll
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'escalated_to_payroll'"
  }

  measure: count_cx_escalated_to_techops{
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_techops
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'escalated_to_techops'"
  }

  measure: count_tickets_sent_to_fastlane{
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_sent_to_fastlane
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets sent to Fastlane( have tags: 'fastlane_approved' or 'fastlane_declined'"
  }

  measure: count_cx_escalated_to_csm {
    group_label: "Escalations"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_csm
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with CSM Escalation tags ('escalate_to_csm', 'sent_to_csm')"
  }




  ################################

  measure: count_tickets_with_tag_client_churn_risk {
    group_label: "CX to CSM measures"
    type: count_distinct
    filters: {
      field: has_tag_client_churn_risk
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with 'client_churn_risk' tag"
  }

  measure: count_tickets_with_tag_csm_to_call_client_or_request_to_call_client {
    group_label: "CX to CSM measures"
    type: count_distinct
    filters: {
      field: has_tag_csm_to_call_client_or_request_to_call_client
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with 'csm_to_call_client_or_request_to_call_client' tags"
  }

  measure: count_tickets_with_tag_upset_client {
    group_label: "CX to CSM measures"
    type: count_distinct
    filters: {
      field: has_tag_upset_client
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with 'upset_client' tag "
  }

#  measure: count_norah_tickets {
#    group_label: "CX measures"
#    label: "Count Norah tickets"
#    type: count_distinct
#    filters: {
#      field: is_norah
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count  tickets with 'Norah' tag "
#  }
#
#  measure: count_norah_escalated_tickets {
#    group_label: "CX measures"
#    label: "Count Norah tickets"
#    type: count_distinct
#    filters: {
#      field: is_norah_escalated_by_cx
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count  tickets with 'Norah' tag  & any Escalated by CX tag ('escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalated_to_mobility')"
#  }
#
#
#  measure: count_csm_emails {
#    group_label: "CX measures"
#    label: "Count CSM Emails"
#    type: count_distinct
#    filters: {
#      field: is_csm_email
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count  tickets with 'csm_email' tag"
#  }
#
#  measure: count_csm_emails_to_norah {
#    group_label: "CX measures"
#    label: "Count CSM Emails Sent to Norah"
#    type: count_distinct
#    filters: {
#      field: is_csm_email_to_norah
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count  tickets with 'Norah' & 'csm_email' tag"
#  }
#
#  measure: count_csm_emails_to_norah_ex {
#    group_label: "CX measures"
#    label: "Count CSM Norah Emails Sent to EX1 "
#    type: count_distinct
#    filters: {
#      field: is_csm_email_to_norah_ex1
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count  tickets with 'Norah' & 'csm_email' tag sent to group 'Employee Experience'"
#  }
#
#  measure: count_slack_norah_tickets {
#    group_label: "CX measures"
#    label: "Count Slack Norah Tickets"
#    type: count_distinct
#    filters: {
#      field: is_slack_norah
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count Tickets with 'halp' tag"
#  }
#
#  measure: count_csm_owned_tickets {
#    group_label: "CX measures"
#    label: "Count CSM Owned tickets"
#    type: count_distinct
#    filters: {
#      field: is_csm_owned
#      value: "Yes"
#    }
#    sql: ${id};;
#    drill_fields: [ticket_detail*]
#    description: "Count  tickets with 'Norah' & 'csm_email' tag not sent to other Zendesk Groups"
#  }

  measure: cx_first_resolution_rate {
    group_label: "CX measures"
    label: "% First Resolution Rate (not Escalated)"
    type: number
    value_format: "0.00\%"
    sql: 100 - (1.00 * ${count_cx_escalated_tickets} /nullif(${count},0) * 100) ;;
    drill_fields: [ticket_escalated_detail*]
    description: "Percentage of tickets with CX escalated tag ('escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility', 'l2_slack_consult', 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx')"
  }

  measure: cx_to_any_team_escalation_rate {
    label: "% Tickets Escalated to any Team (CX Country Specs Or L2 External Teams)"
    group_label: "Escalations"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_cx_escalated_to_any_team} /nullif(${count},0) * 100 ;;
    drill_fields: [ticket_escalated_detail*]
    description: "Percentage of tickets with tags ('escalated_to_l2_support','escalated_to_payroll', 'escalated_to_employee_exp', 'jira_escalated', 'escalated_to_mobility', 'escalated_to_fintech', 'l2_slack_consult',  'l2_escalated_to_payroll', 'l2_escalated_to_mobility', 'l2_escalated_to_hrx')"
  }



  measure: avg_minutes_to_first_status_update {
    label: "First Status Update Avg Minutes"
    group_label: "Processing Times"
    type: average
    sql:  ${minutes_to_first_status_update} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Average minutes from ticket being assigned to CX to first  status change."
  }

  measure: median_minutes_to_first_status_update {
    label: "First Status Update Median Minutes"
    group_label: "Processing Times"
    type: number
    sql:  median(${minutes_to_first_status_update}) ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
    description: "Median minutes from ticket being assigned for CX to first  status change."
  }

  measure: count_incorrectly_escalated {
    group_label: "Escalations"
    type: count_distinct
    sql: case when ${was_incorrectly_escalated} = 'Yes' then ${id} end ;;
    filters: [was_incorrectly_escalated: "Yes"]
    drill_fields: [ticket_escalated_detail*]
    description: "Counts when ZD ticket has the following tags: ('deescalate_to_support', 'l1_incorrect_level_raise', 'l2_unknown_decrease_to_l1_comment_added') or if the JIRA Issue linked to the Zendesk ticket has the following field: corresponding_type_of_this_request = 'Incorrectly Requested'."
  }

  measure: incorrectly_escalated_percentage {
    group_label: "Escalations"
    type: number
    value_format: "0.00%"
    sql: ${count_incorrectly_escalated}* 1.0 /NULLIF(${count_cx_escalated_tickets},0) ;;
    drill_fields: [ticket_escalated_detail*]
    description: "Percentage of ZD tickets that have the following tags: ('deescalate_to_support', 'l1_incorrect_level_raise', 'l2_unknown_decrease_to_l1_comment_added') or if the JIRA Issue linked to the Zendesk ticket has the following field: corresponding_type_of_this_request = 'Incorrectly Requested'."
  }

  measure: count_incorrect_level_raise_reason {
    group_label: "Escalations"
    type: count_distinct
    sql: case when ${has_incorrect_level_raise_reason} = 'Yes' then ${id} end ;;
    filters: [has_incorrect_level_raise_reason: "Yes"]
    drill_fields: [ticket_escalated_detail*]
    description: "Counts when Ticket has any of the following Internal Help tags: 'Escalation  - Spekit - missing/unclear info', 'Escalation - L2 process not documented', 'Escalation - CKB - unclear/missing info', 'Assistance - Spekit - missing/unnecessary info', 'Assistance - CKB - unclear/missing info', 'Assistance - no defined process '."
  }

  measure: incorrect_level_raise_reason_percentage {
    group_label: "Escalations"
    type: number
    value_format: "0.00%"
    sql: ${count_incorrect_level_raise_reason}* 1.0 /NULLIF(${count_cx_escalated_to_payroll} + ${count_cx_escalated_to_payroll},0) ;;
    drill_fields: [ticket_escalated_detail*]
    description: "Percentage of Tickets that have tag tag_l1_incorrect_level_raise_at / L1 tickets Escalated to Payroll or HRX"
  }

  measure: count_jira_escalated {
    group_label: "Escalations"
    type: count_distinct
    sql: case when ${is_jira_escalated} = 'Yes' then ${id} end ;;
    filters: [is_jira_escalated: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_jira_escalated_to_engineering_l3 {
    label: " Count JIRA Escalated to Eng (L3)"
    group_label: "Escalations"
    type: count_distinct
    sql: case when ${is_escalated_to_jira_eng_l3} = 'Yes' then ${id} end ;;
    filters: [is_escalated_to_jira_eng_l3: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: pct_jira_escalated_to_engineering_l3 {
    label: " % JIRA Escalated to Eng (L3)"
    group_label: "Escalations"
    type: number
    value_format: "0.0%"
    sql: ${count_jira_escalated_to_engineering_l3}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_cx_slack_escalated {
    label: "Count CX Escalated to Slack Consult"
    group_label: "Escalations"
    type: count_distinct
    sql: case when ${is_cx_escalated_to_slack} = 'Yes' then ${id} end ;;
    filters: [is_cx_escalated_to_slack: "Yes"]
    drill_fields: [ticket_escalated_detail*]
    description: "Count tickets Tickets Escalated by CX to Slack Consult (HRX/PRM). Tickets that have these tags combination are considered as a CX Escalation to Slack(HRX/PRM): they have the tag 'l2_slack_consult' but do not have any other escalation tags ( to prevent gaps in escalation flows)'
    Business Owner: Hamdy Mohamed."
  }

  measure: count_voicemail_tickets {
    type: count_distinct
    label: "Count Voicemail Tickets"
    group_label: "CX measures"
    sql: case when ${has_l1_voice_mail_tag} = 'Yes' then ${id} end ;;
    filters: [has_l1_voice_mail_tag: "Yes"]
    drill_fields: [ticket_detail*]
    description: "Count tickets with the following voicemail tags: 'l1_voice_mail'
    Business Owner: Eyal Zur."
  }

  measure: count_tickets_with_pod_reassigments_l1 {
    type: count_distinct
    label: "Count Tickets with POD reassignments (L1)"
    group_label: "CX measures"
    sql: case when ${has_cx_transfer_to_another_pod_tag} = 'Yes' then ${id} end ;;
    filters: [has_cx_transfer_to_another_pod_tag: "Yes"]
    drill_fields: [ticket_detail*]
    description: "Count tickets that has any tag starting like this:('cx_transfer_to_')
    Business Owner: Eyal Zur."
  }

  measure: pct_tickets_with_pod_reassigments_l1 {
    group_label: "CX measures"
    label: "% Tickets with POD reassignments (L1) "
    type: number
    value_format_name: percent_0
    sql: 1.00 * ${count_tickets_with_pod_reassigments_l1}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets that has any tag starting like this:('cx_transfer_to_')
    Business Owner: Eyal Zur."
  }


  ###################
  #                 #
  # MEASURES FOR BO #
  ###################


  measure: count_abandoned_chats {
    group_label: "CX measures"
    label: "Count Abandoned Chats"
    type: count_distinct
    filters: {
      field: is_chat_abandoned_by_enduser_after_5m_rt
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count chats enduser never replied back (and first response time was higher than 5m)"
  }

  measure: count_chats_with_tag_non_responsive {
    group_label: "CX measures"
    label: "Count chats tagged as Non-Responsive"
    type: count_distinct
    filters: {
      field: has_tags_user_non_responsive
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count chats tagged as 'other__user_is_non-responsive_from_the_initial_message'"
  }

  measure: pct_abandoned_chats {
    group_label: "CX measures"
    label: "% abandoned chats "
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_abandoned_chats}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    description: "Percentage of chats enduser never replied back (and first response time was higher than 5m)"
  }

  measure: pct_nonresponsive {
    group_label: "CX measures"
    label: "% Non-Responsive "
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_chats_with_tag_non_responsive}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    description: "Percentage of chats tagged as 'other__user_is_non-responsive_from_the_initial_message'"
  }

  measure: count_absorption_opportunity {
    group_label: "Absorption"
    label: "Count Absorption Opportunity"
    type: count_distinct
    filters: {
      field: can_be_handled_by_the_support_team
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*, can_be_handled_by_the_support_team]
    description: "Total tickets where field 'Do you think this ticket can be handled by the support team?*' = Yes"
  }


  #}

}
