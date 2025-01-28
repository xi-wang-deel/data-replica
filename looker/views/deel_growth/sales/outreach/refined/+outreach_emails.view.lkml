include: "../base/outreach_emails.view.lkml"


view: +outreach_emails {

  ########################
  #---   DIMENSIONS   ---#
  ########################

  dimension: d_created_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic date based on Email Created Date"
    sql:
      case
        when {% parameter outreach_emails.period_component %} = 'Date' then  to_char(${created_date})
        when {% parameter outreach_emails.period_component %} = 'Week' then  to_char(${created_week})
        when {% parameter outreach_emails.period_component %} = 'Month' then to_char(${created_month})
        when {% parameter outreach_emails.period_component %} = 'Quarter' then to_char(${created_quarter})
      end ;;
  }

  dimension: is_bounced {
  group_label: "1. Email Details"
    description: "True if an email bounced (failed to be delivered)"
    sql:
      case when ${bounced_date} is not null then true else false end ;;
    type: yesno
  }

  dimension: is_replied {
  group_label: "1. Email Details"
    description: "True if an email has been replied to"
    sql:
      case when ${replied_date} is not null then true else false end ;;
    type: yesno
  }


  dimension: outreach_email_url {
    type: string
    group_label: "1. Email Details"
    sql: concat('https://web.outreach.io/prospects/',${TABLE}.outreach_prospect_id,'/messages/',${TABLE}.message_id)  ;;
    description: "Outreach URL for the email"
    link: {
      label: "Outreach Email link"
      url: "{{ value }}"
    }
  }

  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: period_component {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }


  ########################
  #---     MEASURES   ---#
  ########################

  measure: total_emails {
      group_label: "Count"
      label: "# Emails"
      description: "Count distinct of Email ID"
      type: count_distinct
      sql: ${email_id}  ;;
      value_format_name: decimal_0
      drill_fields: [drill_down_set*]
  }

  measure: total_emails_delivered {
    group_label: "Count"
    label: "# Emails Delivered"
    description: "Count distinct of Email ID that were delivered (delivered, opened and replied)"
    type: count_distinct
    sql: ${email_id}  ;;
    filters: [state: "delivered, opened, replied"]
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_emails_opened {
    group_label: "Count"
    description: "Count distinct of Email ID when Email has Opened_at is not null"
    label: "# Emails Opened"
    type: sum
    sql: ${open_count};;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_emails_bounced {
    group_label: "Count"
    description: "Count distinct of Email ID when Email has Bounce_at is not null"
    label: "# Emails Bounced"
    type: count_distinct
    sql: ${email_id};;
    filters: [is_bounced: "yes"]
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: sum_clicks_per_email {
    group_label: "Count"
    description: "Sum of click per Email ID"
    label: "# Sum Clicks per Email"
    type: sum
    sql: ${click_count};;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: avg_clicks_per_email {
    group_label: "Count"
    description: "Avg of click per Email ID"
    label: "# Avg Clicks per Email"
    type: average
    sql: ${click_count};;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_emails_clicks {
    group_label: "Count"
    description: "Count distinct of Email ID at least one click count"
    label: "# Clicked Emails"
    type: count_distinct
    sql: ${email_id};;
    filters: [click_count: ">0"]
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_emails_replied {
    group_label: "Count"
    description: "Count distinct of Email ID when Email has Replied_at is not null"
    label: "# Emails Replied"
    type: count_distinct
    sql: ${email_id};;
    filters: [is_replied: "yes"]
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: bounce_rate {
    group_label: "Ratios"
    description: "% of emails that were Bounced"
    label: "% Bounce Rate"
    type: number
    sql: ${total_emails_bounced}/nullif((${total_emails_bounced}+${total_emails_delivered}),0) ;;
    value_format_name: percent_2
    drill_fields: [drill_down_set*]
  }

  measure: open_rate {
    group_label: "Ratios"
    description: "% of emails that were Opened"
    label: "% Open Rate"
    type: number
    sql: ${total_emails_opened}/nullif(${total_emails_delivered},0) ;;
    value_format_name: percent_2
    drill_fields: [drill_down_set*]
  }

  measure: reply_rate {
    group_label: "Ratios"
    description: "% of emails that were Replied"
    label: "% Reply Rate"
    type: number
    sql: ${total_emails_replied}/nullif(${total_emails_delivered},0) ;;
    value_format_name: percent_2
    drill_fields: [drill_down_set*]
  }

  measure: click_rate {
    group_label: "Ratios"
    description: "% of emails that were Bounced"
    label: "% Click Rate"
    type: number
    sql: ${total_emails_clicks}/nullif(${total_emails_delivered},0) ;;
    value_format_name: percent_2
    drill_fields: [drill_down_set*]
  }

  set: drill_down_set {
    fields: [
      salesforce_user_id.region,
      salesforce_user_id.sub_region,
      salesforce_user_id.segment,
      salesforce_user_id.manager_name,
      salesforce_user_id.name,
      outreach_email_url,
      emailed_to,
      subject,
      is_bounced,
      is_replied,
      created_date,
      replied_date,
      bounced_date,
      click_count,
      clicked_date
      ]
  }

  }
