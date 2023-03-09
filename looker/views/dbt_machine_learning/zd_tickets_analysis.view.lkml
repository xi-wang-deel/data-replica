view: zd_tickets_analysis {
  sql_table_name: "DBT_MACHINE_LEARNING"."ZD_TICKETS_ANALYSIS"
    ;;

  dimension: assignee_id {
    type: number
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }

  dimension: chats_actor_type {
    type: string
    sql: ${TABLE}."CHATS_ACTOR_TYPE" ;;
  }

  dimension: chats_created_at {
    type: string
    sql: ${TABLE}."CHATS_CREATED_AT" ;;
  }

  dimension: chats_text {
    type: string
    sql: ${TABLE}."CHATS_TEXT" ;;
  }

  dimension: comments_actor_type {
    type: string
    sql: ${TABLE}."COMMENTS_ACTOR_TYPE" ;;
  }

  dimension: comments_created_at {
    type: string
    sql: ${TABLE}."COMMENTS_CREATED_AT" ;;
  }

  dimension: comments_text {
    type: string
    sql: ${TABLE}."COMMENTS_TEXT" ;;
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

  dimension: custom_country {
    type: string
    sql: ${TABLE}."CUSTOM_COUNTRY" ;;
  }

  dimension: custom_domain {
    type: string
    sql: ${TABLE}."CUSTOM_DOMAIN" ;;
  }

  dimension: custom_employee_country {
    type: string
    sql: ${TABLE}."CUSTOM_EMPLOYEE_COUNTRY" ;;
  }

  dimension: custom_role {
    type: string
    sql: ${TABLE}."CUSTOM_ROLE" ;;
  }

  dimension: custom_root_cause_employee_experience_ {
    type: string
    sql: ${TABLE}."CUSTOM_ROOT_CAUSE_EMPLOYEE_EXPERIENCE_" ;;
  }

  dimension: days_requester_exists {
    type: number
    sql: ${TABLE}."DAYS_REQUESTER_EXISTS" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: device_is_mobile {
    type: yesno
    sql: ${TABLE}."DEVICE_IS_MOBILE" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: escalated_from {
    type: string
    sql: ${TABLE}."ESCALATED_FROM" ;;
    html: <b>{{ value }}</b> ;;
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  dimension: escalated_to {
    type: string
    sql: ${TABLE}."ESCALATED_TO" ;;
    html: <b>{{ value }}</b> ;;
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  dimension: extract {
    type: string
    sql: ${TABLE}."EXTRACT" ;;
  }

  dimension: has_incidents {
    type: yesno
    sql: ${TABLE}."HAS_INCIDENTS" ;;
  }

  dimension: keywords {
    type: string
    sql: ${TABLE}."KEYWORDS" ;;
  }

  dimension: last_review_age_hours {
    type: number
    sql: ${TABLE}."LAST_REVIEW_AGE_HOURS" ;;
  }

  dimension: last_review_replay {
    type: string
    sql: ${TABLE}."LAST_REVIEW_REPLAY" ;;
    link: {
      label: "View in OpenReplay"
      url: "https://openreplay.deel.tools/2/session/{{ value }}"
    }
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: past_tickets_count {
    type: number
    sql: ${TABLE}."PAST_TICKETS_COUNT" ;;
  }

  dimension: priority {
    type: string
    sql: ${TABLE}."PRIORITY" ;;
  }

  dimension: problem_statement {
    type: string
    sql: ${TABLE}."PROBLEM_STATEMENT" ;;
  }

  dimension: recipient {
    type: string
    sql: ${TABLE}."RECIPIENT" ;;
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}."REQUESTER_ID" ;;
  }

  dimension: resolution_time_hours {
    type: number
    sql: ${TABLE}."RESOLUTION_TIME_HOURS" ;;
  }

  dimension: root_cause {
    type: string
    sql: ${TABLE}."ROOT_CAUSE" ;;
  }

  dimension: root_cause_depth_1 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_1", '_', ' ') ;;
  }

  dimension: root_cause_depth_2 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_2", '_', ' ') ;;
  }

  dimension: root_cause_depth_3 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_3", '_', ' ') ;;
  }

  dimension: root_cause_depth_4 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_4", '_', ' ') ;;
  }

  dimension: root_cause_team {
    type: string
    sql: ${TABLE}."ROOT_CAUSE_TEAM" ;;
  }

  dimension_group: saved {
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
    sql: ${TABLE}."SAVED_AT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: subject {
    type: string
    sql: ${TABLE}."SUBJECT" ;;
  }

  dimension: submitter_country {
    type: string
    sql: ${TABLE}."SUBMITTER_COUNTRY" ;;
  }

  dimension_group: submitter_created {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SUBMITTER_CREATED_AT" ;;
  }

  dimension: submitter_device {
    type: string
    sql: ${TABLE}."SUBMITTER_DEVICE" ;;
  }

  dimension: submitter_email {
    type: string
    sql: ${TABLE}."SUBMITTER_EMAIL" ;;
    link: {
      label: "Explore user"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.user_details*&f[zd_tickets_analysis.submitter_email]={{ value }}&sorts=zd_tickets_analysis.created_time"
    }
  }

  dimension: submitter_profile_id {
    type: number
    sql: ${TABLE}."SUBMITTER_PROFILE_ID" ;;
  }

  dimension: submitter_profile_type {
    type: string
    sql: ${TABLE}."SUBMITTER_PROFILE_TYPE" ;;
  }

  dimension: submitter_role {
    type: string
    sql: ${TABLE}."SUBMITTER_ROLE" ;;
  }

  dimension: ticket_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."TICKET_ID" ;;
    html: <b>{{ value }}</b> ;;
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
    link: {
      label: "Open in Zendesk"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
    }
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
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

  dimension: via_channel {
    type: string
    sql: case when ${TABLE}."VIA_CHANNEL" = 'native_messaging' then 'Messaging'
              when ${TABLE}."VIA_CHANNEL" = 'side_conversation' then 'Side conversation'
              when ${TABLE}."VIA_CHANNEL" = 'email' then 'Email'
              when ${TABLE}."VIA_CHANNEL" = 'voice' then 'Voice'
              when ${TABLE}."VIA_CHANNEL" = 'api' then 'API'
              else ${TABLE}."VIA_CHANNEL" end;;
  }

  # Additional fields for filtering

  dimension: has_problem_statement {
    label: "Has valid problem statement"
    type: yesno
    sql: ${TABLE}."PROBLEM_STATEMENT" is not null;;
  }

  dimension: has_user {
    label: "Has identified user"
    type: yesno
    sql: ${TABLE}."SUBMITTER_PROFILE_ID" is not null;;
  }

  dimension: is_escalated {
    type: yesno
    sql: ${TABLE}."ESCALATED_TO" is not null;;
  }

  dimension: is_escalation {
    type: yesno
    sql: ${TABLE}."ESCALATED_FROM" is not null;;
    }

  # Measures

  measure: count {
    label: "Count values"
    type: count
    drill_fields: []
  }

  measure: count_text {
    label: "Count values with drilldown on text"
    type: count
    filters: [has_problem_statement: "yes"]
    drill_fields: [ticket_full_details*]
  }

  measure: count_distinct_requesters {
    label: "Count distinct requesters"
    type: count_distinct
    sql: ${requester_id} ;;
    drill_fields: []
  }

  measure: count_keywords {
    label: "Count keywords"
    type: count
    filters: [has_problem_statement: "yes"]
    drill_fields: [ticket_full_details*]
  }

  measure: latest_update {
    label: "Latest update"
    type: date
    sql: max(${saved_date}) over (partition by null) ;;
  }

  # Drilling

  # Simplified ticket info
  set: ticket_basic_details {
    fields: [ticket_id, created_at_raw, status, resolution_time_hours, via_channel]
  }

  # Expanded ticket info
  set: ticket_full_details {
    fields: [ticket_id, created_at_raw, status, resolution_time_hours, via_channel, domain,
             root_cause_depth_1, root_cause_depth_2, root_cause_depth_3, root_cause_depth_4,
             escalated_from, escalated_to,
             submitter_email, submitter_profile_type, submitter_country,
             subject, keywords, extract, problem_statement, description]
  }

  # Expanded user info
  set: user_details {
    fields: [ticket_id, created_at_raw, via_channel, domain, subject, keywords, extract,
             submitter_email, submitter_profile_type, submitter_role, submitter_country,
             device_is_mobile, submitter_created_date, days_requester_exists, past_tickets_count]
  }

}
