view: dim_deel_engage_ats_candidate_emails {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_candidate_emails
   -- if prod -- analytics.engage.dim_deel_engage_ats_candidate_emails
   ;;
  
##################
#---VIEW ADMIN---#
##################
  
#{
  
## Owner:'PABLO_MARTINEZ' ;;
## Created date:06/16/25;;
## Updated date:06/16/25;;
## Description:'';;
  
#}
  
##################
#---DIMENSIONS---#
##################
  
#{
  
  dimension: sent_candidate_emails_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.sent_candidate_emails_id ;;
    description: "Primary key"
  }
  
  dimension: candidate_id {
    type: string
    sql: ${TABLE}.candidate_id ;;
    description: "Foreign key to candidates table"
  }
  
  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key to organizations table"
  }
  
  dimension: application_id {
    type: string
    sql: ${TABLE}.application_id ;;
    description: "Foreign key to applications table"
  }
  
  dimension: sent_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.sent_by_hris_organization_user_id ;;
    description: "FK to HrisOrganizationUser UUID"
  }
  
  dimension: subject {
    type: string
    sql: ${TABLE}.subject ;;
    description: "Subject of the email"
  }
  
  dimension: body {
    type: string
    sql: ${TABLE}.body ;;
    description: "Body content of the email"
  }
  
  dimension: sender_name {
    type: string
    sql: ${TABLE}.sender_name ;;
    description: "From field of email (“X Y” or “OrgZ Hiring Team”)"
  }
  
  dimension_group: sent_at {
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
    sql: ${TABLE}.sent_at ;;
    description: "Timestamp when the email was sent"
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
    sql: ${TABLE}.created_at ;;
    description: "Creation timestamp"
  }
  
  dimension_group: updated_at {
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
    description: "Last update timestamp"
  }
  
  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp when the record was soft deleted"
  }
  
  dimension: recipient_bcc {
    type: string
    sql: ${TABLE}.recipient_bcc ;;
    description: "Array of BCC recipients of the email"
  }
  
  dimension: recipient_cc {
    type: string
    sql: ${TABLE}.recipient_cc ;;
    description: "Array of CC recipients of the email"
  }
  
  dimension: recipient_to {
    type: string
    sql: ${TABLE}.recipient_to ;;
    description: "Array of primary recipients of the email"
  }
  
##################
#---MEASURES---#
##################
  
  measure: count_sent_candidate_emails {
    type: count_distinct
    sql: ${TABLE}.sent_candidate_emails_id ;;
    description: "Count of emails sent to Candidates"
  }
  
#}
  
}
