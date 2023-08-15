include: "tickets.view.lkml"

view: tickets{
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets ;;

  ### Field descriptions source: https://developer.zendesk.com/rest_api/docs/support/tickets

  parameter: name_select {
    type: string
  }

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.ticket_id ;;
    link: {
      label: "Zendesk Ticket Lookup"
      url: "/dashboards/zendesk::ticket_lookup?Ticket={{ value }}"
      icon_url: "http://www.looker.com/favicon.ico"
    }
    description: "Primary Key Ticket identifier used by Zendesk"
  }

  dimension: id_direct_link {
    type: number
    sql: ${id} ;;
    hidden: no
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to view ticket in Zendesk"
  }

  dimension: ticket_linked_organization_id {
    type: number
    sql: ${TABLE}.ticket_linked_organization_id ;;
    description: "Organization ID tag inserted in ticket"
  }

  dimension: dash_title {
    hidden: yes
    type: string
    sql: 'foo' ;;
    html: <font color="#000000" size="8"><center>Leaderboards</center></font> ;;
  }

  dimension: allow_channelback {
    type: yesno
    sql: ${TABLE}.is_allow_channelback ;;
    description: "Is false if channelback is disabled, true otherwise. Only applicable for channels framework ticket"
  }

  dimension: assignee_id {
    type: number
    sql: ${TABLE}.assignee_id ;;
    description: "The agent currently assigned to the ticket"
  }

  dimension: brand_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.brand_id ;;
    description: "Enterprise only. The ID of the brand a ticket is associated with"
  }

  dimension_group: created {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.created_at ;;
    description: "This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends in issue creation over time."
  }

  dimension: created_30m_interval {
    type: date_time
    sql: ${TABLE}.created_half_interval ;;
    html: {{ rendered_value | date: "%R" }};;
    description: "This dimension groups the creating timestamp in 30 minutes intervals."
  }

  dimension: custom_root_cause_support {
    type: string
    sql: ${TABLE}.custom_root_cause_support ;;
  }

  dimension: custom_root_cause_employee_experience {
    type: string
    sql: ${TABLE}.custom_root_cause_employee_experience_ ;;
  }

  dimension: core_ops_program {
    type: string
    sql: ${TABLE}.core_ops_program ;;
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.custom_timezone ;;
  }

  dimension: ex_escalated_ticket {
    type: string
    sql: ${TABLE}.custom_ex_escalated_ticket ;;
  }

  dimension: ticket_escalated_from {
    type: string
    sql: ${TABLE}.custom_ticket_escalated_from ;;
    html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
  }

  dimension: ticket_escalated_from_priority {
    type: string
    sql: ${TABLE}.ticket_escalated_from_priority ;;
  }

  dimension_group: ticket_escalated_from_created {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.ticket_escalated_from_created_at ;;
  }

  dimension: fin_crime_escalated_ticket {
    type: string
    sql: ${TABLE}.custom_fin_crime_escalated_ticket ;;
  }

  dimension: payroll_escalated_ticket {
    type: string
    sql: ${TABLE}.custom_payroll_escalated_ticket ;;
  }

  dimension: legal_escalated_ticket {
    type: string
    sql: ${TABLE}.custom_legal_escalated_ticket ;;
  }

  dimension: mobility_escalated_ticket {
    type: string
    sql: ${TABLE}.custom_mobility_escalated_ticket ;;
  }

  dimension: global_payroll_escalated_ticket {
    type: string
    sql: ${TABLE}.custom_global_payroll_escalated_ticket ;;
  }

  dimension: escalated_side_ticket_id {
    type: string
    sql: ${TABLE}.escalated_side_ticket ;;
    html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
  }

  dimension: escalated_side_ticket_status {
    type: string
    sql: ${TABLE}.escalated_side_ticket_status ;;
  }

  dimension: escalated_side_ticket_priority {
    type: string
    sql: ${TABLE}.escalated_side_ticket_priority ;;
  }

  dimension: escalated_ticket_assignee {
    type: string
    sql: ${TABLE}.escalated_ticket_assignee ;;
  }


### this dimension is to know the group the escalated ticket was assigned to and calculate measures
  dimension: escalated_ticket_handoffed_to {
    type: string
    sql: ${TABLE}.escalated_ticket_handoffed_to ;;
  }

  dimension_group: escalated_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.max_escalated_at ;;
  }

  dimension_group: claimed_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.claimed_at ;;
  }

  dimension_group: handoff_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_handoff_at ;;
  }

  dimension: hs_since_handoff{
    type: number
    sql: datediff(hour, ${handoff_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: handoff_destination {
    type: string
    sql: ${TABLE}.handoff_destination ;;
  }

  dimension: is_delayed_handoff {
    type: yesno
    sql: ${TABLE}.is_delayed_handoff ;;
    description: "Is true if a ticket has been escalated and on-hold for more than 24hs"
  }

  dimension: is_handoffed {
    type: yesno
    sql: ${TABLE}.handoff_destination is not null ;;
    description: "Is true if a ticket has been escalated internally in ZD"
  }

  dimension: is_jira_escalated {
    type: yesno
    sql: ${TABLE}.jira_escalated_at is not null ;;
    description: "Is true if a ticket has been escalated to JIRA in ZD"
  }

  dimension: is_submitted_during_employee_onboarding {
    type: yesno
    sql: ${TABLE}.is_submitted_during_employee_onboarding ;;
    description: "Ticket was created between starting employee onboarding and last update of onboarding or onbording completion."
  }

  dimension_group: jira_escalated_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.jira_escalated_at ;;
  }

  dimension: jira_escalated_team_owner {
    type: string
    sql: ${TABLE}.jira_escalated_team_owner ;;
  }

  dimension: is_l2_handoff_confirmed {
    type: yesno
    sql: ${TABLE}.is_l2_handoff_confirmed ;;
    description: "Is true if a handoff ticket has been confirmed by L2"
  }

  dimension: is_handoff_breached {
    type: yesno
    sql: ${TABLE}.is_handoff_breached ;;
    description: "Is true if a handoff ticket has been breached"
  }

  dimension_group: handoff_breach_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.tag_handoff_breach_at ;;
  }

  dimension: hs_since_handoff_breach{
    type: number
    sql: datediff(hour, ${handoff_breach_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: is_internally_breached {
    type: yesno
    sql: ${TABLE}.is_internally_breached ;;
    description: "Is true if a ticket has been internally breached (1st level)"
  }

  dimension_group: internal_breach_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.tag_internal_breach_at ;;
  }

  dimension: hs_since_internal_breach{
    type: number
    sql: datediff(hour, ${internal_breach_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: is_externally_breached {
    type: yesno
    sql: ${TABLE}.is_externally_breached ;;
    description: "Is true if a ticket has been externally breached (2nd level)"
  }

  dimension_group: externally_breach_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.tag_external_breach_at ;;
  }

  dimension: hs_since_external_breach{
    type: number
    sql: datediff(hour, ${externally_breach_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: is_extendedly_breached {
    type: yesno
    sql: ${TABLE}.is_extendedly_breached ;;
    description: "Is true if a ticket has been extendedly breached (3rd level)"
  }

  dimension_group: extendedly_breach_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.tag_extended_breach_at ;;
  }

  dimension: hs_since_extended_breach{
    type: number
    sql: datediff(hour, ${extendedly_breach_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: is_resolution_sla_breached {
    type: yesno
    sql: ${TABLE}.is_resolution_sla_breached ;;
    description: "Is true if agent work time was breached at least once."
  }

  dimension: is_requester_wait_time_sla_breached {
    type: yesno
    sql: ${TABLE}.is_requester_wait_time_sla_breached ;;
    description: "Is true if agent requester wait time was breached at least once."
  }

  dimension: is_first_reply_sla_breached {
    type: yesno
    sql: ${TABLE}.is_first_reply_sla_breached ;;
    description: "Is true if First Reply Time was breached at least once."
  }

  dimension: is_resolution_or_frt_breached {
    type: yesno
    sql: ${is_resolution_sla_breached} = 'Yes' or ${is_first_reply_sla_breached} = 'Yes' ;;
    description: "Is true if First Reply Time or Resolution Time was breached at least once."
  }

  dimension: is_next_reply_sla_breached {
    type: yesno
    sql: ${TABLE}.is_next_reply_sla_breached ;;
    description: "Is true if Next Reply Time was breached at least once."
  }

  dimension: avg_minutes_first_reply_time {
    type: number
    hidden: yes
    sql: ${TABLE}.avg_min_first_reply_time ;;
    description: "Avg First Reply Time SLA Response."
  }

  measure: average_minutes_first_reply_time {
    group_label: "CX measures"
    type: average
    value_format: "0.00"
    sql: ${avg_minutes_first_reply_time} ;;
    drill_fields: [breached_at_detail*]
  }

  measure: average_hs_first_reply_time {
    group_label: "CX measures"
    type: average
    value_format: "0.00"
    sql: ${avg_minutes_first_reply_time}/60 ;;
    drill_fields: [breached_at_detail*]
  }

  dimension: avg_minutes_next_reply_time {
    type: number
    sql: ${TABLE}.avg_min_next_reply_time ;;
    description: "Avg Next Reply Time SLA Response."
  }

  measure: average_minutes_next_reply_time {
    group_label: "CX measures"
    type: average
    value_format: "0.00"
    sql: ${avg_minutes_next_reply_time} ;;
    drill_fields: [breached_at_detail*]
  }

  measure: average_hs_next_reply_time {
    group_label: "CX measures"
    type: average
    value_format: "0.00"
    sql: ${avg_minutes_next_reply_time}/60 ;;
    drill_fields: [breached_at_detail*]
  }

  dimension_group: resolution_time_breached_at {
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
    sql: ${TABLE}.agent_work_time_breached_at ;;
  }

  dimension_group: requester_wait_time_breached_at {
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
    sql: ${TABLE}.requester_wait_time_breached_at ;;
  }

  dimension: hs_since_resolution_time_breach{
    type: number
    sql: datediff(hour, ${resolution_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: days_since_resolution_time_breach{
    type: number
    sql: datediff(day, ${resolution_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension_group: first_reply_time_breached_at {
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
    sql: ${TABLE}.first_reply_time_breached_at ;;
  }

  dimension: hs_since_first_reply_time_breach{
    type: number
    sql: datediff(hour, ${first_reply_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: days_since_first_reply_time_breach{
    type: number
    sql: datediff(day, ${first_reply_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension_group: next_reply_time_breached_at {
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
    sql: ${TABLE}.next_reply_time_breached_at ;;
  }

  dimension: hs_since_next_reply_time_breach{
    type: number
    sql: datediff(hour, ${next_reply_time_breached_at_raw}, CURRENT_TIMESTAMP())  ;;
  }

  dimension: agent_work_time_sla_name {
    type: string
    sql: ${TABLE}.agent_work_time_sla_name ;;
  }

  dimension: first_reply_time_sla_name {
    type: string
    sql: ${TABLE}.first_reply_time_sla_name ;;
  }

  dimension: next_reply_time_sla_name {
    type: string
    sql: ${TABLE}.next_reply_time_sla_name ;;
  }

  dimension: unreplied_tickets{
    type: yesno
    sql: case when ${tickets_history_fact.first_response_raw} is null then true end  ;;
  }

  dimension: last_chat_load_root_cause {
    type: string
    sql: ${TABLE}.LAST_CHAT_LOAD_ROOT_CAUSE ;;
  }

  dimension: root_cause_team {
    type: string
    sql: ${TABLE}.ROOT_CAUSE_TEAM ;;
  }

  dimension_group: last_root_cuase {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_root_cause_date ;;
  }

  dimension: domain {
    type: string
    group_label: "CX dimensions"
    sql: case
            when ${TABLE}.custom_domain = '' then null
            else ${TABLE}.custom_domain
          end;;
  }

  dimension: custom_internal_help_reason {
    type: string
    sql: ${TABLE}.custom_internal_help_reason ;;
  }

  dimension: custom_how_easy_difficult_was_this_to_handle {
    label: "How easy/difficult was this to handle?"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.custom_how_easy_difficult_was_this_to_handle ;;
  }

  dimension: custom_agent_feedback {
    label: "Why was difficult to handle - Agent Feedback"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.custom_agent_feedback ;;
  }

  dimension: custom_is_there_a_relevant_open_deel_article {
    label: "Is there a relevant OpenDeel article?"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.custom_is_there_a_relevant_open_deel_article ;;
  }

  dimension: custom_link_to_open_deel_article_used {
    label: "Link to OpenDeel article used"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.custom_link_to_open_deel_article_used ;;
  }

  dimension: custom_was_screen_sharing_used {
    label: "Was screen sharing used?"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.custom_was_screen_sharing_used ;;
  }

  dimension: agent_filling_ticket_name {
    label: "DTS Agent"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.agent_filling_ticket_name ;;
  }

  dimension: agent_filling_ticket_team {
    label: "DTS Team"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.agent_filling_ticket_team ;;
  }

  dimension: agent_filling_ticket_pod {
    label: "DTS POD"
    group_label: "CX DTS"
    type: string
    sql: ${TABLE}.agent_filling_ticket_pod ;;
  }

  dimension: agent_assigned_atm_incident_raised {
    label: "Agent Assigned when Incident Raised"
    group_label: "CX hygiene dimensions"
    type: string
    sql: ${TABLE}.agent_assigned_atm_incident_raised ;;
  }

  dimension: team_assigned_atm_incident_raised {
    label: "Team Assigned when Incident Raised"
    group_label: "CX hygiene dimensions"
    type: string
    sql: ${TABLE}.team_assigned_atm_incident_raised ;;
  }

  dimension: pod_agent_assigned_atm_incident_raised {
    label: "POD Assigned when Incident Raised"
    group_label: "CX hygiene dimensions"
    type: string
    sql: ${TABLE}.pod_agent_assigned_atm_incident_raised ;;
  }

  dimension: domain_product_team {
    type: string
    group_label: "CX dimensions"
    sql: ${TABLE}.domain_product_team_mapping ;;
  }

  dimension: custom_employee_country {
    type: string
    sql: ${TABLE}.custom_employee_country ;;
  }

  dimension: standardised_custom_employee_country {
    type: string
    sql: case
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Aland Islands' then 'Åland Islands'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Bolivia' then 'Bolivia, Plurinational State of'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Cocos Islands' then 'Cocos (Keeling) Islands'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Czech Republic' then 'Czechia'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Laos' then 'Lao People''s Democratic Republic'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Moldova' then 'Moldova, Republic of'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Russia' then 'Russian Federation'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'South Korea' then 'Korea, Republic of'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Taiwan' then 'Taiwan, Province of China'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Tanzania' then 'Tanzania, United Republic of'
            when initcap(replace(${TABLE}.custom_employee_country,'_',' ')) = 'Venezuela' then 'Venezuela, Bolivarian Republic of'
            else initcap(replace(${TABLE}.custom_employee_country,'_',' '))
        end;;
  }

  dimension: days_since_updated {
    type: number
    sql: 1.00 * DATEDIFF(DAY, CURRENT_DATE(), ${last_updated_date})  ;;
    html: {% if value > 60 %}
            <div style="color: white; background-color: darkred; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
            <div style="color: black; background-color: yellow; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %}
      ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "The first comment on a ticket"
  }

  dimension_group: due {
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
    sql: ${TABLE}.due_at ;;
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}.external_id ;;
    description: "An ID you can use to link Zendesk Support tickets to local records"
  }

  dimension: forum_topic_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.forum_topic_id ;;
    description: "The topic a ticket originated from, if any"
  }

  dimension: group_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.group_id ;;
    description: "The group a ticket is assigned to"
  }

  dimension: has_incidents {
    type: yesno
    sql: ${TABLE}.has_incidents ;;
    description: "Is true if a ticket has been marked as a problem, false otherwise"
  }

  dimension: is_public {
    type: yesno
    sql: ${TABLE}.is_public ;;
    description: "Is true if any comments are public, false otherwise"
  }

  dimension: is_responded_to {
    type: yesno
    sql: ${minutes_to_first_response} is not null ;;
  }

  dimension_group: last_updated {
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
    sql: ${TABLE}.updated_at ;;
  }

  dimension_group: open {
    description: "Ticket Age"
    type: duration
    sql_end: CURRENT_TIMESTAMP ;;
    sql_start: ${created_raw} ;;
  }

  dimension: organization_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.organization_id ;;
    description: "The organization ID of the requester."
  }

  # dimension: priority is exposed in the config file and is formatted; priority_raw used in the priority_rank dimension
  dimension: priority_raw {
    type: string
    sql: ${TABLE}.priority ;;
    description: "The urgency with which the ticket should be addressed. Possible values: 'urgent', 'high', 'normal', 'low'"
  }

  dimension: priority_rank {
    type: string
    sql: case when ${priority_raw} = 'low' THEN 1
              when ${priority_raw} = 'normal' THEN 2
              when ${priority_raw} = 'high' THEN 3
              when ${priority_raw} = 'urgent' THEN 4
              else null end;;
    description: "Priority scale from 1 (Low) to 4 (Urgent)"
  }

  dimension: problem_id {
    type: number
    sql: ${TABLE}.problem_id ;;
    description: "For tickets of type 'incident', the ID of the problem the incident is linked to"
  }

  dimension: recipient {
    type: string
    sql: ${TABLE}.recipient ;;
    description: "The original recipient e-mail address of the ticket"
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}.requester_id ;;
    description: "The ID of the user who requested the ticket"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The state of the ticket. Possible values: 'new', 'open', pending, 'hold', 'solved', 'closed'"
  }

  dimension: subject {
    type: string
    sql: ${TABLE}.subject ;;
    description: "The value of the subject field for this ticket"
  }

  dimension: submitter_id {
    type: number
    sql: ${TABLE}.submitter_id ;;
    description: "The ID of the user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket"
  }

  dimension: submitter_name {
    type: string
    sql: ${TABLE}.submitter_name ;;
    description: "The name of the user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket"
  }

  dimension: is_submitter_agent {
    type: yesno
    sql: ${TABLE}.is_submitter_agent ;;
    description: "The ID of the user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket"
  }

  dimension: submitter_team_lead {
    type: string
    sql: ${TABLE}.submitter_team_lead ;;
    description: "The Team of the internal user who raised the ticket"
  }

  dimension: submitter_pod {
    type: string
    sql: ${TABLE}.submitter_pod ;;
    description: "The POD of the internal user who raised the ticket."
  }

  dimension: internal_help_requester_team_lead {
    type: string
    sql: ${TABLE}.internal_help_requester_team_lead ;;
    description: "The Team of the user who requested help"
  }

  dimension: internal_help_requester_pod {
    type: string
    sql: ${TABLE}.internal_help_requester_pod ;;
    description: "The POD of the user who requested help."
  }

  dimension_group: internal_help_requester_cohort {
    type: time
    sql: ${TABLE}.internal_help_requester_cohort ;;
  }

  dimension_group: internal_help_requester_cohort_starting_flag {
    type: time
    sql: ${TABLE}.internal_help_requester_cohort_starting_flag ;;
  }

  dimension: internal_help_requester_cohort_flag_created {
    type: yesno
    sql: ${TABLE}.internal_help_requester_cohort_flag ;;
  }

  dimension: ticket_age_days_tier {
    description: "Tiered ticket age in days"
    type: tier
    tiers: [0, 30, 60, 90]
    style: integer
    sql: ${days_open} ;;
  }

  dimension: ticket_form_id {
    type: number
    sql: ${TABLE}.ticket_form_id ;;
    description: "Enterprise only. The ID of the ticket form to render for the ticket"
  }

  #dimension: ticket_link {
  #  hidden: no
  #  type: string
  #  sql: ${TABLE}.ticket_id ;;
  #  html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
  #  link: {
  #    label: "Zendesk Ticket"
  #    url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
  #    icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
  #  }
  #}


  dimension: ticket_link {
    type: string
    sql: ${TABLE}.ticket_id  ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "The type of ticket. Possible values: 'problem', 'incident', 'question' or 'task'"
  }

  dimension_group: updated {
    type: time
    timeframes: [
      raw,
      hour_of_day,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
  }

  dimension: url {
    type: string
    sql: ${TABLE}.url ;;
    description: "The API URL of this ticket"
  }

  dimension: via_channel {
    type: string
    sql: ${TABLE}.via_channel ;;
  }

  dimension: via_channel_category {
    type: string
    sql: ${TABLE}.via_channel_category ;;
  }

  dimension: via_source_from_id {
    type: number
    sql: ${TABLE}.via_source_from_id ;;
  }

  dimension: via_source_from_title {
    type: string
    sql: ${TABLE}.via_source_from_title ;;
  }

  dimension: via_source_rel {
    type: string
    sql: ${TABLE}.via_source_rel ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: first_group_ever {
    type: string
    sql: ${TABLE}.first_group_ever ;;
  }

  dimension: second_group_ever {
    type: string
    sql: ${TABLE}.second_group_ever ;;
  }

  dimension: last_group_ever {
    type: string
    sql: ${TABLE}.last_group_ever ;;
  }

  dimension: escalated_ticket_last_group_ever {
    type: string
    sql: ${TABLE}.escalated_ticket_last_group_ever ;;
  }

  dimension: last_group_ever_incl_escalated_ticket {
    type: string
    sql: ${TABLE}.last_group_ever_incl_escalated_ticket ;;
  }

  dimension: form_name {
    type: string
    sql: ${TABLE}.form_name ;;
  }

  dimension: first_ever_form_name {
    type: string
    sql: ${TABLE}.first_ever_form_name ;;
  }

  dimension: is_binance_ticket {
    type: yesno
    sql: ${organization_id} = '5888207063953' or ${requester.email} ilike '%@binance.com' or ${first_ever_form_name} in ('Binance Client Support', 'Binance Employee Support') or ${tags} ilike 'binance_%' ;;
    drill_fields: [ticket_detail*]
    description: "Custom Filter to capture tickets coming from Binance Form, ticket has a binance tag or requester has a binance email"
  }

  dimension: request_type {
    label: "What is your request or inquiry related to?"
    type: string
    sql: ${TABLE}.request_type ;;
  }

  dimension: inbound_or_outbound {
    type: string
    sql: ${TABLE}.inbound_or_outbound;;
  }

  dimension: support_internal_help_request_type {
    type: string
    sql: ${TABLE}.custom_support_internal_help_request_type;;
  }

  dimension: custom_role {
    type: string
    sql: ${TABLE}.custom_role;;
  }

  dimension: custom_destination_country {
    type: string
    sql: ${TABLE}.custom_destination_country;;
    description: "Destination country for mobility team"
  }

  #### CUSTOM DIMENSIONS ####

  dimension: status_description_ordered {
    type: string
    sql: case
            when ${status} = 'new' then '1) New - (no action has been taken)'
            when ${status} = 'open' then '2) Open - (assigned and in progress)'
            when ${status} = 'pending' then '3) Pending - (waiting for customer)'
            when ${status} = 'hold' then '4) On-hold - (waiting for deel/partner)'
            when ${status} = 'solved' then '5) Solved - (done)'
            when ${status} = 'closed' then '6) Closed - (closed after being solved)'
          end;;
    description: "Descriptive information about statuses with proper order."
  }

  dimension_group: last_agent_comment_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      time
    ]
    sql: ${TABLE}.last_agent_comment_created_at ;;
  }

  dimension_group: last_requestor_comment_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      time
    ]
    sql: ${TABLE}.last_requestor_comment_created_at ;;
  }

  dimension: hours_since_last_agent_comment {
    type: number
    sql: datediff(minute, ${last_agent_comment_created_at_time}, current_timestamp()) / 60  ;;
    value_format_name: duration_hours
  }

  dimension: hours_since_last_requestor_comment {
    type: number
    sql: datediff(minute, ${last_requestor_comment_created_at_time}, current_timestamp()) / 60  ;;
    value_format_name: duration_hours
  }

  dimension_group: last_employee_experience_comment_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      time
    ]
    sql: ${TABLE}.last_employee_experience_comment_created_at ;;
  }

  dimension_group: last_payroll_comment_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      time
    ]
    sql: ${TABLE}.last_payroll_comment_created_at ;;
  }

  dimension_group: last_customer_support_comment_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      time
    ]
    sql: ${TABLE}.last_customer_support_comment_created_at ;;
  }

  dimension_group: last_ex_or_payroll_comment_created_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      date,
      time
    ]

    sql: case
            when greatest(coalesce(${TABLE}.last_employee_experience_comment_created_at, '1901-01-01'::timestamp_ntz), coalesce(${TABLE}.last_payroll_comment_created_at, '1901-01-01'::timestamp_ntz)) = '1901-01-01'
            then null
            else greatest(coalesce(${TABLE}.last_employee_experience_comment_created_at, '1901-01-01'::timestamp_ntz), coalesce(${TABLE}.last_payroll_comment_created_at, '1901-01-01'::timestamp_ntz))
        end
            ;;
  }

  dimension: number_of_comments {
    type: number
    sql: ${TABLE}.number_of_comments;;
  }

  dimension: number_of_ex_comments {
    type: number
    sql: ${TABLE}.number_of_ex_comments ;;
  }

  dimension: times_reopened {
    type: number
    sql: ${TABLE}.times_reopened ;;
  }

  dimension: times_l2_escalated {
    type: number
    sql: ${TABLE}.times_l2_escalated ;;
    description: "Counts how many times a Ticket was escalated to Payroll or HRX."
  }

  measure: median_times_reopened {
    type: number
    sql: median(${times_reopened}) ;;
    drill_fields: [ticket_detail*]
  }

  measure: avg_times_reopened {
    type: average
    value_format: "0.00"
    sql: ${times_reopened} ;;
    drill_fields: [ticket_detail*]
  }

  #### TIME TO X fields ####

  dimension: days_to_solve {
    type: number
    sql: 1.00 * DATEDIFF(day, coalesce(${tickets_norah_history_fact.first_sent_to_norah_date},${created_date}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_date}, ${tickets_history_fact.solved_date})) ;;
    group_label: "Processing times"
  }

  dimension: days_to_first_response {
    type: number
    sql: 1.00 * DATEDIFF(day,coalesce(${tickets_norah_history_fact.first_sent_to_norah_date},${created_date}), coalesce(${tickets_norah_history_fact.first_response_date}, ${tickets_history_fact.first_response_date})) ;;
    group_label: "Processing times"
  }

  dimension: minutes_to_first_response {
    type: number
    #value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(minute,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})) ;;
    group_label: "Processing times"
  }

  dimension: seconds_to_first_response {
    type: number
    #value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})) ;;
    group_label: "Processing times"
  }

  dimension: minutes_seconds_to_first_response {
    type: number
    value_format: "[hh]:mm:ss"
    sql: case when (1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw}))/ 86400.0 >= 0)
          then (1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw}))/ 86400.0)
          else 0
          end;;
    group_label: "Processing times"
  }

  dimension: hours_to_first_response {
    type: number
    sql: 1.00 * TIMESTAMPDIFF(hour,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})) ;;
    group_label: "Processing times"
  }

  dimension: minutes_to_first_assigment {
    type: number
    sql: 1.00 * TIMESTAMPDIFF(minute,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw})) ;;
    group_label: "Processing times"
  }

  dimension: seconds_to_first_assigment {
    type: number
    sql: 1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw})) ;;
    group_label: "Processing times"
  }

  dimension: minutes_seconds_to_first_assigment {
    type: number
    value_format: "[hh]:mm:ss"
    sql: (1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.first_sent_to_norah_time},${created_time}), coalesce(${tickets_norah_history_fact.initially_assigned_time},${tickets_history_fact.initially_assigned_time})) )/ 86400.0;;
    group_label: "Processing times"
  }

  dimension: minutes_between_first_assigment_and_first_response {
    type: number
    sql: case when (1.00 * TIMESTAMPDIFF(millisecond,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})) >= 0)
          then (1.00 * TIMESTAMPDIFF(minute,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})))
          else 0
          end;;
    group_label: "Processing times"
  }

  dimension: seconds_between_first_assigment_and_first_response {
    type: number
    sql: case when (1.00 * TIMESTAMPDIFF(millisecond,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})) >= 0)
          then (1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw})))
          else 0
          end;;
    group_label: "Processing times"
  }

  dimension: minutes_seconds_between_first_assigment_and_first_response {
    type: number
    value_format: "[hh]:mm:ss"
    sql: case when (1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw}))/ 86400.0 >= 0)
          then (1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw}))/ 86400.0)
          else 0
          end;;
    group_label: "Processing times"
  }

  #1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), coalesce(${tickets_norah_history_fact.first_response_raw},${tickets_history_fact.first_response_raw}))/ 86400.0 ;;




  dimension: hours_minutes_seconds_to_solve {
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_raw},${tickets_history_fact.solved_raw}))/ 86400.0 ;;
    group_label: "Processing times"
  }

  dimension: hours_to_solve {
    type: number
    sql: 1.00 * DATEDIFF(hour,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_raw},${tickets_history_fact.solved_raw})) ;;
    group_label: "Processing times"
  }

  dimension: minutes_to_solve {
    type: number
    sql: 1.00 * DATEDIFF(minute,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_raw},${tickets_history_fact.solved_raw})) ;;
    group_label: "Processing times"
  }

  dimension: minutes_to_close {
    type: number
    sql: 1.00 * DATEDIFF(minute,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.max_closed_raw},${tickets_history_fact.closed_raw})) ;;
    group_label: "Processing times"
  }

  dimension: hours_to_solve_excluding_onhold {
    type: number
    sql: 1.00 * DATEDIFF(hour,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_raw},${tickets_history_fact.solved_raw})) - coalesce(${tickets_status_duration.hold_status_duration_hours},0) ;;
    group_label: "Processing times"
  }

  dimension: hours_to_solve_excluding_onhold_and_pending {
    label: "DPT - Hours to solve excluding onhold and pending"
    type: number
    sql: 1.00 * DATEDIFF(hour,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_raw},${tickets_history_fact.solved_raw})) - coalesce(${tickets_status_duration.hold_status_duration_hours},0) - coalesce(${tickets_status_duration.pending_status_duration_hours},0) ;;
    group_label: "Processing times"
  }

  dimension: hours_to_solve_excluding_pending {
    label: "TPT - Hours to solve excluding pending"
    type: number
    sql: 1.00 * DATEDIFF(hour,coalesce(${tickets_norah_history_fact.first_sent_to_norah_raw},${created_raw}), coalesce(${tickets_norah_history_fact.last_solved_by_cx_raw},${tickets_history_fact.solved_raw})) - coalesce(${tickets_status_duration.pending_status_duration_hours},0) ;;
    group_label: "Processing times"
  }



### proxy calculation for chats 1st assigment (temporary)

  #dimension: days_to_chats_proxy_first_assigment {
  #  type: number
  #  sql: 1.00 * DATEDIFF(day,${created_date}, ${tickets_history_fact.chats_proxy_first_assigment_date}) ;;
  #  group_label: "Processing times"
  #}

  #dimension: minutes_to_chats_proxy_first_assigment {
  #  type: number
  #  sql: 1.00 * TIMESTAMPDIFF(minute,${created_raw}, ${tickets_history_fact.chats_proxy_first_assigment_raw}) ;;
  #  group_label: "Processing times"
  #}

  #dimension: hours_to_chats_proxy_first_assigment {
  #  type: number
  #  sql: 1.00 * TIMESTAMPDIFF(hour,${created_raw}, ${tickets_history_fact.chats_proxy_first_assigment_raw}) ;;
  #  group_label: "Processing times"
  #}


  ######## Calculation for CSM Inboxes

  dimension: csm_minutes_to_first_response {
    group_label: "CS Ops dimensions"
    type: number
    #value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(minute,${created_raw}, ${tickets_history_fact.first_response_raw}) ;;
  }

  dimension: csm_minutes_seconds_to_first_response {
    group_label: "CS Ops dimensions"
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${created_raw},${tickets_history_fact.first_response_raw})/ 86400.0 ;;
  }

  dimension: csm_hours_to_first_response {
    group_label: "CS Ops dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(hour,${created_raw},${tickets_history_fact.first_response_raw}) ;;
  }

  ##############################

  dimension: is_hold {
    type: yesno
    sql: ${status} = 'hold' ;;
    drill_fields: [ticket_detail*]
  }

  dimension: is_pending {
    type: yesno
    sql: ${status} = 'pending' ;;
    drill_fields: [ticket_detail*]
  }

  dimension: is_new {
    type: yesno
    sql: ${status} = 'new' ;;
    drill_fields: [ticket_detail*]
  }

  dimension: is_open {
    type: yesno
    sql: ${status} = 'open' ;;
    drill_fields: [ticket_detail*]
  }

  dimension: is_closed {
    type: yesno
    sql: ${status} = 'closed' ;;
    drill_fields: [ticket_detail*]
  }

  dimension: is_deleted {
    type: yesno
    sql: ${status} = 'deleted' ;;
    drill_fields: [ticket_detail*]
  }

  dimension: deel_advance_decision {
    group_label: "BO dimensions"
    type: string
    sql: ${TABLE}.deel_advance_decision ;;
  }

  dimension: poa_decision {
    group_label: "BO dimensions"
    type: string
    sql: ${TABLE}.poa_decision ;;
  }

  dimension: eor_quote_decision {
    group_label: "BO dimensions"
    type: string
    sql:${TABLE}.eor_quote_decision ;;
  }

  dimension: is_deel_advance_approved {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}.is_deel_advance_approved ;;
  }

  dimension: is_poa_approved {
    group_label: "BO dimensions"
    type: yesno
    sql:${TABLE}.is_poa_approved ;;
  }

  dimension: is_eor_quote_approved {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}.is_eor_quote_approved ;;
  }

  dimension: is_isaac {
    group_label: "CX dimensions"
    label: "Is Payment (Isaac) tickets"
    type: yesno
    sql: ${TABLE}."IS_ISAAC" = 1 ;;
    description: "Tickets handled by Isaac Team(Payment) in ZD."
  }

  dimension: is_layla {
    group_label: "CX dimensions"
    label: "Is People (Layla) tickets"
    type: yesno
    sql: ${TABLE}."IS_LAYLA" = 1 ;;
    description: "Tickets handled by Layla Team(People) in ZD."
  }

  dimension: is_platform {
    group_label: "CX dimensions"
    label: "Is Platform tickets"
    type: yesno
    sql: ${is_layla} = false and ${is_isaac} = false and ${is_norah} = false ;;
    description: "Other Tickets that are neither handled by Norah/Isaac/Layla Teams in ZD."
  }

  dimension: pod_name {
    group_label: "CX dimensions"
    type: string
    sql: case
          when ${is_layla} = true then 'people'
          when ${is_isaac} = true then 'payments'
          when ${is_norah} = true then 'norah'
          when ${is_platform} = true then 'platform'
        end;;
    description: "POD Classification."
  }

  dimension: is_long_hold_exit {
    group_label: "CX dimensions"
    label: "Has Long_Hold_ Exit Tag"
    type: yesno
    sql: ${TABLE}."IS_LONG_HOLD_EXIT" = 1 ;;
    description: "Tickets that has Long Hold Exit Tag."
  }

  dimension: is_fastlane_approved {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_FASTLANE_APPROVED" = 1 ;;
    description: "Tickets that have Fastlane Approved Tag."
  }

  dimension: is_fastlane_declined {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_FASTLANE_DECLINED" = 1 ;;
    description: "Tickets that have Fastlane Declined Tag."
  }

  dimension: is_sent_to_fastlane {
    group_label: "CX dimensions"
    type: yesno
    sql: ${is_fastlane_approved} = 'Yes' or ${is_fastlane_declined} = 'Yes' ;;
    description: "Tickets that were to Fastlane Slack Channel."
  }

  dimension: product_area {
    type: string
    sql:${TABLE}.product_area;;
  }

  dimension: has_tag_client_churn_risk {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_CLIENT_CHURN_RISK" = 1 ;;
    description: "Tickets with tag client_churn_risk."
  }

  dimension: has_tag_csm_to_call_client_or_request_to_call_client {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_CSM_TO_CALL_CLIENT_OR_REQUEST_TO_CALL_CLIENT" = 1 ;;
    description: "Tickets with tag csm_to_call_client or request_to_call_client."
  }

  dimension: has_tag_upset_client {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_UPSET_CLIENT" = 1 ;;
    description: "Tickets with tag upset_client."
  }

  dimension: has_tag_reviews_no_response_from_user {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_REVIEWS_NO_RESPONSE_FROM_USER" = 1 ;;
    description: "Tickets with tag reviews_no_response_from_user."
  }

  dimension: has_tag_dsat_no_involvement {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_DSAT_NO_INVOLVEMENT" = 1 ;;
    description: "Tickets with tag dsat_no_involvement."
  }

  dimension: has_tag_admin_reduced_trust {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."TAGS_ADMIN_REDUCED_TRUST" = 1 ;;
    description: "Tickets with tag admin_reduced_trust."
  }

  dimension: has_tag_dsat_remediation {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_DSAT_REMEDIATION" = 1 ;;
    description: "Tickets with tag dsat_remediation."
  }

  dimension: has_tag_country_l2_escalated {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."HAS_TAG_COUNTRY_L2_ESCALATED" >= 1 ;;
    description: "Tickets with a tag {country}_l2_support."
  }

  dimension: has_poa_tag {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}."TAG_POA" = 1 ;;
    description: "Tickets with tag poa_verification."
  }

  dimension: has_advance_tag {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}."TAG_ADVANCE" = 1 ;;
    description: "Tickets with tag deel_advance."
  }

  dimension: has_eor_quote_tag {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}."TAG_EOR_QUOTE" = 1 ;;
    description: "Tickets with tag quote_requested."
  }

  dimension: has_eor_amendment_tag {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}."TAG_EOR_AMENDMENT" = 1 ;;
    description: "Tickets with tag amendment_requested."
  }

  dimension: has_eor_quote_or_amendment_tag {
    group_label: "BO dimensions"
    type: yesno
    sql: ${TABLE}."TAG_EOR_QUOTE_AND_AMENDMENT" = 1 ;;
    description: "Tickets with tag quote_requested or tag amendment_requested."
  }

  dimension: has_tags_to_exclude_for_cx {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."TAGS_TO_EXCLUDE_FOR_CX" = 1 ;;
    description: "Tickets with a tag requested to be excluded by CX."
  }

  dimension_group: first_escalated {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.first_escalated_at ;;
  }

  dimension_group: tag_dsat_no_involvement_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.tag_dsat_no_involvement_at ;;
  }

  dimension_group: tag_dsat_remediation_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.tag_dsat_remediation_at ;;
  }

  dimension_group: tag_l1_incorrect_level_raise_at {
    label: "L1 Incorrect Level Raise Tagged at"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.tag_l1_incorrect_level_raise_at ;;
    description: "Tickets with tag 'deescalate_to_support'or 'l1_incorrect_level_raise' "
  }

  dimension_group: tag_escalated_to_phone_support_at {
    label: "L1 Tagged escalated_to_phone_support at"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      minute30,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}.tag_escalated_to_phone_support_at ;;
    description: "Tickets with tag escalated_to_phone_support "
  }

  dimension_group: tag_l1_incident_at {
    group_label: "CX hygiene dimensions"
    label: "Tagged L1_ZD_Incident at"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
    ]
    sql: ${TABLE}.tag_l1_incident_at ;;
    description: "Tickets with tag l1_zd_incident "
  }

  dimension_group: tag_l1_incident_reviewed_at {
    group_label: "CX hygiene dimensions"
    label: "Tagged L1_ZD_Incident_Reviewed at"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
    ]
    sql: ${TABLE}.tag_l1_incident_reviewed_at ;;
    description: "Tickets with tag l1_zd_incident_reviewed "
  }

  dimension: incident_type {
    group_label: "CX hygiene dimensions"
    type: string
    sql: ${TABLE}.incident_type ;;
  }

  dimension: has_hygiene_incident {
    group_label: "CX hygiene dimensions"
    #hidden: yes
    type: yesno
    sql: ${tag_l1_incident_at_raw} is not null ;;
  }

  dimension: has_manager_reviewed {
    group_label: "CX hygiene dimensions"
    type: yesno
    sql: ${TABLE}.has_manager_reviewed is not null and ${TABLE}.has_manager_reviewed != false ;;
  }

  dimension: reason_for_incident_and_action {
    group_label: "CX hygiene dimensions"
    type: string
    sql: ${TABLE}.reason_for_incident_and_action ;;
  }

  dimension: incident_comment {
    group_label: "CX hygiene dimensions"
    type: string
    sql: ${TABLE}.incident_comment ;;
  }

  dimension: internal_request_original_ticket_id {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.internal_request_original_ticket_id ;;
  }

  dimension: original_ticket_was_incorrectly_escalated {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.original_ticket_was_incorrectly_escalated ;;
  }

  dimension: pod_priority_case {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.pod_priority_case ;;
  }

  dimension: was_platform_tagged {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.tag_platform_project_at is not null ;;
  }

  dimension: was_first_assigned_to_platform_and_internally_escalated {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.was_first_assigned_to_platform_and_internally_escalated ;;
  }

  dimension: platform_internally_escalated_to {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.platform_internally_escalated_to ;;
  }

  dimension: brand_name {
    type: string
    sql: ${TABLE}.brand_name ;;
  }

  dimension: is_brand_active {
    type: yesno
    sql: ${TABLE}.brand_is_active ;;
  }

  dimension: is_brand_default {
    type: yesno
    sql: ${TABLE}.brand_is_default ;;
  }

  ##############################################################
  #          DIMENSIONS FOR CX NORAH      #
  ##############################################################

  dimension: is_escalated_by_cx {
    group_label: "CX dimensions"
    type: yesno
    sql: ${first_escalated_date} is not null ;;
    description: "Tickets Escalated by CX to any team."
  }

  dimension: is_cx_escalated_to_fincrime {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_FINCRIME" >= 1 ;;
    description: "Tickets Escalated by CX to Fincrime."
  }

  dimension: is_cx_escalated_to_ex {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_EX" >= 1 ;;
    description: "Tickets Escalated by CX to Employee Experience."
  }

  dimension: is_cx_escalated_to_sales {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_SALES" >= 1 ;;
    description: "Tickets Escalated by CX to Sales."
  }

  dimension: is_cx_escalated_to_csm {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_CSM" >= 1 ;;
    description: "Tickets Escalated by CX to CSM."
  }

  dimension: is_cx_escalated_to_payroll {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_PAYROLL" >= 1 ;;
    description: "Tickets Escalated by CX to Payroll Managers."
  }

  dimension: is_cx_escalated_to_jira {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_JIRA" >= 1 ;;
    description: "Tickets Escalated by CX through JIRA."
  }

  dimension: is_cx_escalated_to_dlocal {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_DLOCAL" >= 1 ;;
    description: "Tickets Escalated by CX to dlocal."
  }

  dimension: is_cx_escalated_to_mobility {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_TO_MOBILITY" >= 1 ;;
    description: "Tickets Escalated by CX to Mobility."
  }

  dimension: is_norah_escalated_by_cx {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED" >= 1 and ${TABLE}."IS_NORAH" ;;
    description: "Norah Tickets Escalated by CX to any team."
  }

  dimension: is_cx_escalated_l1_to_l2 {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CX_ESCALATED_L1_TO_L2" >= 1 ;;
    description: "Tickets Escalated by CX to Payroll Managers."
  }

  dimension: is_norah {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_NORAH" = 1 ;;
    description: "Tickets Fwd to Norah Help Desk in ZD."
  }

  dimension: is_csm_email {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CSM_EMAIL" = 1 ;;
    description: "Tickets Fwd to Norah Help Desk in ZD."
  }

  dimension: is_csm_email_to_norah {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_CSM_EMAIL" = 1 and ${TABLE}."IS_NORAH" = 1 and ${groups.name} in ('Norah', 'Employee Experience L1', 'Support L1') ;;
    description: "Tickets Fwd to Norah Help Desk in ZD."
  }

  dimension: is_csm_email_to_norah_ex1 {
    group_label: "CX dimensions"
    type: yesno
    hidden:  yes
    sql:${TABLE}."IS_CSM_EMAIL" = 1 and ${TABLE}."IS_NORAH" = 1 and ${groups.name} = 'Employee Experience L1' ;;
    description: "Tickets Fwd to Norah EX Help Desk in ZD."
  }

  dimension: is_slack_norah {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}."IS_SLACK_NORAH" = 1 ;;
    description: "Tickets Fwd to Norah from Slak into ZD."
  }

  dimension: is_csm_owned{
    group_label: "CX dimensions"
    type: yesno
    hidden:  yes
    sql: ${TABLE}."IS_CSM_EMAIL" = 1 and ${groups.name} not in ('Norah', 'Employee Experience L1', 'Support L1') ;;
    description: "Tickets Fwd to Norah in ZD."
  }

  dimension: is_norah_spam {
    type: yesno
    sql: ${TABLE}."IS_NORAH_SPAM" = 1 ;;
    description: "Flag for Tickets with norahspm tag"
  }

  dimension: is_zd_norah_resolved {
    group_label: "CX dimensions"
    type: yesno
    hidden:  yes
    sql: ${is_solved} = true and ${is_norah} = true and ${zd_jira_links.ticket_id} is null ;;
    description: "Tickets Resolved in ZD (not Escalated)."
  }

  dimension: is_jira_norah_resolved {
    group_label: "CX dimensions"
    type: yesno
    hidden:  yes
    sql: ${is_solved} = true and ${is_norah} = true and ${zd_jira_links.ticket_id} is not null ;;
    description: "Tickets Resolved in Jirah (Escalated)."
  }

  dimension: is_norah_first_touch_solved {
    group_label: "CX dimensions"
    type: yesno
    sql: ${is_zd_norah_resolved} = true and ${tickets_history_fact.number_of_distinct_assignees} >= 2 ;;
    description: "Ticket is solved after only one response from EX specialist."
  }


  ####### NORAH TIME Calculations #######

  dimension: norah_days_to_solve {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * DATEDIFF(day, ${tickets_norah_history_fact.first_sent_to_norah_date}, ${tickets_norah_history_fact.last_solved_date}) ;;
  }

  dimension: norah_days_to_first_response {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * DATEDIFF(day,${tickets_norah_history_fact.first_sent_to_norah_date}, ${tickets_norah_history_fact.first_response_date}) ;;
  }

  dimension: norah_minutes_to_first_response {
    group_label: "CX dimensions"
    type: number
    #value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(minute,${tickets_norah_history_fact.first_sent_to_norah_raw}, ${tickets_norah_history_fact.first_response_raw}) ;;
  }

  dimension: norah_minutes_seconds_to_first_response {
    group_label: "CX dimensions"
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${tickets_norah_history_fact.first_sent_to_norah_raw}, ${tickets_norah_history_fact.first_response_raw})/ 86400.0 ;;
  }

  dimension: norah_hours_to_first_response {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(hour,${tickets_norah_history_fact.first_sent_to_norah_raw}, ${tickets_norah_history_fact.first_response_raw}) ;;
  }

  dimension: norah_minutes_to_first_assigment {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(minute,${tickets_norah_history_fact.first_sent_to_norah_raw}, ${tickets_norah_history_fact.initially_assigned_raw}) ;;
  }

  dimension: norah_minutes_seconds_to_first_assigment {
    group_label: "CX dimensions"
    type: number
    value_format: "[hh]:mm:ss"
    sql: (1.00 * TIMESTAMPDIFF(seconds,${tickets_norah_history_fact.first_sent_to_norah_time}, ${tickets_norah_history_fact.initially_assigned_time}) )/ 86400.0;;
  }

  dimension: norah_minutes_between_first_assigment_and_first_response {
    group_label: "CX dimensions"
    type: number
    sql: case when (1.00 * TIMESTAMPDIFF(millisecond,${tickets_norah_history_fact.initially_assigned_raw}, ${tickets_norah_history_fact.first_response_raw}) >= 0)
          then (1.00 * TIMESTAMPDIFF(minute,${tickets_norah_history_fact.initially_assigned_raw}, ${tickets_norah_history_fact.first_response_raw}))
          else 0
          end;;
  }

  dimension: norah_minutes_seconds_between_first_assigment_and_first_response {
    group_label: "CX dimensions"
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${tickets_norah_history_fact.initially_assigned_raw}, ${tickets_norah_history_fact.first_response_raw})/ 86400.0 ;;
  }

  dimension: norah_minutes_between_first_assigment_and_first_solve {
    group_label: "CX dimensions"
    type: number
    sql: case when (1.00 * TIMESTAMPDIFF(millisecond,${tickets_norah_history_fact.initially_assigned_raw}, ${tickets_norah_history_fact.first_solved_by_cx_raw}) >= 0)
          then (1.00 * TIMESTAMPDIFF(minute,${tickets_norah_history_fact.initially_assigned_raw}, ${tickets_norah_history_fact.first_solved_by_cx_raw}))
          else 0
          end;;
  }

  dimension: norah_minutes_to_solve {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * DATEDIFF(minutes,${tickets_norah_history_fact.first_sent_to_norah_raw}, ${tickets_norah_history_fact.last_solved_by_cx_raw}) ;;
  }

  dimension: norah_hours_minutes_seconds_to_solve {
    group_label: "CX dimensions"
    type: number
    value_format: "[hh]:mm:ss"
    sql: 1.00 * TIMESTAMPDIFF(seconds,${tickets_norah_history_fact.first_sent_to_norah_raw}, ${tickets_norah_history_fact.last_solved_by_cx_raw})/ 86400.0 ;;
  }

####### NORAH MEASURES ##########

  measure: norah_avg_minutes_to_first_response {
    group_label: "CX measures"
    type: average
    sql: ${norah_minutes_to_first_response} ;;
    value_format_name: decimal_2
    drill_fields: [norah_response_detail*]
    description: "AVG Time in minutes from ticket sent to Norah until Agent 1st Response."
  }

  measure: norah_avg_minutes_handling_time {
    group_label: "CX measures"
    type: average
    sql: ${norah_minutes_between_first_assigment_and_first_solve} ;;
    value_format_name: decimal_2
    drill_fields: [norah_response_detail*]
    description: "AVG Time in minutes from Norah ticket assigned to agent until was solved or escalated."
  }

  measure: norah_avg_minutes_resolution_time {
    group_label: "CX measures"
    type: average
    sql: ${norah_minutes_to_solve} ;;
    value_format_name: decimal_2
    drill_fields: [norah_response_detail*]
    description: "AVG Time in minutes from Norah ticket assigned to agent until was last solved."
  }

  measure: count_cx_escalated_tickets {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_escalated_by_cx
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag in ZD"
  }

  measure: count_escalated_from_support_tag {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: has_tags_escalated_from_support
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with escalated_from_support tag in ZD"
  }


  measure: count_cx_escalated_l1_to_l2 {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_cx_escalated_l1_to_l2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag escalated_to_payroll and escalated_to_employee_exp"
  }

  measure: count_cx_l2_misescalated {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: has_tags_l2_misescalated
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'l2_misescalated'"
  }

  measure: count_tickets_with_tag_frt_is_breached{
    group_label: "CX measures"
    label: "Count FRT Breached - SoP v2"
    type: count_distinct
    filters: {
      field: has_tags_frt_is_breached
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag 'frt_is_breached'"
  }

  measure: count_cx_escalated_to_fincrime {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_fincrime
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag is_cx_escalated_to_fincrime"
  }

  measure: count_cx_escalated_to_ex {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_ex
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tags: escalate_to_emp_exp, sent_to_exp, escalated_to_employee_exp, escalate_to_employee_experience_l1"
  }

  measure: count_cx_escalated_to_sales {
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_sales
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag escalate_to_sales"
  }

  measure: count_cx_escalated_to_payroll{
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_payroll
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with tag escalated_to_payroll"
  }

  measure: count_tickets_sent_to_fastlane{
    group_label: "CX measures"
    type: count_distinct
    filters: {
      field: is_sent_to_fastlane
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets sent to Fastlane"
  }

  measure: count_cx_escalated_to_csm {
    group_label: "CX to CSM measures"
    type: count_distinct
    filters: {
      field: is_cx_escalated_to_csm
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with CSM Escalation tags in ZD"
  }

  measure: count_tickets_with_tag_client_churn_risk {
    group_label: "CX to CSM measures"
    type: count_distinct
    filters: {
      field: has_tag_client_churn_risk
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with client_churn_risk tag in ZD"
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
    description: "Count  tickets with csm_to_call_client_or_request_to_call_client tags in ZD"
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
    description: "Count  tickets with upset_client tag in ZD"
  }

  measure: count_norah_tickets {
    group_label: "CX measures"
    label: "Count Norah tickets"
    type: count_distinct
    filters: {
      field: is_norah
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag in ZD"
  }

  measure: count_norah_escalated_tickets {
    group_label: "CX measures"
    label: "Count Norah tickets"
    type: count_distinct
    filters: {
      field: is_norah_escalated_by_cx
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag Escalated by CX"
  }


  measure: count_csm_emails {
    group_label: "CX measures"
    label: "Count CSM Emails"
    type: count_distinct
    filters: {
      field: is_csm_email
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag in ZD"
  }

  measure: count_csm_emails_to_norah {
    group_label: "CX measures"
    label: "Count CSM Emails Sent to Norah"
    type: count_distinct
    filters: {
      field: is_csm_email_to_norah
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag in ZD"
  }

  measure: count_csm_emails_to_norah_ex {
    group_label: "CX measures"
    label: "Count CSM Norah Emails Sent to EX1 "
    type: count_distinct
    filters: {
      field: is_csm_email_to_norah_ex1
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag in ZD"
  }

  measure: count_slack_norah_tickets {
    group_label: "CX measures"
    label: "Count Slack Norah Tickets"
    type: count_distinct
    filters: {
      field: is_slack_norah
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count Slack Tickets with Norah tag coming into ZD"
  }

  measure: count_csm_owned_tickets {
    group_label: "CX measures"
    label: "Count CSM Owned tickets"
    type: count_distinct
    filters: {
      field: is_csm_owned
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count  tickets with Norah tag in ZD"
  }

  measure: csm_emails_transitioned_to_ex_norah_rate {
    group_label: "CX measures"
    label: "% CSM Emails Transitioned to EX Norah"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_emails_to_norah_ex} /nullif(${count_csm_emails},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: csm_emails_transitioned_to_norah_rate {
    group_label: "CX measures"
    label: "% CSM Emails Transitioned to Norah"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_emails_to_norah} /nullif(${count_csm_emails},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: cx_norah_first_resolution_rate {
    group_label: "CX measures"
    label: "% Norah First Resolution Rate (not Escalated)"
    type: number
    value_format: "0.00\%"
    sql: 100 - (1.00 * ${count_norah_escalated_tickets} /nullif(${count_norah_tickets},0) * 100) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: cx_first_resolution_rate {
    group_label: "CX measures"
    label: "% First Resolution Rate (not Escalated)"
    type: number
    value_format: "0.00\%"
    sql: 100 - (1.00 * ${count_cx_escalated_tickets} /nullif(${count},0) * 100) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: cx_l1_to_l2_escalation_rate {
    group_label: "CX measures"
    label: "% Tickets Escalated from L1 to L2"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_cx_escalated_l1_to_l2} /nullif(${count},0) * 100 ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_zd_norah_resolved {
    group_label: "CX measures"
    label: "Count Norah tickets resolved in ZD"
    type: count_distinct
    filters: {
      field: is_zd_norah_resolved
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count Norah tickets resolved in ZD"
  }

  measure: count_jira_norah_resolved {
    group_label: "CX measures"
    label: "Count Norah tickets resolved in JIRA"
    type: count_distinct
    filters: {
      field: is_jira_norah_resolved
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count Norah tickets resolved in JIRA"
  }


  measure: norah_zd_resolution_rate {
    group_label: "CX measures"
    label: "% Norah Tickets Resolved in ZD"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_zd_norah_resolved}/nullif(${count_zd_norah_resolved}+ ${count_jira_norah_resolved},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

############################################################################################
  #          Fields (both dimensions and measures) FOR CS OPS NORAH      #
  ############################################################################################

  dimension: first_cs_group{
    group_label: "CS Ops dimensions"
    label: "First CS Group"
    type: string
    sql: case when ${first_group_ever} like any ('%CSM Inbox%', '%OBM Inbox%') then ${first_group_ever} when ${first_group_ever} = 'Success Scale Team' and ${second_group_ever} like any ('%CSM Inbox%', '%OBM Inbox%') then ${second_group_ever} else null end;;
  }

  dimension: bool_csm_internal{
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${TABLE}."IS_CSM_EMAIL" = 1 and ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" in ('other__csm_account_transition','other__internal_email','other__random/spam__random/spam','other__duplicate_conversation__duplicate_conversation');;
  }

  dimension: bool_csm_client{
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${TABLE}."IS_CSM_EMAIL" = 1 and (${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" not in ('other__csm_account_transition','other__internal_email','other__random/spam__random/spam','other__duplicate_conversation__duplicate_conversation') OR ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" is null);;
  }

  dimension: bool_csm_owned{
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${bool_csm_client} = TRUE and (${groups.name} like any ('%CSM Inbox%', '%OBM Inbox%') OR ${groups.name} in ('Customer Success', 'Success Scale Team')) and (${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" <> 'customer_success__partner_request' OR ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" is null);;
  }

  dimension: bool_csm_partner{
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${bool_csm_client} = TRUE and (${groups.name} like any ('%CSM Inbox%', '%OBM Inbox%') OR ${groups.name} in ('Customer Success', 'Success Scale Team')) and ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" = 'customer_success__partner_request';;
  }

  dimension: bool_csm_to_norah {
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${bool_csm_client} = TRUE and ${groups.name} in ('Norah','Support L1', 'Support L2');;
  }

  dimension: bool_csm_to_ex {
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${bool_csm_client} = TRUE and ${groups.name} in ('Employee Experience L1', 'Employee Experience L2') ;;
  }

  dimension: bool_csm_to_other {
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${bool_csm_client} = TRUE and ${groups.name} not in ('Norah','Support L1', 'Support L2','Employee Experience L1','Employee Experience L2') and not ${groups.name} like any ('%CSM Inbox%', '%OBM Inbox%') and ${groups.name} not in ('Customer Success', 'Success Scale Team') ;;
  }

  dimension: bool_csm_to_norah_no_tag {
    group_label: "CS Ops dimensions"
    type: yesno
    hidden:  yes
    sql: ${bool_csm_client} = TRUE and ${TABLE}."IS_NORAH" = 0 and ${groups.name} in ('Norah','Support L1', 'Support L2') ;;
  }

  dimension: is_csm_inbox{
    group_label: "CS Ops dimensions"
    label: "Is CSM Inbox"
    type: yesno
    hidden:  no
    sql: ${first_cs_group} like '%CSM Inbox%';;
  }

  dimension: is_obm_inbox{
    group_label: "CS Ops dimensions"
    label: "Is OBM Inbox"
    type: yesno
    hidden:  no
    sql: ${first_cs_group} like '%OBM Inbox%';;
  }

  dimension: filter_all_csm_obm{
    group_label: "CS Ops dimensions"
    label: "Filter Only CSM/OBM"
    type: yesno
    hidden:  no
    sql: ${first_cs_group} like any ('%OBM Inbox%','%CSM Inbox%');;
  }

  # -------
  # New Testing
  # -------

  dimension: cs_inbox_type{
    group_label: "CS Ops dimensions"
    type:  string
    sql: case
          when ${first_cs_group} like '%CSM Inbox%' then 'CSM Inbox'
          when ${first_cs_group} like '%OBM Inbox%' then 'OBM Inbox' end;;
  }

  dimension: cs_email_type{
    group_label: "CS Ops dimensions"
    type:  string
    sql: case
          when ${TABLE}."IS_CSM_EMAIL" = 1 and ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" in ('other__csm_account_transition','other__internal_email','other__random/spam__random/spam','other__duplicate_conversation__duplicate_conversation') then 'internal'
          when ${TABLE}."IS_CSM_EMAIL" = 1 and (${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" not in ('other__csm_account_transition','other__internal_email','other__random/spam__random/spam','other__duplicate_conversation__duplicate_conversation') OR ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" is null) then 'client' end;;
  }

  # dimension: cs_escalation_type{
  #   type:  string
  #   sql: case
  #         when ${bool_csm_client} = TRUE and (${groups.name} like any ('%CSM Inbox%', '%OBM Inbox%') OR ${groups.name} in ('Customer Success', 'Success Scale Team')) and (${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" <> 'customer_success__partner_request' OR ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" is null) then 'OBM/CSM owned'
  #         when ${bool_csm_client} = TRUE and (${groups.name} like any ('%CSM Inbox%', '%OBM Inbox%') OR ${groups.name} in ('Customer Success', 'Success Scale Team')) and ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" = 'customer_success__partner_request' then 'OBM/CSM partner'
  #         when ${bool_csm_client} = TRUE and ${groups.name} in ('Norah','Support L1', 'Support L2') then 'OBM/CSM to Norah'
  #         when ${bool_csm_client} = TRUE and ${groups.name} in ('Employee Experience L1', 'Employee Experience L2') then 'OBM/CSM to EX'
  #         when ${bool_csm_client} = TRUE and ${groups.name} not in ('Norah','Support L1', 'Support L2','Employee Experience L1','Employee Experience L2') and not ${groups.name} like any ('%CSM Inbox%', '%OBM Inbox%') and ${groups.name} not in ('Customer Success', 'Success Scale Team') then 'OBM/CSM to Other' end;;
  # }

  dimension: cs_kpi_links {
    group_label: "CS Ops dimensions"
    type:  string
    sql: 'See Productivity Details'   ;;
    link: {
      label: "Norah details"
      url: "https://deel.cloud.looker.com/dashboards/296"    }
  }

  measure: rate_csm_to_norah_drill {
    group_label: "CS Ops measures"
    label: "% to Norah (Drill)"
    type: number
    value_format: "0.00\%"
    sql: ${rate_csm_to_norah} ;;
    link: {
      label: "See 20 lowest by Norah %"
      url: "{{ rate_csm_to_norah_agg._link }}&sorts=tickets.rate_csm_to_norah+asc&limit=20"
    }
    link: {
      label: "See 20 highest by email volume"
      url: "{{ rate_csm_to_norah_agg._link }}&sorts=tickets.count_csm_emails+desc&limit=20"
    }
  }

  measure: rate_csm_to_norah_agg {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${rate_csm_to_norah} ;;
    drill_fields: [cs_aggregates*]
  }


  measure: count_csm_internal {
    group_label: "CS Ops measures"
    label: "# OBM/CSM internal"
    type: count_distinct
    filters: {
      field: bool_csm_internal
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_client {
    group_label: "CS Ops measures"
    label: "# OBM/CSM client-facing"
    type: count_distinct
    filters: {
      field: bool_csm_client
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_client_prev_month {
    group_label: "CS Ops measures"
    label: "# client-facing prev month"
    type: count_distinct
    filters: {
      field: bool_csm_client
      value: "Yes"
    }
    sql: case when date_trunc(month,${created_date}::date) = date_trunc(month,current_timestamp()) - interval '1 month' then ${id} end;;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_owned {
    group_label: "CS Ops measures"
    label: "# OBM/CSM owned"
    type: count_distinct
    filters: {
      field: bool_csm_owned
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_partner {
    group_label: "CS Ops measures"
    label: "# OBM/CSM partner"
    type: count_distinct
    filters: {
      field: bool_csm_partner
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_to_norah {
    group_label: "CS Ops measures"
    label: "# OBM/CSM to Norah"
    type: count_distinct
    filters: {
      field: bool_csm_to_norah
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_to_norah_prev_month {
    group_label: "CS Ops measures"
    label: "# to Norah Prev Month"
    type: count_distinct
    filters: {
      field: bool_csm_to_norah
      value: "Yes"
    }
    sql: case when date_trunc(month,${created_date}::date) = date_trunc(month,current_timestamp()) - interval '1 month' then ${id} end;;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_norah_to_ex {
    group_label: "CS Ops measures"
    label: "# OBM/CSM to EX"
    type: count_distinct
    filters: {
      field: bool_csm_to_ex
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_to_other {
    group_label: "CS Ops measures"
    label: "# OBM/CSM to Other"
    type: count_distinct
    filters: {
      field: bool_csm_to_other
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: count_csm_to_norah_no_tag {
    group_label: "CS Ops measures"
    label: "# OBM/CSM to Norah no tag"
    type: count_distinct
    filters: {
      field: bool_csm_to_norah_no_tag
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_to_norah_no_tag {
    group_label: "CS Ops measures"
    label: "% OBM/CSM to Norah no tag"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_to_norah_no_tag} /nullif(${count_csm_client},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_to_other {
    group_label: "CS Ops measures"
    label: "% OBM/CSM to Other"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_to_other} /nullif(${count_csm_client},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_norah_to_ex {
    group_label: "CS Ops measures"
    label: "% OBM/CSM to EX"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_norah_to_ex} /nullif(${count_csm_client},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_to_norah {
    group_label: "CS Ops measures"
    label: "% OBM/CSM to Norah"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_to_norah} /nullif(${count_csm_client},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_to_norah_prev_month {
    group_label: "CS Ops measures"
    label: "% to Norah Prev Month"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_to_norah_prev_month} /nullif(${count_csm_client_prev_month},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_owned {
    group_label: "CS Ops measures"
    label: "% OBM/CSM owned"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_owned} /nullif(${count_csm_client},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: rate_csm_partner {
    group_label: "CS Ops measures"
    label: "% OBM/CSM partner"
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_csm_partner} /nullif(${count_csm_client},0) * 100 ;;
    drill_fields: [ticket_detail*]
  }

  measure: csm_avg_minutes_to_first_response {
    group_label: "CS Ops measures"
    type: average
    sql: ${csm_minutes_to_first_response} ;;
    value_format_name: decimal_2
    filters: [is_responded_to: "Yes", is_submitter_agent: "No"]
    drill_fields: [csm_response_detail*]
  }

  ##############################################################
  #          DIMENSIONS FOR CX      #
  ##############################################################

  dimension: is_jira_active {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.is_custom_jira_active_ ;;
  }

  dimension: custom_issue_type {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.custom_issue_type ;;
  }

  dimension: manual_kyc_root_cause {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.custom_manual_kyc_root_cause ;;
  }

  dimension: country {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.custom_country ;;
  }

  dimension: new_kyc_request_root_cause {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.custom_new_kyc_request_root_cause ;;
  }

  dimension: sunshine_user_id {
    group_label: "CX dimensions"
    type: number
    sql: ${TABLE}.custom_sunshine_user_id ;;
  }

  dimension: sunshine_conversation_id {
    group_label: "CX dimensions"
    type: number
    sql: ${TABLE}.custom_sunshine_conversation_id ;;
  }

  dimension: agent_csat_score {
    group_label: "CX CSAT"
    type: number
    sql: ${TABLE}.custom_agent_csat_score ;;
  }

  dimension: csat_source {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.csat_source ;;
  }

  dimension: cohere_csat_status {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.cohere_csat_status ;;
  }

  dimension: cohere_channel {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.cohere_channel ;;
  }

  dimension: cohere_enduser_profile_type {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.cohere_enduser_profile_type ;;
  }

  dimension: agent_csat_score_categories {
    group_label: "CX CSAT"
    type: number
    sql: case
            when ${TABLE}.custom_agent_csat_score in ('1','2') then 'Negative'
            when ${TABLE}.custom_agent_csat_score in ('3') then 'Neutral'
            when ${TABLE}.custom_agent_csat_score in ('4','5') then 'Positive'
            end;;
  }

  dimension: deel_cs_csat_score {
    group_label: "CX CSAT"
    type: number
    sql: ${TABLE}.custom_deel_cs_csat_score ;;
  }

  dimension: csat_reason {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.custom_csat_reason ;;
  }

  dimension: agent_empathy_score {
    group_label: "CX CSAT"
    type: number
    sql: ${TABLE}.custom_agent_empathy_score ;;
  }

  dimension: agent_resolution {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.custom_agent_resolution ;;
  }

  dimension: csat_other_feedback {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.custom_other_feedback ;;
  }

  dimension: agent_csat_followup {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.custom_agent_csat_followup ;;
  }

  dimension: csat_resolved_question_seen {
    group_label: "CX CSAT"
    hidden: yes
    type: yesno
    sql: ${TABLE}.resolution_question1_seen ;;
    description: "Flags if the enduser sees the question Has the agent fully resolved your issue?"
  }

  dimension: csat_resolved_question_answer {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.resolution_question1_answer ;;
    description: "Answer if the enduser sees the question Has the agent fully resolved your issue?"
  }

  dimension: csat_reconnect_question_seen {
    group_label: "CX CSAT"
    hidden: yes
    type: yesno
    sql: ${TABLE}.resolution_question2_seen ;;
    description: "Flags if the enduser sees the question We're sorry to hear that. Would you like to chat with another agent?"
  }

  dimension: csat_reconnect_question_answer {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.resolution_question2_answer ;;
    description: "Answer if the enduser sees the question We're sorry to hear that. Would you like to chat with another agent?"
  }

  measure: csat_resolved_question_answer_yes {
    group_label: "CX CSAT"
    type: count
    filters: [csat_resolved_question_answer: "Yes"]
    drill_fields: [score_detail*]
  }

  measure: csat_resolved_question_answer_no {
    group_label: "CX CSAT"
    type: count
    filters: [csat_resolved_question_answer: "No"]
    drill_fields: [score_detail*]
  }

  measure: csat_resolved_question_answer_offered {
    group_label: "CX CSAT"
    type: count
    filters: [csat_resolved_question_seen: "Yes"]
    drill_fields: [score_detail*]
  }

  measure: csat_resolved_rate {
    group_label: "CX CSAT"
    label: " CSAT Resolved Rate"
    value_format: "0.00\%"
    type: number
    sql:(${csat_resolved_question_answer_yes}+${csat_resolved_question_answer_no})/nullif(${csat_resolved_question_answer_offered},0) * 100 ;;
    drill_fields: [score_detail*]
    description: "Answered / Total Offered"
  }

  measure: csat_reconnect_question_answer_yes {
    group_label: "CX CSAT"
    type: count
    filters: [csat_reconnect_question_answer: "Yes"]
    drill_fields: [score_detail*]
  }

  measure: csat_reconnect_question_answer_no {
    group_label: "CX CSAT"
    type: count
    filters: [csat_reconnect_question_answer: "No"]
    drill_fields: [score_detail*]
  }

  measure: csat_reconnect_question_answer_offered {
    group_label: "CX CSAT"
    type: count
    filters: [csat_reconnect_question_seen: "Yes"]
    drill_fields: [score_detail*]
  }

  measure: csat_reconnect_rate {
    group_label: "CX CSAT"
    label: " CSAT reconnect Rate"
    value_format: "0.00\%"
    type: number
    sql:(${csat_reconnect_question_answer_yes}+${csat_reconnect_question_answer_no})/nullif(${csat_reconnect_question_answer_offered},0) * 100 ;;
    drill_fields: [score_detail*]
    description: "Answered / Total Offered"
  }

  measure: csat_cohere_offered {
    group_label: "CX CSAT"
    type: count
    filters: [cohere_csat_status: "Offered"]
    drill_fields: [score_detail*]
  }

  measure: csat_cohere_replied {
    group_label: "CX CSAT"
    type: count
    filters: [cohere_csat_status: "Replied"]
    drill_fields: [score_detail*]
  }

  measure: csat_cohere_repsonse_rate {
    group_label: "CX CSAT"
    label: "CSAT Cohere Response Rate"
    value_format: "0.00\%"
    type: number
    sql:(${csat_cohere_replied})/nullif(${csat_cohere_replied}+ ${csat_cohere_offered},0) * 100 ;;
    drill_fields: [score_detail*]
    description: "Answered / Total Offered"
  }

  measure: csat_overall_response_rate {
    group_label: "CX CSAT"
    label: " CSAT Overall Response Rate"
    value_format: "0.00\%"
    type: number
    sql:${csat_cohere_replied}/nullif(${csat_resolved_question_answer_offered}-${csat_reconnect_question_answer_yes},0) * 100 ;;
    drill_fields: [score_detail*]
    description: "CSAT Cohere Response Rate / ( CSAT Resolved Question Total Offered - CSAT Reconnect answered 'Yes') * 100"
  }

  dimension: agent_owning_csat {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.custom_agent_owning_csat ;;
  }

  dimension: csat_agent_team_lead {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.csat_agent_team_lead ;;
  }

  dimension: csat_agent_pod {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.csat_agent_pod ;;
  }

  dimension: csat_agent_age {
    group_label: "CX CSAT"
    type: string
    sql: ${TABLE}.csat_agent_age ;;
  }

  dimension_group: csat_agent_cohort {
    group_label: "CX CSAT"
    type: time
    sql: ${TABLE}.csat_agent_cohort ;;
  }

  dimension_group: csat_cohort_starting_flag {
    group_label: "CX CSAT"
    type: time
    sql: ${TABLE}.csat_cohort_starting_flag ;;
  }

  dimension: csat_agent_cohort_flag_created {
    group_label: "CX CSAT"
    type: yesno
    sql: ${TABLE}.csat_agent_cohort_flag ;;
  }

  dimension_group: csat_cohort_week_number {
    group_label: "CX CSAT"
    type: duration
    intervals: [week]
    sql_start: ${csat_cohort_starting_flag_raw};;
    sql_end: ${created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension: csat_agent_cohort_flag_solved {
    group_label: "CX CSAT"
    type: yesno
    sql:  ${TABLE}.csat_cohort_starting_flag > ${tickets_history_fact.solved_raw};;
  }

  ###### HRX CSAT ########

  dimension: hrx_csat_score {
    group_label: "HRX dimensions"
    type: number
    sql: ${TABLE}.hrx_csat_score ;;
  }

  dimension: hrx_agent_csat_score_categories {
    group_label: "HRX dimensions"
    type: string
    sql: case
            when ${hrx_csat_score} in ('1','2') then 'Negative'
            when ${hrx_csat_score} in ('3') then 'Neutral'
            when ${hrx_csat_score} in ('4','5') then 'Positive'
            end;;
  }

  dimension: hrx_csat_agent_name {
    group_label: "HRX dimensions"
    type: string
    sql: ${TABLE}.hrx_csat_agent_name ;;
  }

  dimension: hrx_csat_follow_up_answer {
    group_label: "HRX dimensions"
    type: string
    sql: ${TABLE}.hrx_csat_follow_up_answer ;;
  }

  measure: count_hrx_csat_responses {
    group_label: "HRX measures"
    type: sum
    sql: case when ${hrx_csat_score} is not null then 1 else 0 end ;;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: avg_hrx_csat_score {
    group_label: "HRX measures"
    type: average
    sql: ${hrx_csat_score} ;;
    value_format_name: decimal_1
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: pct_hrx_csat_responses {
    group_label: "HRX measures"
    label: "% HRX CSAT response rate"
    type: number
    sql: ${count_hrx_csat_responses} / nullif(${count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  dimension: is_hrx_csat_score_1_or_2 {
    group_label: "HRX measures"
    type: yesno
    hidden: yes
    sql: ${hrx_csat_score} in ('1','2');;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  dimension: is_hrx_csat_score_3 {
    group_label: "HRX measures"
    type: yesno
    hidden: yes
    sql: ${hrx_csat_score} in ('3');;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }


  dimension: is_hrx_csat_score_4_or_5 {
    group_label: "HRX measures"
    type: yesno
    hidden: yes
    sql: ${hrx_csat_score} in ('4','5');;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: count_hrx_csat_score_1_or_2  {
    group_label: "HRX measures"
    label: "Count Distinct HRX Csat 1 or 2"
    type: count_distinct
    filters: {
      field: is_hrx_csat_score_1_or_2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: count_hrx_csat_score_3  {
    group_label: "HRX measures"
    label: "Count Distinct HRX Csat 3"
    type: count_distinct
    filters: {
      field: is_hrx_csat_score_3
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: count_hrx_csat_score_4_or_5  {
    group_label: "HRX measures"
    label: "Count Distinct HRX Csat 4 or 5"
    type: count_distinct
    filters: {
      field: is_hrx_csat_score_4_or_5
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: avg_hrx_csat_score_negative {
    group_label: "HRX measures"
    label: "Avg % HRX Csat 1 or 2"
    value_format_name: percent_1
    type: number
    sql: ${count_hrx_csat_score_1_or_2}/nullif(${count_hrx_csat_responses},0) ;;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: avg_hrx_csat_score_neutral {
    group_label: "HRX measures"
    label: "Avg % HRX Csat 3"
    value_format_name: percent_1
    type: number
    sql: ${count_hrx_csat_score_3}/nullif(${count_hrx_csat_responses},0) ;;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  measure: avg_hrx_csat_score_positive {
    group_label: "HRX measures"
    label: "Avg % HRX Csat 4 or 5"
    value_format_name: percent_1
    type: number
    sql: ${count_hrx_csat_score_4_or_5}/nullif(${count_hrx_csat_responses},0) ;;
    drill_fields: [ticket_detail*, hrx_csat_score, hrx_csat_follow_up_answer, hrx_csat_agent_name]
  }

  ##############

  dimension: escalator_name {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.escalator_name ;;
  }

  dimension: escalator_team_lead {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.escalator_team_lead ;;
  }

  dimension: escalator_pod {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.escalator_pod ;;
  }

  dimension: escalator_age {
    group_label: "CX dimensions"
    type: string
    sql: ${TABLE}.escalator_age ;;
  }

  dimension_group: escalator_cohort {
    group_label: "CX dimensions"
    type: time
    sql: ${TABLE}.escalator_cohort ;;
  }

  dimension_group: escalator_cohort_starting_flag {
    group_label: "CX dimensions"
    type: time
    sql: ${TABLE}.escalator_cohort_starting_flag ;;
  }

  dimension_group: escalator_cohort_week_number {
    group_label: "CX dimensions"
    type: duration
    intervals: [week]
    sql_start: ${escalator_cohort_starting_flag_raw};;
    sql_end: ${created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension: escalator_cohort_flag {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.escalator_cohort_flag ;;
  }

  dimension: opening_team_identity {
    type: string
    sql: ${TABLE}.opening_team_identity ;;
  }

  dimension: what_is_your_request_or_inquiry_related_to_ {
    type: string
    sql: ${TABLE}.custom_what_is_your_request_or_inquiry_related_to_ ;;
  }

  dimension: why_did_the_user_reach_out {
    type: string
    sql: ${TABLE}.custom_why_did_the_user_reach_out ;;
  }

  dimension: zd_profile_type {
    type: string
    sql: ${TABLE}.zd_profile_type ;;
  }

  dimension: admin_tag {
    type: string
    sql: ${TABLE}.admin_tag ;;
  }

  dimension: tags {
    type: string
    sql: ${TABLE}.all_tags_aggregated ;;
  }

  dimension: agent_who_first_solved {
    type: string
    sql: ${TABLE}.first_solver_name ;;
  }

  dimension: first_ever_assignee_name {
    type: string
    sql: ${TABLE}.first_assignee_name ;;
    description: "The 1st ever assignee name"
  }

  dimension: first_assignee_support_team_lead {
    type: string
    sql: ${TABLE}.first_assignee_support_team_lead ;;
    description: "Agents CX Support Team"
  }

  dimension: first_assignee_pod_affiliation {
    type: string
    sql: ${TABLE}.first_assignee_pod_affiliation ;;
    description: "Agents CX POD Team"
  }

  dimension: first_assignee_age {
    type: string
    sql: ${TABLE}.first_assignee_age ;;
    description: "Agents CX Age in Team"
  }

  dimension_group: first_assignee_cohort {
    type: time
    sql: ${TABLE}.first_assignee_cohort ;;
    description: "Agents CX Cohort in Team"
  }

  dimension_group: first_assignee_cohort_starting_flag {
    type: time
    hidden:yes
    sql: ${TABLE}.first_assignee_cohort_starting_flag ;;
    description: "Agents CX Cohort in Team"
  }

  dimension: first_assignee_cohort_flag {
    type: yesno
    sql:  case
              when ${TABLE}.first_assignee_cohort_starting_flag < ${tickets.created_raw}  then 'true'
              else 'false'
          end;;
  }

  dimension_group: first_assignee_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${first_assignee_cohort_starting_flag_raw};;
    sql_end: ${tickets.created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension: temp_coreops_exclude_certain_root_causes_prior_14th_november {
    type: yesno
    sql: case
          when ${TABLE}.custom_root_cause_support in ('eor__managing_existing_contract__payroll__payroll_adjustment_product_guidance', 'eor__managing_existing_contract__eor_invoices__off-cycle_invoice', 'eor__managing_existing_contract__payslip__item_clarification') and ${created_date} < '2022-11-14' then false
          else true
          end ;;
    description: "Requestor: Anilcan, exclude following custom root causes prior 14th November 2022:
    eor__managing_existing_contract__payroll__payroll_adjustment_product_guidance,
    eor__managing_existing_contract__eor_invoices__off-cycle_invoice,
    eor__managing_existing_contract__payslip__item_clarification"
  }

  dimension: sf_tier {
    type: string
    sql: ${TABLE}.sf_tier ;;
  }

  dimension: sf_team_size {
    type: string
    sql: ${TABLE}.sf_team_size ;;
  }

  dimension_group: initially_assigned{
    group_label: "CX dimensions"
    #hidden:  yes
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time
    ]
    sql: ${tickets_history_fact.initially_assigned_raw} ;;
    description: "Date of ticket agent being assigned by CX team."
  }

  dimension_group: first_status_update_by_agent{
    group_label: "CX dimensions"
    #hidden:  yes
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time
    ]
    sql: ${tickets_history_fact.first_updated_status_raw} ;;
    description: "Date of ticket status being updated from open for the first time by CX team."
  }

  dimension: minutes_to_first_status_update {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(minute, ${initially_assigned_raw}, ${first_status_update_by_agent_raw}) ;;
    description: "Time in minutes from ticket being assigned for CX to first  status change."
  }

  dimension: hours_to_first_status_update {
    group_label: "CX dimensions"
    type: number
    sql: 1.00 * TIMESTAMPDIFF(hour, ${initially_assigned_raw}, ${first_status_update_by_agent_raw}) ;;
    description: "Time in minutes from ticket being assigned for CX to first  status change."
  }

  measure: avg_minutes_to_first_status_update {
    type: average
    group_label: "CX measures"
    sql:  ${minutes_to_first_status_update} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_first_status_update {
    type: number
    group_label: "CX measures"
    sql:  median(${minutes_to_first_status_update}) ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: count_incorrectly_escalated {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${was_incorrectly_escalated} = 'Yes' then ${id} end ;;
    filters: [was_incorrectly_escalated: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: incorrectly_escalated_percentage {
    type: number
    group_label: "CX measures"
    value_format: "0.00%"
    sql: ${count_incorrectly_escalated}* 1.0 /NULLIF(${count_cx_escalated_tickets},0) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_incorrect_level_raise_reason {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${has_incorrect_level_raise_reason} = 'Yes' then ${id} end ;;
    filters: [has_incorrect_level_raise_reason: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: incorrect_level_raise_reason_percentage {
    type: number
    group_label: "CX measures"
    value_format: "0.00%"
    sql: ${count_incorrect_level_raise_reason}* 1.0 /NULLIF(${count_cx_escalated_to_payroll} + ${count_cx_escalated_to_payroll},0) ;;
    description: "Tickets with tag tag_l1_incorrect_level_raise_at / L1 tickets Escalated to Payroll or HRX"
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_delayed_handoff {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${is_delayed_handoff} = 'Yes' then ${id} end ;;
    filters: [is_delayed_handoff: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_handoffed {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${is_handoffed} = 'Yes' then ${id} end ;;
    filters: [is_handoffed: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: delayed_handoff_percentage {
    type: number
    label: " Delayed Handoffed %"
    group_label: "CX measures"
    value_format: "0.0%"
    sql: ${count_delayed_handoff}* 1.0 /NULLIF(${count_handoffed},0) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_jira_escalated {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${is_jira_escalated} = 'Yes' then ${id} end ;;
    filters: [is_jira_escalated: "Yes"]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_jira_escalated_and_internally_breached {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${is_jira_escalated} = 'Yes' and ${is_internally_breached} = 'Yes' then ${id} end ;;
    filters: [is_jira_escalated: "Yes",is_internally_breached: "Yes" ]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: jira_escalated_1st_internal_breach_percentage {
    type: number
    label: " JIRA Escalated 1st Internal Breach %"
    group_label: "CX measures"
    value_format: "0.0%"
    sql: ${count_jira_escalated_and_internally_breached}* 1.0 /NULLIF(${count_jira_escalated},0) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_jira_escalated_and_externally_breached {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${is_jira_escalated} = 'Yes' and ${is_externally_breached} = 'Yes' then ${id} end ;;
    filters: [is_jira_escalated: "Yes",is_externally_breached: "Yes" ]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: jira_escalated_2ns_external_breach_percentage {
    type: number
    label: " JIRA Escalated 2nd External Breach %"
    group_label: "CX measures"
    value_format: "0.0%"
    sql: ${count_jira_escalated_and_externally_breached}* 1.0 /NULLIF(${count_jira_escalated},0) ;;
    drill_fields: [ticket_escalated_detail*]
  }

  measure: count_jira_escalated_and_extendedly_breached {
    type: count_distinct
    group_label: "CX measures"
    sql: case when ${is_jira_escalated} = 'Yes' and ${is_extendedly_breached} = 'Yes' then ${id} end ;;
    filters: [is_jira_escalated: "Yes",is_extendedly_breached: "Yes" ]
    drill_fields: [ticket_escalated_detail*]
  }

  measure: jira_escalated_3rd_extendedly_breach_percentage {
    type: number
    label: " JIRA Escalated 3rd Extendedly Breach %"
    group_label: "CX measures"
    value_format: "0.0%"
    sql: ${count_jira_escalated_and_extendedly_breached}* 1.0 /NULLIF(${count_jira_escalated},0) ;;
    drill_fields: [ticket_escalated_detail*]
  }


  ###################
  #                 #
  # MEASURES FOR BO #
  ###################

  measure: count_tickets_with_poa_tag {
    group_label: "BO dimensions"
    type: count
    filters: [has_poa_tag: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_tickets_with_advance_tag {
    group_label: "BO dimensions"
    type: count
    filters: [has_advance_tag: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_tickets_with_eor_quote_tag {
    group_label: "BO dimensions"
    type: count
    filters: [has_eor_quote_tag: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_tickets_with_amendment_tag {
    group_label: "BO dimensions"
    type: count
    filters: [has_eor_amendment_tag: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_tickets_with_eor_quote_or_amendment_tag {
    group_label: "BO dimensions"
    type: count
    filters: [has_eor_quote_or_amendment_tag: "Yes"]
    drill_fields: [ticket_detail*]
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
    sql: coalesce(${tickets_history_fact.first_solved_raw},${tickets_history_fact.first_closed_raw}) ;;
    description: "Date of ticket being solved or closed for the first time by EX team."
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
    group_label: "CX dimensions"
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
    group_label: "CX dimensions"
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
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${created_time}, ${ex_first_resolution_time}) / 60  ;;
    description: "Time in hours from ticket created to ticket being solved for the first time."
    value_format_name: duration_hours
  }

  dimension: ex_is_one_touch_solved {
    group_label: "HRX dimensions"
    type: yesno
    sql: coalesce(${tickets_escalations_to_emp_exp.count_comments_from_ex}, ${tickets.number_of_ex_comments}, 0) = 1 and ${is_solved} = true;;
    description: "Ticket is solved after only one response from EX specialist."
  }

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

  dimension: ex_is_first_solved_inside_sla {
    group_label: "HRX dimensions"
    type: yesno
    sql: ${ex_hours_to_first_solve} <= 48;;
    description: "EX ticket is solved for the first time within SLA (48h)."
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
    sql: atediff(minute, ${updated_raw}, current_timestamp())/60 ;;
    description: "Time in hours from ticket last update to now."
    value_format_name: duration_hours
  }

  dimension: ex_hours_from_last_comment_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, ${tickets_escalations_to_emp_exp.last_comment_created_raw}, current_timestamp())/60 ;;
    description: "Time in hours from last comment to now."
    value_format_name: duration_hours
  }

  dimension: ex_hours_from_last_comment_or_update_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(minute, coalesce(${last_ex_or_payroll_comment_created_at_time}, ${updated_raw}), current_timestamp())/60 ;;
    description: "Time in hours from last EX comment or update to now."
    value_format_name: duration_hours
  }

  dimension: ex_days_from_last_comment_or_update_to_now {
    group_label: "HRX dimensions"
    type: number
    sql: datediff(hour, coalesce(${last_ex_or_payroll_comment_created_at_time}, ${updated_raw}), current_timestamp())/24 ;;
    description: "Time in days from last EX comment or update to now."
    value_format_name: duration_days
  }

  dimension: time_from_created_to_now_business_hours {
    type: number
    sql: ${TABLE}.time_from_created_to_now_business_hours ;;
    group_label: "HRX dimensions"
    value_format_name: duration_hours
    description: "Time in business hours (weekends excluded) from created to now."
  }


  dimension: time_from_created_to_now_hours {
    type: number
    sql: ${TABLE}.time_from_created_to_now_hours ;;
    group_label: "HRX dimensions"
    value_format_name: duration_hours
    description: "Time in hours from created to now."
  }

  dimension: hrx_daily_tasks_is_high_time {
    type: yesno
    sql: case
            when ${status} in ('open', 'new') and ${ex_first_response_raw} is null then ${time_from_created_to_now_business_hours} > 24
            when ${status} in ('open', 'new') and ${ex_first_response_raw} is not null and ${ex_first_resolution_raw} is null then ${time_from_created_to_now_business_hours} > 48
            when ${status} in ('open', 'new') and ${ex_first_response_raw} is not null and ${ex_first_resolution_raw} is not null then ${time_from_created_to_now_business_hours} > 120
        end ;;
    group_label: "HRX dimensions"
    description: "Flag - is high time reached:
    - if not responded for over 24h
    - if responded but not first resolved for over 48h
    - if responded and firts resolved but still acitonable for over 5 days"
  }

  dimension: hrx_daily_tasks_is_aged_or_expired {
    type: yesno
    sql: ${time_from_created_to_now_hours} > 14 * 24 and ${status} in ('open', 'new', 'hold', 'pending');;
    group_label: "HRX dimensions"
    description: "Flag - is aged or expired - created over 14 days ago."
  }

  dimension: hrx_form_was_manager_involved {
    type: yesno
    group_label: "HRX dimensions"
    label: "HRX Form - Manager Involved?"
    sql: ${TABLE}.was_manager_involved ;;
    description: "Flag if manager was involved."
  }

  dimension: hrx_form_why_was_sla_breached {
    type: string
    group_label: "HRX dimensions"
    label: "HRX Form - Why was SLA breached?"
    sql: ${TABLE}.hrx_form_why_was_sla_breached ;;
    description: "Dropdown indicating reason for breach."
  }

  dimension: hrx_form_sla_breached_explain_what_happened {
    type: string
    group_label: "HRX dimensions"
    label: "HRX Form - Briefly explain what happened"
    sql: ${TABLE}.hrx_form_sla_breached_explain_what_happened ;;
    description: "Freetext to explain what happened."
  }



  ############################### CX Reporting Filters for Specific Dashes #######################################################

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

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
          when ${tickets_field_history.updated_raw} is not null
            and ${tickets_field_history.updated_raw} between date_trunc('day', {% parameter date_selector %})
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
          when ${tickets_field_history.updated_raw} is not null
            and ${tickets_field_history.updated_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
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

  dimension: has_tags_user_non_responsive {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.tags_non_responsive = 1;;
    description: "Tickets with a tag of User non-responsive from the initial_message."
  }

  dimension: has_tags_escalated_from_support {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.tags_escalated_from_support = 1;;
    description: "Tickets with a tag of escalated_from_support."
  }

  dimension: has_tags_deescalated_to_support {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.tags_deescalate_to_support = 1;;
    description: "Tickets with a tag of deescalate_to_support."
  }

  dimension: has_tags_l2_misescalated {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.tags_l2_misescalated = 1;;
    description: "Tickets with a tag of l2_misecalated."
  }

  dimension: has_tags_l2_confirmed{
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.tags_l2_confirmed = 1;;
    description: "Tickets with a tag of l2_confirmed."
  }

  dimension: has_tags_frt_is_breached{
    group_label: "CX dimensions"
    label: "Is FRT Breached - SoP v2"
    type: yesno
    sql: ${TABLE}.tags_frt_is_breached = 1;;
    description: "Tickets with tag frt_is_breached."
  }

  dimension: has_tags_escalated_to_phone_support{
    group_label: "CX dimensions"
    label: "Is Escalated to Phone Support"
    type: yesno
    sql: ${TABLE}.tags_escalated_to_phone_support = 1;;
    description: "Tickets with tag escalated_to_phone_support."
  }

  dimension: has_tags_2fa_call_back{
    group_label: "CX dimensions"
    label: "Is Tagged with 2FA Call Back"
    type: yesno
    sql: ${TABLE}.tags_2fa_call_back = 1;;
    description: "Tickets with tag 2fa_call_back."
  }

  dimension: ih_reason_coaching_opportunity{
    group_label: "CX dimensions"
    label: "IH reason - coaching opportunity"
    type: string
    sql: ${TABLE}.ih_reason_coaching_opportunity;;
    description: "Tickets with a Internal Help tag for TLs to follow up."
  }

  dimension: ih_reason_enablement_opportunity{
    group_label: "CX dimensions"
    label: "IH reason - enablement opportunity"
    type: string
    sql: ${TABLE}.ih_reason_enablement_opportunity;;
    description: "Tickets with a Internal Help tag for Enablement to follow up."
  }

  dimension: incorrect_level_raise_reason{
    group_label: "CX dimensions"
    label: "Incorrect Level 1 Raise Reason"
    type: string
    sql: ${TABLE}.incorrect_level_raise_reason;;
    description: "Tickets with a incorrect_level_raise tag for CX to follow up."
  }

  dimension: was_incorrectly_escalated {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.was_incorrectly_escalated;;
    description: "Tickets that were incorrectly escalated to other teams."
  }

  dimension: has_incorrect_level_raise_reason {
    group_label: "CX dimensions"
    type: yesno
    sql: ${incorrect_level_raise_reason} is not null;;
    description: "Tickets that were incorrectly escalated to other teams."
  }


  dimension: is_on_hold_with_jira_escalated_closed {
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.zd_on_hold_with_jira_escalated_already_closed;;
    description: "Tickets that were incorrectly escalated to other teams."
  }

  dimension: is_chat_abandoned_by_enduser_after_5m_rt {
    label: "End-User Abandoned chat after Waiting 5m "
    group_label: "CX dimensions"
    type: yesno
    sql: ${TABLE}.enduser_abandoned_after_5m_frt;;
    description: "Tickets with a tag of User non-responsive from the initial_message."
  }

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
    description: "Count chats enduser never replied back (and response time was higher than 5m)"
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
    description: "Count chats tagged as enduser Non-Responsive"
  }

  measure: pct_abandoned_chats {
    group_label: "CX measures"
    label: "% abandoned chats "
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_abandoned_chats}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
  }

  measure: pct_nonresponsive {
    group_label: "CX measures"
    label: "% Non-Responsive "
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_chats_with_tag_non_responsive}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
  }



  ################################################################################################


##############################################################
#                            MEASURES                        #
##############################################################

  measure: count {
    label: "Count Tickets"
    type: count
    drill_fields: [ticket_detail*]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=tickets.time_from_created_to_now_business_hours+desc"}
  }

  measure: count_percent {
    type: percent_of_total
    sql: ${count} ;;
    drill_fields: [ticket_detail*]
  }

  measure: count_and_percentage_hovering {
    type: count
    drill_fields: [ticket_detail*]
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
  }

  measure: count_distinct_tickets {
    label: "Count Distinct Tickets"
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [ticket_detail*]
  }

  measure: count_pending_tickets {
    type: count
    drill_fields: [ticket_detail*]
    label: "Pending"
    filters: {
      field: is_pending
      value: "Yes"
    }
  }

  measure: count_new_tickets {
    type: count
    drill_fields: [ticket_detail*]
    filters: {
      field: is_new
      value: "Yes"
    }
  }

  measure: count_tickets_on_hold {
    type: count
    drill_fields: [ticket_detail*]
    label: "Hold"
    filters: {
      field: is_hold
      value: "Yes"
    }
  }

  measure: count_open_tickets {
    type: count
    drill_fields: [ticket_detail*]
    label: "Open"
    filters: {
      field: is_open
      value: "Yes"
    }
  }

  measure: count_solved_tickets {
    type: count
    drill_fields: [ticket_detail*]
    label: "Solved"
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
  }

  measure: count_closed_tickets {
    type: count
    drill_fields: [ticket_detail*]
    label: "Closed"
    filters: {
      field: tickets.is_closed
      value: "Yes"
    }
  }

  measure: count_solved_escalated_tickets {
    group_label: "CX measures"
    type: count
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_solved_not_escalated_tickets {
    group_label: "CX measures"
    type: count
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [ticket_detail*]
  }

  measure: count_not_solved_tickets {
    group_label: "CX measures"
    type: count
    filters: [is_solved: "No"]
    drill_fields: [ticket_detail*]
  }

  measure: first_resolution_rate {
    group_label: "CX measures"
    type: number
    value_format: "0.00%"
    sql: ${count_solved_not_escalated_tickets} / (${count_solved_escalated_tickets} + ${count_solved_not_escalated_tickets} + ${count_not_solved_tickets});;
    drill_fields: [ticket_detail*]
  }

  measure: count_created_escalated_same_day_tickets {
    group_label: "CX measures"
    type: count
    filters: [is_created_escalated_same_day: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_created_escalated_or_solved_same_day {
    group_label: "CX measures"
    type: count
    filters: [is_created_escalated_or_solved_same_day: "Yes"]
    drill_fields: [ticket_detail*]
  }

  measure: count_resolution_sla_breached {
    group_label: "CX measures"
    label: "Count tickets with resolution SLA breached"
    type: count
    drill_fields: [breached_at_detail*]
    filters: [is_resolution_sla_breached: "Yes"]
  }

  measure: count_is_requester_wait_time_sla_breached {
    group_label: "CX measures"
    label: "Count tickets with Requester Wait Time SLA breached"
    type: count
    drill_fields: [breached_at_detail*]
    filters: [is_requester_wait_time_sla_breached: "Yes"]
  }

  measure: count_first_reply_sla_breached {
    group_label: "CX measures"
    label: "Count tickets with 1st Reply SLA breached"
    type: count
    drill_fields: [breached_at_detail*]
    filters: [is_first_reply_sla_breached: "Yes"]
  }

  measure: count_next_reply_sla_breached {
    group_label: "CX measures"
    label: "Count tickets with Next Reply SLA breached"
    type: count
    drill_fields: [breached_at_detail*]
    filters: [is_next_reply_sla_breached: "Yes"]
  }

  ######### SLA by Responses ############

  measure: count_responses_resolution_sla_breached {
    group_label: "CX measures"
    label: "Count responses with resolution SLA breached"
    type: sum
    sql:  ${TABLE}.count_agent_work_time_breach;;
    drill_fields: [sla_resolution_detail*]
  }

  measure: count_responses_requester_wait_time_sla_breached {
    group_label: "CX measures"
    label: "Count responses with Requester Wait Time SLA breached"
    type: sum
    sql:  ${TABLE}.count_requester_wait_time_breach;;
    drill_fields: [sla_requester_wait_time_detail*]
  }

  measure: count_responses_first_reply_sla_breached {
    group_label: "CX measures"
    label: "Count responses with 1st Reply SLA breached"
    type: sum
    sql:  ${TABLE}.count_first_reply_time_breach;;
    drill_fields: [sla_first_reply_detail*]
  }

  measure: count_responses_next_reply_sla_breached {
    group_label: "CX measures"
    label: "Count responses with Next Reply SLA breached"
    type: sum
    sql:  ${TABLE}.count_next_reply_time_breach;;
    drill_fields: [sla_next_reply_detail*]
  }

  measure: count_responses_resolution_sla {
    group_label: "CX measures"
    label: "Count total responses for resolution SLA "
    type: sum
    sql:  ${TABLE}.count_agent_work_time ;;
    drill_fields: [sla_resolution_detail*]
  }

  measure: count_responses_requester_wait_time_sla {
    group_label: "CX measures"
    label: "Count total responses for Requester Wait Time SLA "
    type: sum
    sql:  ${TABLE}.count_requester_wait_time ;;
    drill_fields: [sla_requester_wait_time_detail*]
  }

  measure: count_responses_first_reply_sla{
    group_label: "CX measures"
    label: "Count total responses for 1st Reply SLA "
    type: sum
    sql:  ${TABLE}.count_first_reply_time ;;
    drill_fields: [sla_first_reply_detail*]
  }

  measure: count_responses_next_reply_sla {
    group_label: "CX measures"
    label: "Count total responses for Next Reply SLA "
    type: sum
    sql:  ${TABLE}.count_next_reply_time ;;
    drill_fields: [sla_next_reply_detail*]
  }

  measure: pct_resolution_sla_responses_breached {
    group_label: "CX measures"
    label: " % SLA Resolution Responses Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_responses_resolution_sla_breached}/nullif(${count_responses_resolution_sla},0) * 100 ;;
    drill_fields: [sla_resolution_detail*]
  }

  measure: pct_requester_wait_time_sla_responses_breached {
    group_label: "CX measures"
    label: " % SLA Requester Wait Time Responses Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_responses_requester_wait_time_sla_breached}/nullif(${count_responses_requester_wait_time_sla},0) * 100 ;;
    drill_fields: [sla_requester_wait_time_detail*]
  }

  measure: pct_first_reply_sla_responses_breached {
    group_label: "CX measures"
    label: " % SLA 1st Reply Responses Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_responses_first_reply_sla_breached}/nullif(${count_responses_first_reply_sla},0) * 100 ;;
    drill_fields: [sla_first_reply_detail*]
  }

  measure: pct_next_reply_sla_responses_breached {
    group_label: "CX measures"
    label: " % SLA Next Reply Responses Breached"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_responses_next_reply_sla_breached}/nullif(${count_responses_next_reply_sla},0) * 100 ;;
    drill_fields: [sla_next_reply_detail*]
  }

  measure: count_inbound {
    type: count
    drill_fields: [ticket_detail*]
    filters: [inbound_or_outbound: "inbound"]
  }

  measure: count_outbound {
    type: count
    drill_fields: [ticket_detail*]
    filters: [inbound_or_outbound: "outbound"]
  }

###############
  #measure: escalation_rate {
  #  group_label: "CX measures"
  #  type: number
  #  value_format: "0.00%"
  #  sql: ${count_solved_escalated_tickets} / (${count_solved_escalated_tickets} + ${count_solved_not_escalated_tickets} + ${count_not_solved_tickets});;
  #  drill_fields: [ticket_detail*]
  #}

  measure: escalation_rate2 {
    label: "Escalation Rate (all tickets)"
    group_label: "CX measures"
    type: number
    value_format: "0.00%"
    sql: ${count_cx_escalated_tickets} / nullif(${count},0);;
    drill_fields: [ticket_detail*]
  }

  measure: escalation_rate {
    group_label: "CX measures"
    type: number
    value_format: "0.00%"
    sql: ${count_created_escalated_same_day_tickets} / nullif(${count_created_escalated_or_solved_same_day},0);;
    drill_fields: [ticket_detail*]
  }

  measure: count_mtd_tickets {
    type: count_distinct
    sql: CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${created_raw})
      THEN ${id} ELSE NULL END ;;
    drill_fields: [ticket_detail*]
  }

  measure: prio_rank {
    type: max
    sql: ${priority_rank} ;;
  }

  measure: avg_days_to_solve {
    type: average
    sql: ${days_to_solve} ;;
    value_format_name: decimal_2
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: avg_minutes_to_solve {
    type: average
    sql:  ${minutes_to_solve} ;;
    value_format_name: decimal_2
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: avg_minutes_to_solve_escalated {
    type: average
    sql:  ${minutes_to_solve} ;;
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_solve {
    type: median
    sql:${minutes_to_solve};;
    value_format_name: decimal_2
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_hs_to_solve {
    type: median
    sql:${hours_to_solve};;
    value_format_name: decimal_2
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_solve_number {
    type: number
    label: "Median Minutes to Solve (Technical)"
    sql:median(${minutes_to_solve});;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: median_hs_to_solve_number {
    type: number
    label: "Median Hs to Solve (Technical)"
    sql:median(${hours_to_solve});;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_solve_escalated {
    type: median
    sql:  ${minutes_to_solve} ;;
    group_label: "Time to Solve"
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: average_minutes_to_solve_escalated {
    type: average
    sql:  ${minutes_to_solve} ;;
    group_label: "Time to Solve"
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_solve_not_escalated {
    type: median
    sql:  ${minutes_to_solve} ;;
    group_label: "Time to Solve"
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
  }

  measure: average_minutes_to_solve_not_escalated {
    type: average
    sql:  ${minutes_to_solve} ;;
    group_label: "Time to Solve"
    value_format_name: decimal_2
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_p10 {
    type: percentile
    percentile: 10
    label: "Minutes to Solve p10"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_p25 {
    type: percentile
    percentile: 25
    label: "Minutes to Solve p25"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_p50 {
    type: percentile
    percentile: 50
    label: "Minutes to Solve p50 (median)"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_p75 {
    type: percentile
    percentile: 75
    label: "Minutes to Solve p75"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_p90 {
    type: percentile
    percentile: 90
    label: "Minutes to Solve p90"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail3*]
  }

  measure: days_to_solve_p90 {
    type: percentile
    percentile: 90
    label: "Days to Solve p90"
    group_label: "Time to Solve"
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: ${minutes_to_solve}/60/24;;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail3*]
    #link: {label: "p90"  url: "{{ minutes_to_solve_p90._link }}&f[tickets.minutes_to_solve_p90]>p90&sorts=tickets.minutes_to_solve+desc"}
  }

  measure: minutes_to_solve_p95 {
    type: percentile
    percentile: 95
    label: "Minutes to Solve p95"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes"]
    drill_fields: [response_detail3*]
  }

  measure: minutes_to_solve_escalated_p10 {
    type: percentile
    percentile: 10
    label: "Minutes to Solve Escalated p10"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_escalated_p25 {
    type: percentile
    percentile: 25
    label: "Minutes to Solve Escalated p25"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_escalated_p50 {
    type: percentile
    percentile: 50
    label: "Minutes to Solve Escalated p50 (median)"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_escalated_p75 {
    type: percentile
    percentile: 75
    label: "Minutes to Solve Escalated p75"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_escalated_p90 {
    type: percentile
    percentile: 90
    label: "Minutes to Solve Escalated p90"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail3*]
    #link: {label: "p90 Detail"  url: "{{ sort_by_p90._link }}&sorts=tickets.minutes_to_solve+desc"}
  }

  measure: minutes_to_solve_escalated_p95 {
    type: percentile
    percentile: 95
    label: "Minutes to Solve Escalated p95"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "Yes"]
    drill_fields: [response_detail3*]
  }

  measure: minutes_to_solve_not_escalated_p10 {
    type: percentile
    percentile: 10
    label: "Minutes to Solve Not Escalated p10"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_not_escalated_p25 {
    type: percentile
    percentile: 25
    label: "Minutes to Solve Not Escalated p25"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_not_escalated_p50 {
    type: percentile
    percentile: 50
    label: "Minutes to Solve Not Escalated p50 (median)"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_not_escalated_p75 {
    type: percentile
    percentile: 75
    label: "Minutes to Solve Not Escalated p75"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail*]
  }

  measure: minutes_to_solve_not_escalated_p90 {
    type: percentile
    percentile: 90
    label: "Minutes to Solve Not Escalated p90"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail3*]
    #link: {label: "p90"  url: "{{ sort_by_p90._link }}&sorts=tickets.minutes_to_solve+desc"}
  }

  measure: minutes_to_solve_not_escalated_p95 {
    type: percentile
    percentile: 95
    label: "Minutes to Solve Not Escalated p95"
    group_label: "Time to Solve"
    sql: ${minutes_to_solve};;
    filters: [is_solved: "Yes", is_escalated_by_cx: "No"]
    drill_fields: [response_detail3*]
  }


  measure: median_minutes_to_close {
    type: median
    sql:${minutes_to_close};;
    value_format_name: decimal_2
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: avg_minutes_handling_time {
    type: average
    sql:  1.00 * datediff(minute, coalesce(${tickets_norah_history_fact.initially_assigned_raw},${tickets_history_fact.initially_assigned_raw}), ${tickets_history_fact.solved_raw}) ;;
    value_format_name: decimal_2
    filters: {
      field: tickets.is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: avg_hours_to_solve {
    type: average
    sql:  1.00 * ${hours_to_solve} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: avg_hours_to_solve_excluding_onhold {
    type: average
    sql:  1.00 * ${hours_to_solve_excluding_onhold} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: avg_hours_to_solve_excluding_pending {
    label: "TPT - AVG Hours to solve excluding pending"
    type: average
    sql:  1.00 * ${hours_to_solve_excluding_pending} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: avg_hours_to_solve_excluding_onhold_and_pending {
    type: average
    sql:  1.00 * ${hours_to_solve_excluding_onhold_and_pending} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: median_hours_to_solve_excluding_onhold_and_pending {
    type: median
    sql:  1.00 * ${hours_to_solve_excluding_onhold_and_pending} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: my_avg_days_to_solve {
    type: average
    sql: CASE WHEN ${assignee.name} = {% parameter name_select %} THEN ${days_to_solve}
      ELSE NULL END ;;
    value_format_name: decimal_2
    filters: {
      field: is_solved
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: avg_hs_to_first_assigment {
    type: average
    sql: coalesce(${minutes_to_first_assigment}/60, 0) ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_hs_to_first_assigment {
    type: median
    sql: coalesce(${minutes_to_first_assigment}/60, 0) ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail2*]
  }

  measure: avg_minutes_to_first_assigment {
    type: average
    sql: ${minutes_to_first_assigment} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_first_assigment {
    type: median
    sql: ${minutes_to_first_assigment} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail2*]
  }

  measure: median_minutes_seconds_to_first_assigment {
    type: median
    sql: ${minutes_seconds_to_first_assigment} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail2*]
  }

  measure: median_seconds_to_first_assigment {
    type: median
    sql: ${seconds_to_first_assigment} ;;
    value_format: "0.00"
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail2*]
  }

  measure: calculated_minutes_to_first_assigment_responded {
    type: number
    hidden:  yes
    sql: case when ${is_responded_to} = true then ((${seconds_to_first_assigment})/60) end;;
    value_format: "0.00"
    drill_fields: [response_detail*]
  }

  measure: median_calculated_minutes_to_first_assigment {
    type: number
    sql: median(${calculated_minutes_to_first_assigment_responded});;
    value_format: "0.00"
    drill_fields: [response_detail*]
  }

  measure: avg_minutes_to_first_response {
    type: average
    sql: ${minutes_to_first_response} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: avg_minutes_between_assigment_and_first_response {
    type: average
    sql: ${minutes_between_first_assigment_and_first_response} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_minutes_between_assigment_and_first_response {
    type: median
    sql: ${minutes_between_first_assigment_and_first_response} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_seconds_between_assigment_and_first_response {
    type: median
    sql: ${seconds_between_first_assigment_and_first_response} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: calculated_minutes_between_assigment_and_first_response_responded {
    type: number
    hidden:  yes
    sql: case when ${is_responded_to} = true then ((${seconds_between_first_assigment_and_first_response})/60) end;;
    value_format: "0.00"
    drill_fields: [response_detail*]
  }

  measure: median_calculated_minutes_between_assigment_and_first_response {
    type: number
    sql: median(${calculated_minutes_between_assigment_and_first_response_responded});;
    value_format: "0.00"
    drill_fields: [response_detail*]
  }

  measure: median_minutes_seconds_between_assigment_and_first_response {
    type: median
    sql: ${minutes_seconds_between_first_assigment_and_first_response} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail2*]
  }


  measure: avg_hours_to_first_response {
    type: average
    sql: ${hours_to_first_response} ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: median_minutes_to_first_response {
    type: median
    sql: ${minutes_to_first_response} ;;
    value_format_name: decimal_2
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail*]
  }

  measure: median_minutes_seconds_to_first_response {
    type: median
    sql: ${minutes_seconds_to_first_response} ;;
    value_format: "[hh]:mm:ss"
    filters: {
      field: is_responded_to
      value: "Yes"
    }
    drill_fields: [response_detail2*]
  }



  measure: median_hours_to_first_response {
    type: number
    sql: median(${hours_to_first_response}) ;;
    value_format_name: decimal_2
    drill_fields: [response_detail*]
  }

  measure: minutes_to_first_response_p10 {
    type: percentile
    percentile: 10
    label: "p10"
    group_label: "Time to FTR [minutes]"
    sql: ${minutes_to_first_response};;
    drill_fields: [ticket_detail*]
  }

  measure: minutes_to_first_response_p25 {
    type: percentile
    percentile: 25
    label: "p25"
    group_label: "Time to FTR [minutes]"
    sql: ${minutes_to_first_response};;
    drill_fields: [ticket_detail*]
  }

  measure: minutes_to_first_response_median {
    type: number
    label: "p50 (median)"
    group_label: "Time to FTR [minutes]"
    sql: median(${minutes_to_first_response};;
    drill_fields: [ticket_detail*]
  }

  measure: minutes_to_first_response_p75 {
    type: percentile
    percentile: 75
    label: "p75"
    group_label: "Time to FTR [minutes]"
    sql: ${minutes_to_first_response};;
    drill_fields: [ticket_detail*]
  }

  measure: minutes_to_first_response_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    #value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\""
    group_label: "Time to FTR [minutes]"
    sql: ${minutes_to_first_response};;
    drill_fields: [ticket_detail*]
  }

  measure: days_to_first_response_p90 {
    type: percentile
    percentile: 90
    label: "p90"
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    group_label: "Time to FTR [days]"
    sql: ${minutes_to_first_response}/60/24;;
    drill_fields: [ticket_detail*]
  }

##############################################################
#                         CX MEASURES                        #
##############################################################


  measure: count_agent_csat_responses {
    type: count_distinct
    group_label: "CX measures"
    sql: case
            when ${agent_csat_score} is not null then ${id}
         end ;;
    drill_fields: [score_detail*]
  }

  dimension: is_agent_csat_score_1_or_2 {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: ${agent_csat_score} in ('1','2');;
    drill_fields: [score_detail*]
  }

  dimension: is_agent_csat_score_3 {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: ${agent_csat_score} in ('3');;
    drill_fields: [score_detail*]
  }


  dimension: is_agent_csat_score_4_or_5 {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: ${agent_csat_score} in ('4','5');;
    drill_fields: [score_detail*]
  }

  dimension: is_agent_csat_non_positive {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: ${agent_csat_score} in ('1', '2', '3');;
    drill_fields: [score_detail*]
  }

  measure: count_agent_csat_score_1_or_2  {
    group_label: "CX measures"
    label: "Count Distinct Csat 1 or 2"
    type: count_distinct
    filters: {
      field: is_agent_csat_score_1_or_2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [score_detail*]
  }

  measure: count_agent_csat_score_3  {
    group_label: "CX measures"
    label: "Count Distinct Csat 3"
    type: count_distinct
    filters: {
      field: is_agent_csat_score_3
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [score_detail*]
  }

  measure: count_agent_csat_score_4_or_5  {
    group_label: "CX measures"
    label: "Count Distinct Csat 4 or 5"
    type: count_distinct
    filters: {
      field: is_agent_csat_score_4_or_5
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [score_detail*]
  }

  measure: count_agent_csat_score_1_2_or_3  {
    group_label: "CX measures"
    label: "Count Distinct Csat Non-Positive (1,2,3)"
    type: count_distinct
    filters: {
      field: is_agent_csat_non_positive
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [score_detail*]
  }


  measure: avg_agent_csat_score_negative {
    group_label: "CX measures"
    label: "Avg % Csat 1 or 2"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_agent_csat_score_1_or_2}/nullif(${count_agent_csat_responses},0) * 100 ;;
    drill_fields: [score_detail*]
  }

  measure: avg_agent_csat_score_neutral {
    group_label: "CX measures"
    label: "Avg % Csat 3"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_agent_csat_score_3}/nullif(${count_agent_csat_responses},0) * 100 ;;
    drill_fields: [score_detail*]
  }

  measure: avg_agent_csat_score {
    group_label: "CX measures"
    label: "Avg % Csat 4 or 5"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_agent_csat_score_4_or_5}/nullif(${count_agent_csat_responses},0) * 100 ;;
    drill_fields: [score_detail*]
  }

  measure: avg_agent_csat_non_positive {
    group_label: "CX measures"
    label: "Avg % Csat Non-Positive (1,2,3)"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_agent_csat_score_1_2_or_3}/nullif(${count_agent_csat_responses},0) * 100 ;;
    drill_fields: [score_detail*]
  }

  measure: pct_agent_csat_score_categories {
    group_label: "CX measures"
    label: " % Csat Score in Categories"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count}/nullif(${count_agent_csat_responses},0) * 100 ;;
    drill_fields: [score_detail*]
  }



  measure: count_deel_cs_csat_responses {
    type: count_distinct
    group_label: "CX measures"

    sql: case
            when ${deel_cs_csat_score} is not null then ${id}
         end ;;
    drill_fields: [score_detail*]
  }

  dimension: is_deel_csat_score_4_or_5 {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: ${deel_cs_csat_score} in ('4','5');;
    drill_fields: [score_detail*]
  }

  measure: count_deel_csat_score_4_or_5  {
    group_label: "CX measures"
    label: "Count Distinct Deel Csat 4 or 5"
    type: count_distinct
    filters: {
      field: is_deel_csat_score_4_or_5
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [score_detail*]
  }

  measure: pct_deel_csat_score {
    type: number
    label: "% positive DSAT "
    group_label: "CX measures"
    value_format: "0.00\%"
    sql: ${count_deel_csat_score_4_or_5}/ nullif(${count_deel_cs_csat_responses}, 0) * 100 ;;
    drill_fields: [score_detail*]
  }

  dimension: is_deel_csat_score_1_or_2 {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: ${deel_cs_csat_score} in ('1','2');;
    drill_fields: [score_detail*]
  }

  measure: count_deel_csat_score_1_or_2  {
    group_label: "CX measures"
    label: "Count Distinct Deel Csat 1 or 2"
    type: count_distinct
    filters: {
      field: is_deel_csat_score_1_or_2
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [score_detail*]
  }

  measure: pct_negative_deel_csat_score {
    type: number
    label: "% Negative DSAT "
    group_label: "CX measures"
    value_format: "0.00\%"
    sql: ${count_deel_csat_score_1_or_2}/ nullif(${count_deel_cs_csat_responses}, 0) * 100 ;;
    drill_fields: [score_detail*]
  }

  dimension: is_dts_difficult {
    group_label: "CX DTS measures"
    type: yesno
    hidden: yes
    sql: ${custom_how_easy_difficult_was_this_to_handle} in ('4 - difficult', '5 - very difficult');;
    drill_fields: [dts_detail*]
  }

  measure: count_dts_score_4_or_5  {
    group_label: "CX DTS measures"
    label: "Count Difficult (4&5)"
    type: count_distinct
    filters: {
      field: is_dts_difficult
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [dts_detail*]
  }

  measure: count_dts_responses {
    type: count_distinct
    group_label: "CX DTS measures"
    sql: case
            when ${custom_how_easy_difficult_was_this_to_handle} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
  }

  measure: pct_dts_difficult {
    group_label: "CX DTS measures"
    label: "% DTS Difficult (4&5)"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_dts_score_4_or_5}/nullif(${count_dts_responses},0) * 100 ;;
    drill_fields: [dts_detail*]
  }

  measure: count_screen_shared  {
    group_label: "CX DTS measures"
    label: "Count Screenshared"
    type: count_distinct
    filters: {
      field: custom_was_screen_sharing_used
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [dts_detail*]
  }

  measure: count_screenshared_responses {
    type: count_distinct
    group_label: "CX DTS measures"
    sql: case
            when ${custom_was_screen_sharing_used} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
  }

  measure: pct_screenshared {
    group_label: "CX DTS measures"
    label: "% Screenshared"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_screen_shared}/nullif(${count_screenshared_responses},0) * 100 ;;
    drill_fields: [dts_detail*]
  }

  measure: count_is_there_relevant_opendeel_article_responses {
    type: count_distinct
    group_label: "CX DTS measures"
    sql: case
            when ${custom_is_there_a_relevant_open_deel_article} is not null then ${id}
         end ;;
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
    drill_fields: [dts_detail*]
  }

  dimension: is_chats_breach_higher_1m {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_responded_to} = true then ((${seconds_between_first_assigment_and_first_response})/60) end)>1 then true else false end;;
  }

  measure: count_chats_breach_higher_1m {
    type: count_distinct
    label: "Count Breach Speed of Answer in Chats (More than 1m) "
    group_label: "CX Breach measures"
    value_format: "0"
    filters: [is_chats_breach_higher_1m: "Yes"]
    sql:case when ${is_chats_breach_higher_1m} = 'Yes' then ${id} end;;
    drill_fields: [response_detail2*]
  }


  measure: pct_breach_higher_1m {
    type: number
    label: "% Breach Speed of Answer in Chats (More than 1m) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql:
    coalesce(sum(case when(case when ${is_responded_to} = true then ((${seconds_between_first_assigment_and_first_response})/60) end)>1 then 1 end)/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
  }

  dimension: is_email_breach_higher_8hs {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_responded_to} = true then ((${seconds_between_first_assigment_and_first_response})/60) end)>480 then true else false end;;
  }

  measure: count_email_breach_higher_8hs {
    type: count_distinct
    label: "Count Breach Speed of Answer in Email (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0"
    filters: [is_email_breach_higher_8hs: "Yes"]
    sql:case when ${is_email_breach_higher_8hs} = 'Yes' then ${id} end;;
    drill_fields: [response_detail2*]
  }

  measure: pct_breach_higher_8hsm {
    type: number
    label: "% Breach Speed of Answer in Emails (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql:
    coalesce(sum(case when(case when ${is_responded_to} = true then ((${seconds_between_first_assigment_and_first_response})/60) end)>480 then 1 end)/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
  }

  dimension: is_chats_frt_breach_higher_2m {
    group_label: "CX measures"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_responded_to} = true then ((${seconds_to_first_response})/60) end)>2 then true else false end;;
  }

  measure: count_chats_breach_higher_2m {
    type: count_distinct
    label: "Count Breach FRT in Chats (More than 2m) "
    group_label: "CX Breach measures"
    value_format: "0"
    filters: [is_chats_frt_breach_higher_2m: "Yes"]
    sql:case when ${is_chats_frt_breach_higher_2m} = 'Yes' then ${id} end;;
    drill_fields: [response_detail2*]
  }


  measure: pct_breach_higher_2m {
    type: number
    label: "% Breach FRT in Chats (More than 2m) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql:
    coalesce(sum(case when(case when ${is_responded_to} = true then ((${seconds_to_first_response})/60) end)>2 then 1 end)/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
  }

  dimension: is_email_frt_breach_higher_8hs {
    group_label: "CX measures"
    type: yesno
    #hidden: yes
    sql: case when(case when ${is_responded_to} = true then ((${seconds_to_first_response})/60) end)>480 then true else false end;;
  }

  measure: count_email_frt_breach_higher_8hs {
    type: sum
    label: "Count Breach FRT in Email (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0"
    filters: [is_email_frt_breach_higher_8hs: "Yes"]
    sql:case when ${is_email_frt_breach_higher_8hs} = 'Yes' then 1 end;;
    drill_fields: [response_detail2*]
  }

  measure: pct_breach_frt_higher_8hs {
    type: number
    label: "% Breach FRT in Emails (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql:
    coalesce(sum(case when(case when ${is_responded_to} = true then ((${seconds_to_first_response})/60) end)>480 then 1 end)/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail2*]
  }

  dimension: is_frt_higher_24hs {
    group_label: "CX SOP Breach measures"
    label: "Is FRT More than 24hs"
    type: yesno
    hidden: yes
    sql: case when(case when ${is_responded_to} = true then ((${seconds_to_first_response})/60) end)>1440 and (${minutes_to_first_status_update})>1440 then true else false end;;
  }

  measure: count_frt_breach_higher_24hs {
    type: count_distinct
    label: "Count Breach FRT (More than 24hs) "
    group_label: "CX SOP Breach measures"
    value_format: "0"
    filters: [is_frt_higher_24hs: "Yes"]
    sql:case when ${is_frt_higher_24hs} = 'Yes' then ${id} end;;
    drill_fields: [response_detail4*]
  }


  measure: pct_frt_breach_higher_24hs {
    type: number
    label: "% Breach FRT (More than 24hs) "
    group_label: "CX SOP Breach measures"
    value_format: "0.00\%"
    sql:
    coalesce(sum(case when(case when ${is_responded_to} = true then ((${seconds_to_first_response})/60) end)>1440 and (${minutes_to_first_status_update})>1440 then 1 end)/nullif(${count_distinct_tickets},0),0) * 100;;
    drill_fields: [response_detail4*]
  }



  measure: count_distinct_dates {
    label: "Count Distinct Dates"
    type: count_distinct
    sql: ${created_date} ;;
    drill_fields: [ticket_link, created_date ]
  }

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
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_to_first_solve} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from first response from EX to ticket being solved for the first time."
  }

  measure: ex_median_hours_to_first_solve {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_to_first_solve}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from first response from EX to ticket being solved for the first time."
  }

  measure: ex_median_hours_to_solve {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_to_solve}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from first response from EX to ticket being solved."
  }

  measure: ex_avg_hours_from_created_to_now {
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_from_created_or_escalated_to_now} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from ticket being created for EX to now."
  }

  measure: ex_median_hours_from_created_to_now {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_from_created_or_escalated_to_now}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from ticket being created for EX to now."
  }

  measure: ex_avg_hours_from_last_update_to_now {
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_from_last_update_to_now} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from last update to now."
  }

  measure: ex_avg_hours_from_last_comment_to_now {
    group_label: "HRX measures"
    type: average
    sql: ${ex_hours_from_last_comment_to_now} ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "AVG Time in hours from last comment to now."
  }

  measure: ex_avg_days_from_last_comment_or_update_to_now {
    group_label: "HRX measures"
    type: average
    sql: ${ex_days_from_last_comment_or_update_to_now} ;;
    value_format_name: duration_days
    drill_fields: [response_detail*]
    description: "AVG Time in hours from last comment or update to now."
  }

  measure: ex_median_hours_from_last_update_to_now {
    group_label: "HRX measures"
    type: number
    sql: median(${ex_hours_from_last_update_to_now}) ;;
    value_format_name: duration_hours
    drill_fields: [response_detail*]
    description: "Median Time in hours from last update to now."
  }

  measure: ex_count_distinct_one_touch_solved {
    group_label: "HRX measures"
    label: "Count Distinct one touch solved"
    type: count_distinct
    filters: {
      field: ex_is_one_touch_solved
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets solved after only one response from EX specialist."
  }

  measure: ex_pct_one_touch_solved {
    group_label: "HRX measures"
    label: "% one touch solved"
    type: number
    sql: 1.00 * ${ex_count_distinct_one_touch_solved}/nullif(${count_solved_tickets},0) ;;
    drill_fields: [ticket_detail*]
    description: "Percentage of tickets solved after only one response from EX specialist."
  }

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
  measure: ex_count_first_response_inside_sla {
    group_label: "HRX measures"
    label: "Count Distinct first response inside SLA"
    type: count_distinct
    filters: {
      field: ex_is_first_response_inside_sla
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [ticket_detail*]
    description: "Count tickets with first EX response inside SLA (24h)."
  }

  measure: ex_count_first_response_outside_sla {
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

  measure: ex_pct_first_response_inside_sla {
    group_label: "HRX measures"
    label: "% first response inside SLA"
    type: number
    sql: 1.00 * ${ex_count_first_response_inside_sla}/nullif(${count},0) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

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
    group_label: "HRX measures"
    label: "Count Distinct first solved inside SLA"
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
    group_label: "HRX measures"
    label: "Count Distinct first solved outside SLA"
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
    group_label: "HRX measures"
    label: "% first solved inside SLA"
    type: number
    sql: 1.00 * ${ex_count_first_solved_inside_sla}/(coalesce(${ex_count_first_solved_inside_sla}, 0) + coalesce(${ex_count_first_solved_outside_sla},0)) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
  }

  measure: ex_pct_first_solved_outside_sla {
    group_label: "HRX measures"
    label: "% first solved outside SLA"
    type: number
    sql: 1.00 * ${ex_count_first_solved_outside_sla}/(coalesce(${ex_count_first_solved_inside_sla}, 0) + coalesce(${ex_count_first_solved_outside_sla},0)) ;;
    drill_fields: [ticket_detail*]
    value_format_name: percent_1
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



  ########################## Cohort CX EndUser Ager - LifeCycle Tickets ###############
  dimension: months_since_user_created{
    type: number
    sql: datediff(month, ${enduser_profile.created_date}, ${created_date})  ;;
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
            ${zd_chatloads_per_active.overall_contractors_active}
          {% elsif cohort_value_type._parameter_value == 'clients' %}
            ${zd_chatloads_per_active.overall_clients_active}
          {% elsif cohort_value_type._parameter_value == 'eor_contracts' %}
            ${zd_chatloads_per_active.overall_eor_contracts}
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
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



  #######################


  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      id,
      forum_topics.name,
      forum_topics.id,
      brands.name,
      brands.id,
      groups.name,
      groups.id,
      organizations.name,
      organizations.id,
      tickets_comment.count,
      tickets_field_history.count,
      tickets_tag.count,
      tickets_tag_history.count
    ]
  }

  set: ticket_detail {
    fields: [ticket_link, created_date, status, via_channel, requester.name, subject, assignee.name, groups.name ]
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
      number_of_comments,
      hours_since_last_agent_comment,
      hours_since_last_requestor_comment,
      time_from_created_to_now_hours,
      time_from_created_to_now_business_hours
    ]
  }

  set: ticket_escalated_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, subject, assignee.name, groups.name, was_incorrectly_escalated, escalator_name  ]
  }

  set: cs_aggregates {
    fields: [first_cs_group, count_csm_emails, count_csm_internal, count_csm_client, count_csm_owned, count_csm_partner, count_csm_to_norah, rate_csm_to_norah, count_csm_norah_to_ex, count_csm_to_other
    ]
  }

  set: score_detail {
    fields: [ticket_link , created_date, status, csat_source, cohere_channel, via_channel, subject, agent_owning_csat, agent_csat_score, csat_reason, agent_csat_followup, csat_other_feedback, csat_resolved_question_answer, csat_reconnect_question_answer ]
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
      minutes_seconds_to_first_assigment,
      minutes_seconds_between_first_assigment_and_first_response,
      minutes_seconds_to_first_response,
      hours_minutes_seconds_to_solve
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
      minutes_seconds_to_first_response,
      hours_minutes_seconds_to_solve,
      is_chats_frt_breach_higher_2m,
      is_email_frt_breach_higher_8hs
    ]
  }

  set: response_detail3 {
    fields: [
      ticket_link,
      via_channel,
      minutes_seconds_to_first_assigment,
      minutes_seconds_between_first_assigment_and_first_response,
      minutes_seconds_to_first_response,
      hours_minutes_seconds_to_solve,
      minutes_to_solve,
      tickets_history_fact.total_number_of_distinct_assignees

    ]
  }

  set: response_detail4 {
    fields: [
      ticket_link,
      via_channel,
      minutes_seconds_to_first_response,
      hours_to_first_status_update,

    ]
  }

  measure: sort_by_p90 {
    drill_fields: [response_detail3*, minutes_to_solve]
    hidden:yes
    sql: 1=1 ;;
  }


  set: norah_response_detail {
    fields: [
      ticket_link,
      created_date,
      status,
      via_channel,
      requester.name,
      subject,
      assignee.name,
      groups.name,
      norah_minutes_seconds_to_first_assigment,
      norah_minutes_seconds_between_first_assigment_and_first_response,
      norah_minutes_seconds_to_first_response,
      norah_hours_minutes_seconds_to_solve
    ]
  }

  set: csm_response_detail {
    fields: [
      ticket_link,
      created_date,
      status,
      via_channel,
      requester.name,
      subject,
      assignee.name,
      groups.name,
      csm_minutes_seconds_to_first_response
    ]
  }

  set: dts_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, agent_filling_ticket_name, custom_was_screen_sharing_used, custom_how_easy_difficult_was_this_to_handle, custom_is_there_a_relevant_open_deel_article, custom_link_to_open_deel_article_used, custom_agent_feedback]
  }

  set: hygiene_detail {
    fields: [ticket_link , created_date, status, via_channel, agent_assigned_atm_incident_raised, team_assigned_atm_incident_raised, pod_agent_assigned_atm_incident_raised, incident_type, reason_for_incident_and_action, incident_comment, tag_l1_incident_at_time , tag_l1_incident_reviewed_at_time, avg_minutes_incident_to_review]
  }

  set: breached_at_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, subject, assignee.name, groups.name, first_reply_time_breached_at_time, resolution_time_breached_at_time, requester_wait_time_breached_at_time ]
  }

  set: sla_resolution_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_responses_resolution_sla, count_responses_resolution_sla_breached, pct_resolution_sla_responses_breached ]
  }

  set: sla_requester_wait_time_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_responses_requester_wait_time_sla, count_responses_requester_wait_time_sla_breached, pct_requester_wait_time_sla_responses_breached ]
  }

  set: sla_first_reply_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_responses_first_reply_sla, count_responses_first_reply_sla_breached, pct_first_reply_sla_responses_breached ]
  }

  set: sla_next_reply_detail {
    fields: [ticket_link , created_date, status, via_channel, requester.name, count_responses_next_reply_sla, count_responses_next_reply_sla_breached, pct_next_reply_sla_responses_breached ]
  }


  set: tickets_view_pure_set {
    fields: [created_date, created_month, priority, last_chat_load_root_cause, custom_root_cause_support, custom_root_cause_employee_experience, core_ops_program, ticket_escalated_from, escalated_side_ticket_id, is_resolution_sla_breached, is_requester_wait_time_sla_breached, is_first_reply_sla_breached,
      is_resolution_or_frt_breached, is_next_reply_sla_breached, average_minutes_first_reply_time, average_minutes_next_reply_time, resolution_time_breached_at_raw, requester_wait_time_breached_at_raw, root_cause_team, domain, domain_product_team, custom_employee_country, standardised_custom_employee_country, days_since_updated,
      group_id, last_updated_raw, organization_id, priority_raw, priority_rank, recipient, status, subject, submitter_name, ticket_form_id, ticket_link, type, updated_raw, via_channel, via_channel_category, first_group_ever, second_group_ever, last_group_ever, form_name, request_type,
      last_agent_comment_created_at_raw, last_requestor_comment_created_at_raw, hours_since_last_agent_comment, last_employee_experience_comment_created_at_raw, last_payroll_comment_created_at_raw, last_customer_support_comment_created_at_raw, last_ex_or_payroll_comment_created_at_raw, number_of_comments, number_of_ex_comments, times_reopened, times_l2_escalated,
      is_hold, is_pending, is_new, is_open, is_closed , is_deleted, deel_advance_decision, poa_decision, eor_quote_decision, is_deel_advance_approved, is_poa_approved, is_eor_quote_approved, is_isaac, is_layla, is_platform, pod_name, is_long_hold_exit, is_fastlane_approved, is_fastlane_declined, is_sent_to_fastlane, product_area, has_tag_client_churn_risk, has_tag_csm_to_call_client_or_request_to_call_client, has_tag_upset_client, has_tag_reviews_no_response_from_user, has_tag_dsat_no_involvement, has_tag_admin_reduced_trust, has_tag_dsat_remediation, has_tag_country_l2_escalated, has_poa_tag, has_advance_tag, has_eor_quote_tag, has_eor_amendment_tag, has_eor_quote_or_amendment_tag, has_tags_to_exclude_for_cx, first_escalated_raw, is_jira_active, custom_issue_type, manual_kyc_root_cause, country, escalator_name, escalator_team_lead, escalator_pod, what_is_your_request_or_inquiry_related_to_, why_did_the_user_reach_out, zd_profile_type, admin_tag, tags, agent_who_first_solved, first_ever_assignee_name, first_assignee_support_team_lead, first_assignee_pod_affiliation,
      first_assignee_age, count_incorrectly_escalated, has_tags_user_non_responsive, has_tags_escalated_from_support, has_tags_deescalated_to_support, has_tags_l2_misescalated, has_tags_l2_confirmed, has_tags_frt_is_breached, incorrect_level_raise_reason, was_incorrectly_escalated, has_incorrect_level_raise_reason,
      count, count_percent, count_and_percentage_hovering, count_distinct_tickets, is_escalated_by_cx

    ]
  }


  # Customize: Configure your ticket priority settings
  dimension: priority{
    type: string
    sql: case when LOWER(${priority_raw}) = 'low' then '2 - Low'
          when LOWER(${priority_raw}) = 'normal' then '3 - Normal'
          when LOWER(${priority_raw}) = 'high' then '4 - High'
          when LOWER(${priority_raw}) = 'urgent' then '5 - Urgent'
          when LOWER(${priority_raw}) is null then '1 - Not Assigned' end ;;
    description: "The urgency with which the ticket should be addressed. Possible values: urgent, high, normal, low"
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
  }

  # Customize: Define what makes a ticket solved
  dimension: is_solved {
    type: yesno
    sql: ${status} = 'solved' OR ${status} = 'closed' ;;
  }

  # Customize: Define what makes a ticket created and escalated the same day
  dimension: is_created_escalated_same_day {
    type: yesno
    hidden:  yes
    sql: case when date_trunc(day,${created_date}::date) = date_trunc(day,${first_escalated_date}::date) then true end ;;
  }

  dimension: is_created_escalated_or_solved_same_day {
    type: yesno
    hidden:  yes
    sql: case when ((date_trunc(day,${created_date}::date) = date_trunc(day,${first_escalated_date}::date)) or date_trunc(day,${created_date}::date) = date_trunc(day,${tickets_history_fact.first_solved_date}::date)) then true end ;;
  }

  # Customize: Define your subject category buckets
  dimension: subject_category {
    sql: CASE
        WHEN ${subject} LIKE 'Chat%' THEN 'Chat'
        WHEN ${subject} LIKE 'Offline message%' THEN 'Offline Message'
        WHEN ${subject} LIKE 'Phone%' THEN 'Phone Call'
        ELSE 'Other'
        END
         ;;
  }

  dimension: sample_trigger {
    sql: random()
      ;;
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

}
