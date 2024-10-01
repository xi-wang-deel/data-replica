view: cs_engagement {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.cs_engagement
   -- if prod -- analytics.customer_success.cs_engagement
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JULIANO_GARCIA' ;;
## Created date:09/27/24;;
## Updated date:09/27/24;;
## Description:'This view brings visibility on daily Organization activity towards the engagement level and funnel as defined by Customer Sucess team. This is the source of tructh in Looker for Disengaged Clients and Engament Curve related metrics.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model. Granular to Reporting Date & Organization ID"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: account_csm_id {
    type: string
    sql: ${TABLE}.account_csm_id ;;
    description: "The Salesforce ID of the assigned CSM owner at the date of reporting."
  }

  dimension: csm_client_segment_at_date {
    type: string
    sql: ${TABLE}.csm_client_segment_at_date ;;
    description: "The CSM Segment at the reporting date. Assumes the first GS snapshot - Jan 23rd, 2024 - for dates before that."
  }

  dimension: client_engagement_status_raw {
    type: string
    hidden:  yes
    sql: ${TABLE}.client_engagement_status ;;
    description: "The engagement status of the organization in the reporting date."
  }

  dimension: csm_engagement_framework_status {
    type: string
    sql: ${TABLE}.csm_engagement_framework_status ;;
    description: "Classifies the Client's engagement level into a the CSM Engagement Framework categories to be used as an evaluation of CSM's portifolio concentration."
  }

  dimension: engagement_window_length {
    type: number
    sql: ${TABLE}.engagement_window_length ;;
    description: "Number of days which an Organization needs to have without any activity in Gainsight to be considered as disengaged. It's based on the assigned CSM segment and last month SaaS revenue."
  }

  dimension: days_since_last_activity {
    type: number
    sql: ${TABLE}.days_since_last_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight, before the reporting date."
  }

  dimension: days_since_last_non_email_activity {
    type: number
    hidden: yes
    sql: ${TABLE}.days_since_last_non_email_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date."
  }

  dimension: csm_engagement_framework_score {
    type: number
    hidden: yes
    sql: ${TABLE}.csm_engagement_framework_score ;;
    description: "Classifies the Client's engagement level into a the CSM Engagement Framework scores to be used as an evaluation of CSM's portifolio concentration."
  }

  dimension: is_week_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_week_last_day_or_now ;;
    description: "Indicates if it's the last day of the week or the current date."
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: is_quarter_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
    description: "Indicates if it's the last day of the quarter or the current date."
  }

  dimension: is_year_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_year_last_day_or_now ;;
    description: "Indicates if it's the last day of the year or the current date."
  }

  dimension: is_disengaged {
    type: yesno
    sql: ${TABLE}.is_disengaged ;;
    description: "Defines if the organization is classified as Disengaged. Is active in month, doesn't have a slack channel and hadn't any activity during the engagement widow."
  }

  dimension: is_low_engagement {
    type: yesno
    sql: ${TABLE}.is_low_engagement ;;
    description: "Defines if the organization is classified as Low Engagement. Is active in month, doesn't have a slack channel and only had activities of `Email` type in Gainsight during the engagement window."
  }

  dimension: is_high_engagement {
    type: yesno
    sql: ${TABLE}.is_high_engagement ;;
    description: "Defines if the organization is classified as Low Engagement. Is active and had activities other than `Email` in Gainsight during the engagement window OR has a slack channel."
  }

  dimension: is_golden_organization {
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: "Defines if organization is golden in the reporting date."
  }

  dimension: has_slack_channel {
    type: yesno
    sql: ${TABLE}.has_slack_channel ;;
    description: "Defines if organization has a Slack channel in the reporting date."
  }

  dimension: has_new_saas_primary_product_added {
    type: yesno
    sql: ${TABLE}.has_new_saas_primary_product_added ;;
    description: "Defines if organization has started using a new SaaS revenue generating primary product when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: has_saas_expansion {
    type: yesno
    sql: ${TABLE}.has_saas_expansion ;;
    description: "Defines if organization grew its SaaS Revenue in 25% or more when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: has_order_form {
    type: yesno
    sql: ${TABLE}.has_order_form ;;
    description: "Defines if organization had an active Order Form in admin in the reporting date."
  }

  dimension: reporting_date {
    type: date
    allow_fill: no
    hidden: no
    sql: ${TABLE}.reporting_date ;;
    description: "The date value."
  }

  dimension: last_activity_date {
    type: date
    sql: ${TABLE}.last_activity_date ;;
    description: "Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type names: 'Meeting', 'Email', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit', 'Slack/Whatsapp'."
  }

  dimension: last_non_email_activity_date {
    type: date
    hidden: yes
    sql: ${TABLE}.last_non_email_activity_date ;;
    description: "Date of the last engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date."
  }

#}

}
