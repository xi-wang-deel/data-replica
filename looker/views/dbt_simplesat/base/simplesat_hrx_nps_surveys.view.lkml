view: simplesat_hrx_nps_surveys {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_simplesat.simplesat_hrx_nps_surveys
    -- if prod -- analytics.dbt_simplesat.simplesat_hrx_nps_surveys
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/01/23;;
## Updated date:11/01/23;;
## Description:' Table with OPS Customer NPS Surveys events to track User Experience Journey across different steps. Business Owner: Albert Luque ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}.id ;;
    description: "Simplesat Survey Case Primary Key"
  }

  dimension: question_id {
    hidden: yes
    type: string
    sql: ${TABLE}.question_id ;;
    description: "Question Unique Identifier"
  }

  dimension: ticket_id {
    hidden: yes
    type: string
    sql: ${TABLE}.ticket_id ;;
    description: "Simplesat Ticket Unique Identifier"
  }

  dimension: survey_id {
    type: string
    sql: ${TABLE}.survey_id ;;
    description: "Survey Unique Identifier"
  }

  dimension: session {
    type: string
    sql: ${TABLE}.session ;;
    description: "Session Unique Identifier"
  }

  dimension: customer_id {
    hidden: yes
    type: string
    sql: ${TABLE}.customer_id ;;
    description: "Customer Unique Identifier"
  }

  dimension: profile_id {
    hidden: yes
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Profile ID of the Survey Responder"
  }

  dimension: contract_id {
    hidden: yes
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID of the Survey Responder at the moment the survey was delivered"
  }

  dimension: organization_id {
    hidden: yes
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID of the Survey Responder"
  }

  dimension: zd_user_id {
    hidden: yes
    type: string
    sql: ${TABLE}.zd_user_id ;;
    description: "Zendesk User ID of the Survey Responder"
  }

  dimension: question_title {
    type: string
    sql: ${TABLE}.question_title ;;
    description: "Question Title"
  }

  dimension: question_metric {
    type: string
    sql: ${TABLE}.question_metric ;;
    description: "Question Metric"
  }

  dimension: question_type {
    type: string
    sql: ${TABLE}.question_type ;;
    description: "Question Type"
  }

  dimension: sentiment {
    type: string
    sql: ${TABLE}.sentiment ;;
    description: "Customer Answer Sentiment"
  }

  dimension: previous_customer_session {
    type: string
    sql: ${TABLE}.previous_customer_session ;;
    description: "Session Unique Identifier"
  }

  dimension: previous_customer_sentiment {
    label: "Previous Customers' Sentiment"
    type: string
    sql: ${TABLE}.previous_customer_sentiment ;;
    description: "Customer Answer Sentiment"
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    description: "Survey Channel"
  }

  dimension: survey_name {
    type: string
    sql: ${TABLE}.survey_name ;;
    description: "Survey Name"
  }

  dimension: answer_label {
    type: string
    sql: ${TABLE}.answer_label ;;
    description: "Answer Label"
  }

  dimension: reason {
    type: string
    sql: ${TABLE}.reason ;;
    description: "Answer Reason"
  }

  dimension: customer_name {
    type: string
    sql: ${TABLE}.customer_name ;;
    description: "Customer Name"
  }

  dimension: customer_email {
    type: string
    sql: ${TABLE}.customer_email ;;
    description: "Customer Email"
  }

  dimension: customer_company_name {
    type: string
    sql: ${TABLE}.customer_company_name ;;
    description: "Customer Company Name"
  }

  dimension: comment {
    type: string
    sql: ${TABLE}.comment ;;
    description: "Comment"
  }

  dimension: follow_up_answer_comment {
    type: string
    sql: ${TABLE}.follow_up_answer_comment ;;
    description: "Follow Up Answer Comment"
  }

  dimension: follow_up_answer_question_title {
    type: string
    sql: ${TABLE}.follow_up_answer_question_title ;;
    description: "Follow Up Answer Question Title"
  }

  dimension: follow_up_answer_question_type {
    type: string
    sql: ${TABLE}.follow_up_answer_question_type ;;
    description: "Follow Up Answer Question Type"
  }

  dimension: user_category_based_on_support_tickets_count_to_date {
    type: string
    sql: ${TABLE}.user_category_based_on_support_tickets_count_to_date ;;
    description: "Customer Custom Category based on how often they interact with the support team before submitting the Survey"
  }

  dimension: survey_cohort_month {
    type: number
    sql: ${TABLE}.survey_cohort_month ;;
    description: "This field represents the month of the cohort in quarters. It specifies the duration (in months) that has passed since the start of the cohort. Possible values include '3 months', '6 months', '9 months', '12 months', '15 months', '21 months', '24 months', '33 months', '36 months', and so on."
  }

  dimension: cohort_category {
    type: string
    sql: ${TABLE}.cohort_category ;;
    description: "This field categorizes the surveys based on specific criteria. The categories are as follows:
      1. '1 - onboarding' if the survey name contains 'onboarding'.
      2. '2 - 3 months' if the survey name contains 'quarterly' and the survey cohort is '3 months'.
      3. '3 - 6 months' if the survey name contains 'quarterly' and the survey cohort is '6 months'.
      4. '4 - 9 months' if the survey name contains 'quarterly' and the survey cohort is '9 months'.
      5. '5 - 12 months' if the survey name contains 'quarterly' and the survey cohort is '12 months'.
      6. '6 - 1-2 years' if the survey name contains 'quarterly' and the survey cohort is between '15 months' and '21 months'.
      7. '7 - 2-3 years' if the survey name contains 'quarterly' and the survey cohort is between '24 months' and '33 months'.
      8. '8 - 3+ years' if the survey name contains 'quarterly' and the survey cohort is '36 months' or more."
  }

  dimension: survey_profile_type {
    type: string
    sql: ${TABLE}.survey_profile_type ;;
    description: "Customer Custom Profile Type to distinguish the target audience of the Survey : Client or Worker"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Customer Organization Name"
  }

  dimension: rating {
    type: number
    sql: ${TABLE}.rating ;;
    description: "Rating"
  }

  dimension: is_primary {
    type: yesno
    sql: ${TABLE}.is_primary ;;
    description: "True if its Primary Survey"
  }

  dimension: is_converted_customer {
    label: "Is Customer Sentiment Converted?"
    group_label: "Sentiment Converted"
    type: yesno
    sql: ${TABLE}.is_converted_customer ;;
    description: "Yes if customer changed sentiments between NPS Surveys. Flags if a customer changed their sentiment from Positive to Negative/Neutral or from Negative/Neutral to Positive"
  }

  dimension: is_opsf_nps_ai_response_related_to_phone_support {
    type: yesno
    label: "NPS Related to Phone Support?"
    group_label: "OPS Feedback"
    sql: ${TABLE}.is_opsf_nps_ai_response_related_to_phone_support = 'Y';;
    description: "POST OPS Feedback Project: NPS Is Related to Phone Support? -
                label: NPS Is Related to Phone Support? -
                Source: JIRA  -customfield_14291 -
                Business Owner: jakub.lupa@deel.com."
  }

  dimension: opsf_nps_user_turned_promoter {
    type: yesno
    label: "NPS User Turned Promoter?"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_nps_user_turned_promoter = 'Yes';;
    description: "POST OPS Feedback Project: NPS User decided to revert negative score after OPS reached out -
    label: NPS turned promoter -
    Source: JIRA  -customfield_14242 -
    Business Owner: jakub.lupa@deel.com."
  }

  dimension: was_nps_customer_contacted {
    type: yesno
    label: "Was NPS Customer Contacted?"
    group_label: "OPS Feedback - NPS"
    sql: ${TABLE}.was_nps_customer_contacted;;
    description: "Flags if NPS survey responder was reached out by team by call or email.
    Business Owner: jakub.lupa@deel.com."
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
    sql: ${TABLE}.created ;;
    description: "Creation Timestamp"
  }

  dimension_group: question_modified {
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
    sql: ${TABLE}.question_modified ;;
    description: "Question modification Timestamp"
  }

  dimension_group: survey_modified {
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
    sql: ${TABLE}.survey_modified ;;
    description: "Survey modification Timestamp"
  }

  dimension_group: modified {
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
    sql: ${TABLE}.modified ;;
    description: "Modification Timestamp"
  }

#}


}
