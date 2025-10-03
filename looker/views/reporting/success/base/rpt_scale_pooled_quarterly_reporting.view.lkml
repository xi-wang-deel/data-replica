view: rpt_scale_pooled_quarterly_reporting {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_success.rpt_scale_pooled_quarterly_reporting
   -- if prod -- analytics.rpt_success.rpt_scale_pooled_quarterly_reporting
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:07/18/25;;
## Updated date:07/18/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    label: "Unique Key"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, consisting of Organization ID & Reporting Month."
  }

  dimension: organization_id {
    label: "Organization ID"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization ID extracted from the GS company"
  }

  dimension: base_csm_client_segment {
    label: "Base CSM Client Segment"
    type: string
    sql: ${TABLE}.base_csm_client_segment ;;
    description: "Organization CSM segment at the Locking Date."
  }

  dimension: base_csm_client_segment_3m {
    label: "Base CSM Client Segment 3M"
    type: string
    sql: ${TABLE}.base_csm_client_segment_3m ;;
    description: "Organization CSM segment 3 months before the Locking Date."
  }

  dimension: csm_client_segment {
    label: "CSM Client Segment"
    type: string
    sql: ${TABLE}.csm_client_segment ;;
    description: "Organization CSM segment at the Reporting Date."
  }

  dimension: scale_movement {
    label: "Scale Movement"
    type: string
    sql: ${TABLE}.scale_movement ;;
    description: "Framework used to determine how a client that was Scale pooled at Locking Date is behaving during the quarter:
    * Graduated: organization hasn't churned and moved to a higher CSM segment
    * Expanded: organization hasn't churned, remained within Scale and increased ARR by more than 10%
    * Retained: organization hasn't churned, remained within Scale and maintained ARR (10% or less variation)
    * Contracted: organization hasn't churned, remained within Scale and decreased ARR by more than 10%
    * Churned: organization has churned and was already in Scale 3 months before the Locking Date
    * Churned (after contracting-in): organization has churned and wasn't in Scale 3 months before the Locking Date
    * Other: organization doesn't fit into any of the other definitions"
  }

  dimension: scale_movement_simplified {
    label: "Scale Movement Simplified"
    type: string
    sql: ${TABLE}.scale_movement_simplified ;;
    description: "Simplified framework used to determine how a client that was Scale pooled at Locking Date is behaving during the quarter:
    * Upwards: organization hasn't churned and has increased ARR by more than 10% and/or moved to a higher CSM segment
    * Flat: organization hasn't churned and has maintained ARR (10% or less variation)
    * Downwards: organization has churned and/or reduced ARR by more than 10%"
  }

  dimension: churn_main_reason_current {
    label: "Churn Main Reason Current"
    type: string
    sql: ${TABLE}.churn_main_reason_current ;;
    description: "Latest Churn Main Reason attributed to the organization."
  }

  dimension: base_arr_usd_ {
    label: "Base ARR USD"
    type: number
    sql: ${TABLE}.base_arr_usd ;;
    description: "Organization's ARR at Locking Month."
    value_format_name: usd_0
  }

  dimension: arr_usd_ {
    label: "ARR USD"
    type: number
    sql: ${TABLE}.arr_usd ;;
    description: "Organization's ARR at Reporting Month."
    value_format_name: usd_0
  }

  dimension: count_csqls_generated_ {
    label: "Count CSQLs Generated"
    type: number
    sql: ${TABLE}.count_csqls_generated ;;
    description: "Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_csqls_generated_in_quarter_ {
    label: "Count CSQLs Generated in Quarter"
    type: number
    sql: ${TABLE}.count_csqls_generated_in_quarter ;;
    description: "Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Quarter."
    value_format_name: decimal_0
  }

  dimension: count_emails_sent_ {
    label: "Count Emails Sent"
    type: number
    sql: ${TABLE}.count_emails_sent ;;
    description: "Volume of emails sent to the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_sent_in_quarter_rolling_ {
    label: "Count Emails Sent in Quarter (Rolling)"
    type: number
    sql: ${TABLE}.count_emails_sent_in_quarter_rolling ;;
    description: "Rolling volume of emails sent to the organization since the beginning of the Reporting Quarter until (and including) the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_sent_3m_rolling_ {
    label: "Count Emails Sent (3M Rolling)"
    type: number
    sql: ${TABLE}.count_emails_sent_3m_rolling ;;
    description: "Rolling volume of emails sent to the organization over the last 3 months (including the Reporting Month)."
    value_format_name: decimal_0
  }

  dimension: count_emails_opened_ {
    label: "Count Emails Opened"
    type: number
    sql: ${TABLE}.count_emails_opened ;;
    description: "Volume of emails opened by the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_opened_in_quarter_rolling_ {
    label: "Count Emails Opened in Quarter (Rolling)"
    type: number
    sql: ${TABLE}.count_emails_opened_in_quarter_rolling ;;
    description: "Rolling volume of emails opened by the organization since the beginning of the Reporting Quarter until (and including) the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_opened_3m_rolling_ {
    label: "Count Emails Opened (3M Rolling)"
    type: number
    sql: ${TABLE}.count_emails_opened_3m_rolling ;;
    description: "Rolling volume of emails opened by the organization over the last 3 months (including the Reporting Month)."
    value_format_name: decimal_0
  }

  dimension: count_emails_clicked_ {
    label: "Count Emails Clicked"
    type: number
    sql: ${TABLE}.count_emails_clicked ;;
    description: "Volume of emails clicked by the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_clicked_in_quarter_rolling_ {
    label: "Count Emails Clicked in Quarter (Rolling)"
    type: number
    sql: ${TABLE}.count_emails_clicked_in_quarter_rolling ;;
    description: "Rolling volume of emails clicked by the organization since the beginning of the Reporting Quarter until (and including) the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_clicked_3m_rolling_ {
    label: "Count Emails Clicked (3M Rolling)"
    type: number
    sql: ${TABLE}.count_emails_clicked_3m_rolling ;;
    description: "Rolling volume of emails clicked by the organization over the last 3 months (including the Reporting Month)."
    value_format_name: decimal_0
  }

  dimension: count_norah_tickets_ {
    label: "Count Norah Tickets"
    type: number
    sql: ${TABLE}.count_norah_tickets ;;
    description: "Volume of Zendesk tickets deflected by the AI (Norah) in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_norah_tickets_in_quarter_rolling_ {
    label: "Count Norah Tickets in Quarter (Rolling)"
    type: number
    sql: ${TABLE}.count_norah_tickets_in_quarter_rolling ;;
    description: "Rolling volume of Zendesk tickets deflected by the AI (Norah) since the beginning of the Reporting Quarter until (and including) the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_norah_tickets_3m_rolling_ {
    label: "Count Norah Tickets (3M Rolling)"
    type: number
    sql: ${TABLE}.count_norah_tickets_3m_rolling ;;
    description: "Rolling volume of Zendesk tickets deflected by the AI (Norah) over the last 3 months (including the Reporting Month)."
    value_format_name: decimal_0
  }

  dimension: count_ai_conversations_ {
    label: "Count AI Conversations"
    type: number
    sql: ${TABLE}.count_ai_conversations ;;
    description: "Volume of conversations with Deel AI in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_ai_conversations_in_quarter_rolling_ {
    label: "Count AI Conversations in Quarter (Rolling)"
    type: number
    sql: ${TABLE}.count_ai_conversations_in_quarter_rolling ;;
    description: "Rolling volume of conversations with Deel AI since the beginning of the Reporting Quarter until (and including) the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_ai_conversations_3m_rolling_ {
    label: "Count AI Conversations (3M Rolling)"
    type: number
    sql: ${TABLE}.count_ai_conversations_3m_rolling ;;
    description: "Rolling volume of conversations with Deel AI over the last 3 months (including the Reporting Month)."
    value_format_name: decimal_0
  }

  dimension: was_scale_pooled_eolq {
    label: "Was Scale Pooled EOLQ"
    type: yesno
    sql: ${TABLE}.was_scale_pooled_eolq ;;
    description: "Flag indicating if the organization was in the Scale Pooled segment at the end of the previous quarter."
  }

  dimension: is_at_risk {
    label: "Is At Risk"
    type: yesno
    sql: ${TABLE}.is_at_risk ;;
    description: "Flag indicating if the organization hasn't churned, but has no ARR in the Reporting Month (organization is at risk of churning)."
  }

  dimension: is_churned {
    label: "Is Churned"
    type: yesno
    sql: ${TABLE}.is_churned ;;
    description: "Flag indicating if the organization is churned as of the Reporting Month."
  }

  dimension: is_churning {
    label: "Is Churning"
    type: yesno
    sql: ${TABLE}.is_churning ;;
    description: "Flag indicating if the organization is churning in the Reporting Month."
  }

  dimension: is_churned_in_start_month {
    label: "Has Churned In Start Month"
    type: yesno
    sql: ${TABLE}.is_churned_in_start_month ;;
    description: "Flag indicating if the organization has churned in the 1st month of the Reporting Quarter."
  }

  dimension: had_no_arr_since_locking_month {
    label: "Had No ARR Since Locking Month"
    type: yesno
    sql: ${TABLE}.had_no_arr_since_locking_month ;;
    description: "Flag indicating if the organization had no ARR at Locking Month nor at Reporting Month."
  }

  dimension: has_contracted_in {
    label: "Has Contracted In"
    type: yesno
    sql: ${TABLE}.has_contracted_in ;;
    description: "Flag indicating if the organization wasn't in Scale 3 months before the Locking Date (contracted-in)."
  }

  dimension: has_graduated {
    label: "Has Graduated"
    type: yesno
    sql: ${TABLE}.has_graduated ;;
    description: "Flag indicating if the organization hasn't churned and moved to a higher CSM segment."
  }

  dimension: is_new_client_in_scale {
    label: "Is New Client In Scale"
    type: yesno
    sql: ${TABLE}.is_new_client_in_scale ;;
    description: "Flag indicating if the organization is new (Organization ID was null or hadn't recorded any SaaS revenue ever as of the end of the previous quarter) and is currently in Scale."
  }

  dimension: has_churn_main_reason {
    label: "Has Churn Main Reason"
    type: yesno
    sql: ${TABLE}.has_churn_main_reason ;;
    description: "Flag indicating if the organization has a churn main reason (only possible if Has Churned)."
  }

  dimension: has_digital_engagement_in_quarter_rolling {
    label: "Has Digital Engagement In Quarter (Rolling)"
    type: yesno
    sql: ${TABLE}.has_digital_engagement_in_quarter_rolling ;;
    description: "Flag indicating if the organization has had digital engagement since the beginning of the Reporting Quarter until (and including) the Reporting Month."
  }

  dimension: has_digital_engagement_3m_rolling {
    label: "Has Digital Engagement (3M Rolling)"
    type: yesno
    sql: ${TABLE}.has_digital_engagement_3m_rolling ;;
    description: "Flag indicating if the organization has had digital engagement over the last 3 months (including the Reporting Month)."
  }

  dimension_group: locking {
    type: time
    timeframes: [
      time,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.locking_date ;;
    description: "Last day in the previous quarter (as compared to Reporting Quarter)."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_month ;;
    description: "Month reflected in the data."
  }

#}

}
