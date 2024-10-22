#view: chatbot_deflection {
#  sql_table_name:
#    -- if dev -- dev_analytics.ops.heap_cohere_deel__chatbot_deflection
#    -- if prod -- analytics.ops.heap_cohere_deel__chatbot_deflection
#    ;;
#
#  dimension: session_id {
#    primary_key: yes
#    type: string
#    sql: ${TABLE}._session_id ;;
#  }
#
#  dimension: cohere_session_id {
#    type: string
#    sql: ${TABLE}._session_id  ;;
#    html: <a href="http://app.cohere.io/chats/{{ value }}" target="_blank"><img src="https://t1.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://www.cohere.ai" height=16 width=16> {{ value }}</a> ;;
#    label: "Cohere Session ID"
#  }
#
#  dimension: zendesk_ticket_id {
#    type: number
#    hidden: yes
#    sql: ${TABLE}.zendesk_ticket_id ;;
#  }
#
#  dimension: zendesk_ticket_link {
#    hidden: no
#    type: string
#    sql: ${TABLE}.zendesk_ticket_id ;;
#    html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
#    link: {
#      label: "Zendesk Ticket"
#      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
#      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
#    }
#  }
#
#  dimension_group: created {
#    type: time
#    datatype: timestamp
#    timeframes: [
#      raw,
#      hour_of_day,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.created_at ;;
#  }
#
#  dimension: enduser_profile_type {
#    type: string
#    sql: ${TABLE}.enduser_profile_type ;;
#  }
#
#  dimension: workflow_name {
#    label: "Last Workflow Name"
#    type: string
#    sql: ${TABLE}.last_workflow_name ;;
#  }
#
#  dimension: root_cause {
#    label: "Root Cause Combined (Workflow + ZD)"
#    type: string
#    sql: ${TABLE}.root_cause_merged ;;
#  }
#
#  dimension: last_root_cause_in_workflow {
#    label: "Last Workflow Root Cause"
#    type: string
#    sql: ${TABLE}.last_root_cause_in_workflow ;;
#  }
#
#  dimension: zd_ticket_root_cause {
#    label: "ZD Ticket Root Cause"
#    type: string
#    sql: ${TABLE}.zd_ticket_root_cause ;;
#  }
#
#  dimension: agent_email {
#    type: string
#    sql: ${TABLE}.agent_email ;;
#  }
#
#  dimension: agent_pod {
#    type: string
#    sql: ${TABLE}.agent_pod ;;
#  }
#
#  dimension: enduser_email {
#    type: string
#    sql: ${TABLE}.user_email ;;
#  }
#
#  dimension: domain {
#    type: string
#    sql: ${TABLE}.domain ;;
#  }
#
#  dimension: is_deflected {
#    label: "Is Self-Served? (Cohere Logic)"
#    type: yesno
#    sql: ${TABLE}.is_deflected ;;
#  }
#
#  dimension: is_session_included {
#    hidden:yes
#    type: yesno
#    sql: ${TABLE}.is_session_included ;;
#    description: "Filter to exclude session not considered in Cohere's Logic"
#  }
#
#  dimension: session_category_status {
#    type: string
#    sql: ${TABLE}.session_category ;;
#    description: "Custom Deel Category where the session falls in"
#  }
#
#  dimension: is_self_served {
#    label: "Is Self-Served? (Deel Logic)"
#    group_label: "Deel Custom"
#    type: yesno
#    sql: ${session_category_status} = 'Self-Served' ;;
#    description: "Sessions deflected where lastWorkflowName contains '__' OR lastWorkflowName = ('Positive review', 'SVB', 'Visit help center')"
#  }
#
#  dimension: is_neglected {
#    group_label: "Deel Custom"
#    type: yesno
#    sql: ${session_category_status} = 'Neglected';;
#    description: "Sessions where the chat is abandoned at the point of being shown a drop down selection - lastWorkflowname = workflow without '__' in the name and not in ('Greeting', 'Salutations', 'KB Lookup', 'Need detail', 'Unknown Question', 'Contact Agent', 'Phone Support', 'Positive review', 'SVB', 'Visit help center', 'Negative review', 'Empty', 'CSAT Test (CX)')"
#  }
#
#  dimension: is_not_started {
#    group_label: "Deel Custom"
#    type: yesno
#    sql: ${session_category_status} = 'Not Started' ;;
#    description: "Sessions where the chat is abandoned and lastWorkflowname is in ('Greetings', 'Salutations')"
#  }
#
#  dimension: is_unmatched {
#    group_label: "Deel Custom"
#    type: yesno
#    sql: ${session_category_status} = 'Unmatched' ;;
#    description: "Sessions where the chatbot fails to recognise or match the query - where lastWorkflowName in ('KB Lookup', 'Need detail', 'Unknown Question') or lastWorkflowName = 'Contact Agent' and root_cause is null"
#  }
#
#  dimension: is_contact_an_agent {
#    group_label: "Deel Custom"
#    type: yesno
#    sql: ${session_category_status} = 'Contact an Agent' ;;
#    description: "Sessions where lastWorkflowName in ('Contact Agent', 'Phone Support') and root_cause is not null or lastWorkflowName = 'Negative review'"
#  }
#
#  ################ MEASURES COHERE Logic ####################
#
#  measure: count_deflected {
#    label: "Count Self-Served Cohere"
#    group_label: "Cohere Logic"
#    type: count_distinct
#    filters: [is_deflected: "Yes", is_session_included: "Yes"]
#    sql: ${session_id};;
#    drill_fields: [detail*]
#    description: "Count chatbot sessions that were self-served (Cohere Logic)"
#  }
#
#  measure: count_not_deflected {
#    label: "Count Not Self-Served Cohere"
#    group_label: "Cohere Logic"
#    type: count_distinct
#    filters: [is_deflected: "No", is_session_included: "Yes"]
#    sql: ${session_id};;
#    drill_fields: [detail*]
#    description: "Count chatbot sessions that ended in an agent interaction (Cohere Logic)"
#  }
#
#  measure: count {
#    label: "Count Sessions (Cohere Logic)"
#    group_label: "Cohere Logic"
#    type: count
#    filters: [is_session_included: "Yes"]
#    drill_fields: [detail*]
#  }
#
#  measure: deflection_rate {
#    label: "Self-Served Rate (Cohere Logic)"
#    group_label: "Cohere Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_deflected} /nullif(${count},0) * 100 ;;
#    drill_fields: [detail*]
#    description: "Chatbot Self-Served / Total Interactions (Cohere Logic)"
#  }
#
################# MEASURES DEEL Logic ###################
#
#  measure: count_deel {
#    label: "Count Sessions (Deel Logic)"
#    group_label: "Deel Logic"
#    type: count
#    drill_fields: [detail_deel*]
#  }
#
#  measure: count_deflected_deel {
#    label: "Count Self-Served Deel"
#    group_label: "Deel Logic"
#    type: count_distinct
#    filters: [is_self_served: "Yes"]
#    sql: ${session_id};;
#    drill_fields: [detail_deel*]
#    description: "Count chatbot interactions that were self served (Deel Logic)"
#  }
#
#  measure: count_not_deflected_deel {
#    label: "Count Not Self-Served Deel"
#    group_label: "Deel Logic"
#    type: count_distinct
#    filters: [is_self_served: "No"]
#    sql: ${session_id};;
#    drill_fields: [detail_deel*]
#    description: "Count chatbot interactions that finished in an agent interaction (Deel Logic)"
#  }
#
#  measure: deflection_rate_deel {
#    label: "Self-Served Rate (Deel Logic)"
#    group_label: "Deel Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_deflected_deel} /nullif(${count_deel},0) * 100 ;;
#    drill_fields: [detail_deel*]
#    description: "Chatbot Self Served Over Total Interactions (Deel Logic)"
#  }
#
#  measure: count_neglected {
#    label: "Count Neglected"
#    group_label: "Deel Logic"
#    type: count
#    filters: [is_neglected: "Yes"]
#    drill_fields: [detail_deel*]
#  }
#
#  measure: neglected_rate {
#    label: "Neglected Rate"
#    group_label: "Deel Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_neglected} /nullif(${count_deel},0) * 100 ;;
#    drill_fields: [detail_deel*]
#    description: "Count lastWorkflowname = workflow without '__' in the name / Total Sessions"
#  }
#
#  measure: count_not_started {
#    label: "Count Not Started"
#    group_label: "Deel Logic"
#    type: count
#    filters: [is_not_started: "Yes"]
#    drill_fields: [detail_deel*]
#  }
#
#  measure: not_started_rate {
#    label: "Not Started Rate"
#    group_label: "Deel Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_not_started} /nullif(${count_deel},0) * 100 ;;
#    drill_fields: [detail_deel*]
#    description: "Count lastWorkflowName in ('Greetings', 'Salutations') / Total Sessions"
#  }
#
#  measure: count_unmatched {
#    label: "Count Unmatched"
#    group_label: "Deel Logic"
#    type: count
#    filters: [is_unmatched: "Yes"]
#    drill_fields: [detail_deel*]
#  }
#
#  measure: unmatched_rate {
#    label: "Unmatched Rate"
#    group_label: "Deel Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_unmatched} /nullif(${count_deel},0) * 100 ;;
#    drill_fields: [detail_deel*]
#    description: "Count lastWorkflowName in ('KB Lookup', 'Need detail', 'Unknown Question') / Total Sessions"
#  }
#
#  measure: count_contact_an_agent {
#    label: "Count Contact an Agent"
#    group_label: "Deel Logic"
#    type: count
#    filters: [is_contact_an_agent: "Yes"]
#    drill_fields: [detail_deel*]
#  }
#
#  measure: contact_an_agent_rate {
#    label: "Contact an Agent Rate"
#    group_label: "Deel Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_contact_an_agent} /nullif(${count_deel},0) * 100 ;;
#    drill_fields: [detail_deel*]
#    description: "Count lastWorkflowName = 'Contact Agent' / Total Sessions"
#  }
#
#  measure: effective_self_served_rate {
#    label: "Effective Self-Served Rate"
#    group_label: "Deel Logic"
#    type: number
#    value_format: "0.00\%"
#    sql: ${count_deflected_deel} /nullif((${count_contact_an_agent}+${count_deflected_deel}),0) * 100 ;;
#    drill_fields: [detail_deel*]
#    description: " Self Served / (Contact an Agent Rate + Self-Served Rate)"
#  }
#
#
#
################# SETS ###################
#
#
#  # ----- Sets of fields for drilling ------
#  set: detail {
#    fields: [
#      cohere_session_id,
#      created_date,
#      enduser_profile_type,
#      enduser_email,
#      workflow_name,
#      root_cause,
#      domain,
#      is_deflected,
#      zendesk_ticket_link
#    ]
#  }
#
#  set: detail_deel {
#    fields: [
#      cohere_session_id,
#      created_date,
#      enduser_profile_type,
#      enduser_email,
#      workflow_name,
#      last_root_cause_in_workflow,
#      domain,
#      is_self_served,
#      session_category_status,
#      zendesk_ticket_link
#    ]
#  }
#
#
#
#  ############ Parameters #####################
#
#  parameter: timeframe_picker {
#    label: "Date Aggregation"
#    type: string
#    allowed_value: { value: "Date" }
#    allowed_value: { value: "Week" }
#    allowed_value: { value: "Month" }
#    allowed_value: { value: "Quarter" }
#    default_value: "Date"
#  }
#
#  dimension: dynamic_timeframe_ticket_created {
#    type: string
#    sql:
#    CASE
#    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date})
#    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_week})
#    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_month})
#    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_quarter})
#    END ;;
#    description: "Dynamic timeframe allowing date agregation in filters - created_at."
#  }
#
#
#}
