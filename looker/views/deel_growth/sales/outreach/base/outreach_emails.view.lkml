view: outreach_emails {
  sql_table_name:
   -- if dev -- dev_analytics.sales.outreach_emails
   -- if prod -- analytics.sales.outreach_emails
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:11/01/24;;
## Updated date:01/10/24;;
## Description:'Explore to show all Outreach emails and the sender information';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: email_id {
    type: string
    group_label: "0. IDs"
    primary_key: yes
    sql: ${TABLE}.email_id ;;
    description: "Primary Key of the email"
  }

  dimension: relationship_mailbox_id {
    type: number
    group_label: "0. IDs"
    hidden: yes
    sql: ${TABLE}.relationship_mailbox_id ;;
    description: "ID of the mailbox used by the sender"
  }

  dimension: emailed_to {
    type: string
    group_label: "1. Email Details"
    sql: ${TABLE}.email ;;
    description: "Email address of the receiver of the email"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "State of the Email (eg. bounced, failed, delivered,etc ...)"
    group_label: "1. Email Details"
  }

  dimension: subject {
    type: string
    sql: ${TABLE}.subject ;;
    description: "Subject of the email"
    group_label: "1. Email Details"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    description: "Date the email was created"

  }

  dimension_group: scheduled {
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
    sql: ${TABLE}.scheduled_at ;;
    description: "Date the email was scheduled"

  }

  dimension_group: delivered {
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
    sql: ${TABLE}.delivered_at ;;
    description: "Date the email was delivered"

  }

  dimension_group: opened {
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
    sql: ${TABLE}.opened ;;
    description: "Date the email was open"

  }

  dimension: open_count {
    type: number
    sql: ${TABLE}.open_count ;;
    description: "Number of times an email was opened"
    group_label: "1. Email Details"

  }

  dimension_group: bounced {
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
    sql: ${TABLE}.bounced_at ;;
    description: "Date the email was bounced"

  }

  dimension_group: clicked {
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
    sql: ${TABLE}.clicked_at ;;
    description: "Date the email was last clicked"

  }

  dimension: click_count {
    type: number
    sql: ${TABLE}.click_count ;;
    description: "Number of clicks in a email"
    group_label: "1. Email Details"
  }

  dimension_group: replied {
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
    sql: ${TABLE}.replied_at ;;
    description: "Date the email was replied at"

  }

  dimension_group: mailbox_created {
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
    sql: ${TABLE}.MAILBOX_CREATED_AT ;;
    description: "Date the mailbox was created"

  }

  dimension: template_name {
    type: string
    sql: ${TABLE}.template_name ;;
    description: "Name of the template used in the email"
    group_label: "1. Email Details"
  }

  dimension: mailbox_id {
    type: number
    sql: ${TABLE}.mailbox_id ;;
    group_label: "0. IDs"
    description: "ID of the mailbox used by the sender"
  }

  dimension: mailbox_user_id {
    type: number
    group_label: "0. IDs"
    sql: ${TABLE}.mailbox_user_id ;;
    description: "ID of the user + mailbox combination"
    hidden: yes
  }

  dimension: outreach_user_id {
    type: number
    sql: ${TABLE}.outreach_user_id ;;
    description: "Outreach User Id of the sender"
    group_label: "0. IDs"
    hidden: yes
  }

  dimension: outreach_user_name {
    type: string
    sql: ${TABLE}.outreach_user_name ;;
    description: "Sender Name in Outreach"
    group_label: "3. Sender Details"
  }

  dimension: outreach_user_email {
    type: string
    sql: ${TABLE}.outreach_user_email ;;
    description: "Sender Email in Outreach"
    group_label: "3. Sender Details"
  }

  dimension: outreach_region {
    type: string
    sql: ${TABLE}.outreach_region ;;
    description: "Sender Region in Outreach"
    group_label: "3. Sender Details"
  }

  dimension: outreach_sub_region {
    type: string
    sql: ${TABLE}.outreach_sub_region ;;
    description: "Sender Sub Region in Outreach"
    group_label: "3. Sender Details"
  }

  dimension: team_list {
    type: string
    sql: ${TABLE}.team_list ;;
    description: "Sender Team Tag list in Outreach"
    group_label: "3. Sender Details"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Salesforce User ID of the Sender"
    group_label: "0. IDs"
  }

  dimension: mailbox_email {
    type: string
    sql: ${TABLE}.MAILBOX_EMAIL ;;
    description: "Email address used to send the email"
    group_label: "4. Mailbox Details"
  }

  dimension: mailbox_email_provider {
    type: string
    sql: ${TABLE}.MAILBOX_EMAIL_PROVIDER ;;
    description: "Provider of the mailbox used to send the email (eg. gmail)"
    group_label: "4. Mailbox Details"
  }

  dimension: salesforce_account_id {
    type: string
    sql: ${TABLE}.SALESFORCE_ACCOUNT_ID ;;
    description: "Salesforce Acount ID of the Prospect"
    group_label: "0. IDs"
  }

  dimension: outreach_prospect_id {
    type: string
    sql: ${TABLE}.OUTREACH_PROSPECT_ID ;;
    description: "Outreach User ID of the Receiver"
    group_label: "0. IDs"
    hidden: yes
  }

  dimension: prospect_company {
    type: string
    sql: ${TABLE}.PROSPECT_COMPANY ;;
    description: "Company name of the prospect"
    group_label: "2. Prospect"
  }

  dimension: prospect_name {
    type: string
    sql: ${TABLE}.PROSPECT_NAME ;;
    description: "Name of the prospect"
    group_label: "2. Prospect"
  }

  dimension: prospect_job_title {
    type: string
    sql: ${TABLE}.PROPSECT_JOB_TITLE ;;
    description: "Job Title of the Prospect"
    group_label: "2. Prospect"
  }

  dimension: mailbox_domain {
    type: string
    sql: ${TABLE}.MAILBOX_DOMAIN ;;
    description: "Domain of the email address that was used to send the email"
    group_label: "4. Mailbox Details"
  }

  dimension: message_id {
    type: string
    sql: ${TABLE}.MESSAGE_ID ;;
    description: "ID of the email to get the URL in Outreach"
    group_label: "0. IDs"
  }


#}

}
