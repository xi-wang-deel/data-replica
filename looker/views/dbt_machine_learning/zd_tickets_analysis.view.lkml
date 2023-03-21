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
    description: "Time at which the ticket was created"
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
    description: "How many days the user has been existing when opening the ticket"
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
    description: "Description of the ticket"
  }

  dimension: device_is_mobile {
    type: yesno
    sql: ${TABLE}."DEVICE_IS_MOBILE" ;;
    description: "True if the user uses a mobile device, false if they use a laptop"
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
    description: "Product domain"
  }

  dimension: extract {
    type: string
    sql: ${TABLE}."EXTRACT" ;;
    description: "Extract from Problem Statement summarizing it in a sentence"
  }

  dimension: has_incidents {
    type: yesno
    sql: ${TABLE}."HAS_INCIDENTS" ;;
  }

  dimension: keywords {
    type: string
    sql: ${TABLE}."KEYWORDS" ;;
    description: "Top keywords extracted from the problem statement"
  }

  dimension: keyword_pair {
    type: string
    sql: ${TABLE}."KEYWORD_PAIR" ;;
    description: "Most relevant pair of keywords"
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
    description: "Number of tickets the user has already created when opening this one"
  }

  dimension: priority {
    type: string
    sql: ${TABLE}."PRIORITY" ;;
  }

  dimension: problem_statement {
    type: string
    sql: ${TABLE}."PROBLEM_STATEMENT" ;;
    description: "Extract from ticket chats and comments best summarizing the user problem"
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
    description: "Time needed to solve the ticket"
  }

  dimension: root_cause {
    type: string
    sql: replace(replace(${TABLE}."ROOT_CAUSE", '__', ' > '), '_', ' ') ;;
    description: "Ticket root cause"
    link: {
      label: "Explore root cause"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.root_cause]={{ value }}"
    }
  }

  dimension: root_cause_domain {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_1", '_', ' ') ;;
    description: "Root cause product domain"
    link: {
      label: "Explore root cause"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.root_cause_domain]={{ value }}"
    }
  }

  dimension: root_cause_depth_1 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_2", '_', ' ') ;;
    description: "First (most general) level of root cause within a product domain"
    link: {
      label: "Explore root cause"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.root_cause_depth_1]={{ value }}"
    }
  }

  dimension: root_cause_depth_2 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_3", '_', ' ') ;;
    description: "Second level root cause within a product domain"
    link: {
      label: "Explore root cause"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.root_cause_depth_2]={{ value }}"
    }
  }

  dimension: root_cause_depth_3 {
    type: string
    sql: replace(${TABLE}."ROOT_CAUSE_DEPTH_4", '_', ' ') ;;
    description: "Third (and last) level root cause within a product domain"
    link: {
      label: "Explore root cause"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.root_cause_depth_3]={{ value }}"
    }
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
    description: "When this ticket was processed to extract keywords"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Ticket status (open, close, on hold, etc.)"
  }

  dimension: subject {
    type: string
    sql: ${TABLE}."SUBJECT" ;;
    description: "Ticket subject field"
  }

  dimension: submitter_country {
    type: string
    sql: ${TABLE}."SUBMITTER_COUNTRY" ;;
    description: "Country of the user who opened the ticket"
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
    description: "Date at which the user who opened the ticket was created"
  }

  dimension: submitter_device {
    type: string
    sql: ${TABLE}."SUBMITTER_DEVICE" ;;
  }

  dimension: submitter_email {
    type: string
    sql: ${TABLE}."SUBMITTER_EMAIL" ;;
    description: "Email address of the user who opened the ticket"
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
    description: "Profile type of the user who opened the ticket"
    }

  dimension: submitter_role {
    type: string
    sql: ${TABLE}."SUBMITTER_ROLE" ;;
    description: "Role of the user who opened the ticket"
  }

  dimension: ticket_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."TICKET_ID" ;;
    html: <b>{{ value }}</b> ;;
    description: "ID of the ticket, used both internally and in Zendesk"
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
    description: "Channel through which ticket was opened"
  }

  ### Connected tickets

  dimension: escalated_from {
    type: string
    sql: ${TABLE}."ESCALATED_FROM" ;;
    html: <b>{{ value }}</b> ;;
    description: "Ticket from which this one was escalated"
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  dimension: side_ticket {
    type: string
    sql: ${TABLE}."SIDE_TICKET" ;;
    html: <b>{{ value }}</b> ;;
    description: "Linkage between original ticket and followup ticket (one way or the other)"
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  dimension: side_conversation_to {
    type: string
    sql: ${TABLE}."SIDE_CONVERSATION_TO" ;;
    html: <b>{{ value }}</b> ;;
    description: "Side conversation associated to this ticket"
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  dimension: side_conversation_from {
    type: string
    sql: ${TABLE}."SIDE_CONVERSATION_FROM" ;;
    html: <b>{{ value }}</b> ;;
    description: "Ticket associated to this side conversation"
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  dimension: side_conversation {
    type: string
    sql: ${TABLE}."SIDE_CONVERSATION" ;;
    html: <b>{{ value }}</b> ;;
    description: "Linkage between ticket and side conversation (one way or the other)"
    link: {
      label: "Explore ticket"
      url: "/explore/machine_learning/zd_tickets_analysis?fields=zd_tickets_analysis.ticket_full_details*&f[zd_tickets_analysis.ticket_id]={{ value }}"
    }
  }

  # Additional fields for filtering

  dimension: bucketized_days_user_exists {
    type: string
    case: {
      when: {
        sql: ${days_requester_exists} <= 30;;
        label: "Less than 1 month"
      }
      when: {
        sql: ${days_requester_exists} => 30 AND ${days_requester_exists} <= 90;;
        label: "1 month to 3 months"
      }
      when: {
        sql: ${days_requester_exists} => 90 AND ${days_requester_exists} <= 365;;
        label: "3 months to 1 year"
      }
      when: {
        sql: ${days_requester_exists} >= 365;;
        label: "More than 1 year"
      }
      else:"Unknown"
    }
    description: "Bucketized user days of existence"
  }

  dimension: has_problem_statement {
    label: "Has valid problem statement"
    type: yesno
    sql: ${TABLE}."PROBLEM_STATEMENT" is not null;;
  }

  dimension: has_user {
    label: "Has identified user"
    type: yesno
    sql: ${TABLE}."SUBMITTER_PROFILE_ID" is not null;;
    description: "True if the sumbmitter could be linked to a user"
  }

  dimension: side_or_escalation {
    type: yesno
    sql: ${TABLE}."ESCALATED_FROM" is not null or ${TABLE}."SIDE_CONVERSATION_FROM" is not null;;
    description: "True only if the ticket isn't a followup or a side conversation"
  }

  # Measures

  measure: count {
    label: "Count values"
    type: count
    drill_fields: []
  }

  measure: count_per_channel {
    label: "Count per channel"
    type: count
    drill_fields: [ticket_full_details*]
  }

  measure: count_period_volume {
    label: "Count period volume"
    type: count
    drill_fields: [ticket_full_details*]
  }

  measure: count_root_cause {
    label: "Count with root cause pivot"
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
             root_cause, side_ticket, side_conversation, submitter_email,
             zd_organizations.organization_name, submitter_profile_type,
             submitter_country, subject, keywords, extract, problem_statement, description]
  }

  # Expanded user info
  set: user_details {
    fields: [ticket_id, created_at_raw, via_channel, domain, subject, keywords, extract,
             submitter_email, zd_organizations.organization_name, submitter_profile_type, submitter_role,
             submitter_country, device_is_mobile, submitter_created_date, days_requester_exists,
             past_tickets_count]
  }

}
