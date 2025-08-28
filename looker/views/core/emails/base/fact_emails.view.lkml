view: fact_emails {
  sql_table_name:
    -- if dev -- dev_analytics.platform.fact_emails
    -- if prod -- analytics.platform.fact_emails
    ;;

  dimension: email_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."EMAIL_ID" ;;
    description: "Primary key - the unique identifier for every email"
  }

  dimension: last_organization_id {
    type: number
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
  }

  dimension: last_profile_id {
    type: number
    sql: ${TABLE}."LAST_PROFILE_ID" ;;
  }

  dimension: email_address {
    type: string
    sql: ${TABLE}."EMAIL_ADDRESS" ;;
  }

  dimension: is_test_email {
    type: yesno
    sql: ${TABLE}."IS_TEST_EMAIL" ;;
    description: "Checks if email address is a test email by checking if string contains @deel.wtf"
  }

  dimension: email_source {
    type: string
    sql: ${TABLE}."EMAIL_SOURCE" ;;
  }

  dimension: email_domain {
    type: string
    sql: ${TABLE}."EMAIL_DOMAIN" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: is_transactional {
    type: yesno
    sql: ${TABLE}."IS_TRANSACTIONAL" ;;
  }

  dimension: email_contract_oid {
    type: string
    description: "This field extracts the contrac_oid from emails which contains this data"
    sql: ${TABLE}."EMAIL_CONTRACT_OID" ;;
  }

  dimension: email_organization_name {
    type: string
    description: "This field extracts the organization name from emails which contains this data"
    sql: ${TABLE}."EMAIL_ORGANIZATION_NAME" ;;
  }

  dimension: email_template_description {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_DESCRIPTION" ;;
    description: "Description of the email template."
  }

  dimension: email_template_audience {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_AUDIENCE" ;;
    description: "The target audience of the email template, multiple audiences can be included."
  }

  dimension: email_template_owner_team {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_OWNER_TEAM" ;;
    description: "Owner team of the email template."
  }

  dimension: email_template_delete_reason {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_DELETE_REASON" ;;
    description: "Delete reason of the email template."
  }

  dimension: category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
    description: "Category of the notification, e.g. general, contract updates or payment status."
  }

  dimension: criticality {
    type: string
    sql: ${TABLE}."CRITICALITY" ;;
    description: "Indicates the importance of the email template, can be 'high', 'medium' or 'low'."
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
    description: "The Amplitude event name to be saved when users are expected to complete an action by clicking on a button."
  }

  dimension: is_template_disabled {
    type: yesno
    sql: ${TABLE}."IS_TEMPLATE_DISABLED" ;;
    description: "Flags if the email template is disabled."
  }

  dimension: is_actionable {
    type: yesno
    sql: ${TABLE}."IS_ACTIONABLE" ;;
    description: "Flags if the email template includes a clear call to action, such as 'Sign Contract' or 'Pay Now'."
  }

  dimension: is_mandatory {
    type: yesno
    sql: ${TABLE}."IS_MANDATORY" ;;
    description: "Flags if the email template is mandatory. These are system notifications that users cannot opt out of e.g. 'Reset Password', '2FA'."
  }

  dimension: is_recipient_deel {
    type: yesno
    sql: ${TABLE}."IS_RECIPIENT_DEEL" ;;
    description: "True if the email recipient has a Deel domain."
  }

  dimension: has_sensitive_information {
    type: yesno
    sql: ${TABLE}."HAS_SENSITIVE_INFORMATION" ;;
    description: "Flags if the email tamplate has sensitive information e.g. PII, financial, legal or health information."
  }

  dimension_group: email_bounced {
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
    sql: ${TABLE}."EMAIL_BOUNCED_AT" ;;
  }

  dimension_group: email_clicked {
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
    sql: ${TABLE}."EMAIL_CLICKED_AT" ;;
  }

  dimension_group: email_complaint {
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
    sql: ${TABLE}."EMAIL_COMPLAINT_AT" ;;
  }

  dimension_group: email_delivered {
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
    sql: ${TABLE}."EMAIL_DELIVERED_AT" ;;
  }

  dimension_group: email_opened {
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
    sql: ${TABLE}."EMAIL_OPENED_AT" ;;
  }

  dimension_group: email_rendering_failure {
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
    sql: ${TABLE}."EMAIL_RENDERING_FAILURE_AT" ;;
  }

  dimension_group: email_sent {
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
    sql: ${TABLE}."EMAIL_SENT_AT" ;;
  }

  dimension: email_subject {
    type: string
    sql: ${TABLE}."EMAIL_SUBJECT" ;;
  }

  dimension: email_template_name {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_NAME" ;;
    description: "Name of the template."
  }

  dimension: email_template_subject {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_SUBJECT" ;;
  }

  dimension: has_bounced {
    type: string
    sql: case when ${TABLE}."HAS_BOUNCED" = 'true' then 'Yes'
              when ${TABLE}."HAS_BOUNCED" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_clicked {
    type: string
    sql: case when ${TABLE}."HAS_CLICKED" = 'true' then 'Yes'
              when ${TABLE}."HAS_CLICKED" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_complaint {
    type: string
    sql: case when ${TABLE}."HAS_COMPLAINT" = 'true' then 'Yes'
              when ${TABLE}."HAS_COMPLAINT" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_delivered {
    type: string
    sql: case when ${TABLE}."HAS_DELIVERED" = 'true' then 'Yes'
              when ${TABLE}."HAS_DELIVERED" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_opened {
    type: string
    sql: case when ${TABLE}."HAS_OPENED" = 'true' then 'Yes'
              when ${TABLE}."HAS_OPENED" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_rendered_failure {
    type: string
    sql: case when ${TABLE}."HAS_RENDERED_FAILURE" = 'true' then 'Yes'
              when ${TABLE}."HAS_RENDERED_FAILURE" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_sent {
    type: string
    sql: case when ${TABLE}."HAS_SENT" = 'true' then 'Yes'
              when ${TABLE}."HAS_SENT" = 'false' then 'No' else 'Null' end;;
  }

  dimension: has_action_completed_60_mins {
    type: yesno
    sql: ${TABLE}."HAS_ACTION_COMPLETED_60_MINS" ;;
    description: "True if the user completed the expected action within 60 minutes of receiving the actionable email"
  }

  dimension_group: action_completed {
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
    sql: ${TABLE}."ACTION_COMPLETED_AT" ;;
    description: "Timestamp on which the action was completed"
  }

  dimension: other_recipients {
    type: string
    sql: ${TABLE}."OTHER_RECIPIENTS" ;;
  }

  dimension: is_employee {
    type: string
    sql: case when ${profile_type} is not null and ${TABLE}."IS_EMPLOYEE" = true then 'Yes'
              when ${profile_type} is not null and ${TABLE}."IS_EMPLOYEE" = false then 'No'
              else null
              end;;
  }

### Parameters ###

  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "A parameter used to change the date aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

### Custom Dimensions ###

  dimension: dynamic_timeframe_sent {
    type: string
    description: "A dimension used to change the aggregation of the sent date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${email_sent_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${email_sent_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${email_sent_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${email_sent_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_delivered {
    type: string
    description: "A dimension used to change the aggregation of the delivered date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${email_delivered_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${email_delivered_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${email_delivered_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${email_delivered_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_opened {
    type: string
    description: "A dimension used to change the aggregation of the open date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${email_opened_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${email_opened_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${email_opened_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${email_opened_quarter})
    END ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [email_template_name, email_address, email_id, email_delivered_date, email_opened_date]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${email_id} ;;
  }

  measure: count_email_address {
    type: count_distinct
    sql: ${email_address} ;;
  }

  measure: count_month_sent {
    type: count_distinct
    sql: ${email_sent_month} ;;
  }

  measure: count_week_sent {
    type: count_distinct
    sql: ${email_sent_week} ;;
  }


  measure: emails_sent {
    type: count_distinct
    sql: case when ${has_sent} = 'Yes' then ${email_id} end;;
    drill_fields: [email_template_name, email_address, email_id, email_delivered_date, count_distinct, has_delivered, has_sent, has_opened, has_clicked, has_bounced]
  }

  measure: emails_delivered {
    type: count_distinct
    sql: case when ${has_delivered} = 'Yes' then ${email_id} end;;
    drill_fields: [email_template_name, email_source, emails_delivered, count_email_address, open_rate]
  }

  measure: emails_bounced {
    type: count_distinct
    sql: case when ${has_bounced} = 'Yes' then ${email_id} end;;
    drill_fields: [email_template_name, email_address, email_id, email_delivered_date, count_distinct, has_delivered, has_sent, has_opened, has_clicked, has_bounced]
  }

  measure: emails_clicked {
    type: count_distinct
    sql: case when ${has_clicked} = 'Yes' then ${email_id} end;;
    drill_fields: [email_template_name, email_address, email_id, email_delivered_date, count_distinct, has_delivered, has_sent, has_opened, has_clicked, has_bounced]
  }

  measure: emails_opened {
    type: count_distinct
    sql: case when ${has_opened} = 'Yes' then ${email_id} end;;
    drill_fields: [email_template_name, email_address, email_id, email_delivered_date, count_distinct, has_delivered, has_sent, has_opened, has_clicked, has_bounced]
  }

  measure: emails_rendering_failure {
    type: count_distinct
    sql: case when ${has_rendered_failure} = 'Yes' then ${email_id} end;;
  }

  measure: emails_with_action_completed_60_mins {
    type: count_distinct
    sql: ${email_id} ;;
    filters: [has_action_completed_60_mins: "Yes"]
    description: "An email is considered action completed if a matching Amplitude event_type was fired by the same profile within 60 minutes after the email was sent"
  }

measure: emails_with_action_completed_no_time_filter {
  type: count_distinct
  sql: ${email_id} ;;
  filters: [action_completed_date: "-NULL"]
  description: "Counts distinct emails where action_completed_date is present, regardless of the time window"
}

  measure: open_rate {
    type: number
    value_format: "0.0%"
    sql: ${emails_opened}/NULLIF(${emails_delivered},0);;
    drill_fields: [email_template_name, open_rate]

  }

  measure: click_through_rate{
    type: number
    value_format: "0.0%"
    sql: ${emails_clicked}/NULLIF(${emails_delivered},0);;
  }

  measure: bounce_rate{
    type: number
    value_format: "0.0%"
    sql: ${emails_bounced}/NULLIF(${emails_sent},0);;
  }

  measure: delivery_rate{
    type: number
    value_format: "0.0%"
    sql: ${emails_delivered}/NULLIF(${emails_sent},0);;
  }

  measure: click_to_open_rate{
    type: number
    value_format: "0.0%"
    sql: ${emails_clicked}/NULLIF(${emails_opened},0);;
  }

  measure: task_completion_rate_60_mins {
    type: number
    value_format: "0.0%"
    sql: ${emails_with_action_completed_60_mins}/NULLIF(${emails_delivered},0);;
    description: "Number of actionable emails that led to an Amplitude event within 60 minutes / Total number of actionable emails delivered"
  }

  measure: task_completion_rate {
    type: number
    value_format: "0.0%"
    sql: ${emails_with_action_completed_no_time_filter}/NULLIF(${emails_delivered},0);;
    description: "Number of actionable emails that led to an Amplitude event within 60 minutes / Total number of actionable emails delivered"
  }

  measure: avg_emails_received{
    type: number
    value_format: "0.0"
    sql: ${emails_delivered}/NULLIF(${count_email_address},0);;
    drill_fields: [email_template_name, email_subject, email_source, is_transactional, emails_delivered, open_rate, count_email_address]
    group_label: "AVG Emails Received"
    label: "AVG Emails Received per Email Address"
  }

  measure: avg_emails_received_per_month{
    type: number
    value_format: "0.0"
    sql: (${emails_delivered}/NULLIF(${count_email_address},0))/NULLIF(${count_month_sent},0);;
    drill_fields: [email_delivered_month, emails_delivered]
    group_label: "AVG Emails Received"
  }

  measure: avg_emails_received_per_week{
    type: number
    value_format: "0.0"
    sql: (${emails_delivered}/NULLIF(${count_email_address},0))/NULLIF(${count_week_sent},0);;
    drill_fields: [email_delivered_week, emails_delivered]
    group_label: "AVG Emails Received"
  }

  measure: avg_emails_sent{
    type: number
    value_format: "0.0"
    sql: ${emails_sent}/NULLIF(${count_email_address},0);;
    drill_fields: [email_template_name, email_subject, email_source, is_transactional, emails_delivered, open_rate, count_email_address]
    group_label: "AVG Emails Sent"
  }

  measure: avg_emails_sent_per_month{
    type: number
    value_format: "0.0"
    sql: (${emails_sent}/NULLIF(${count_email_address},0))/NULLIF(${count_month_sent},0);;
    drill_fields: [email_sent_month, emails_sent]
    group_label: "AVG Emails Sent"
  }

  measure: avg_emails_sent_per_week{
    type: number
    value_format: "0.0"
    sql: (${emails_sent}/NULLIF(${count_email_address},0))/NULLIF(${count_week_sent},0);;
    drill_fields: [email_sent_week, emails_sent]
    group_label: "AVG Emails Sent"
  }

}
