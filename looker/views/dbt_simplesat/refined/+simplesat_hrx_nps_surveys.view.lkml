include: "/looker/views/dbt_simplesat/base/simplesat_hrx_nps_surveys.view.lkml"


view: +simplesat_hrx_nps_surveys {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/01/23;;
## Updated date:11/01/23;;
## Description:' Custom Lookml Table with OPS Customer NPS Surveys events to track User Experience Journey across different steps. Business Owner: Albert Luque ';;

#}

##################
#------SETS------#
##################

#{

  set: details {
    fields: [ id,
      simplesat_survey_link,
      admin_link_to_organization,
      admin_link_to_profile,
      customer_name,
      customer_company_name,
      survey_name,
      created_date,
      sentiment,
      rating,
      follow_up_answer_comment
    ]
  }

  set: support_details {
    fields: [ tickets.ticket_link, tickets.created_date, tickets.via_channel, tickets.custom_root_cause_support, tickets.domain, tickets.product_area, tickets.recipient, tickets.subject, tickets.agent_csat_score
    ]
  }

#}


  ##############################################################
  #                            PARAMETERS                      #
  ##############################################################

#{

  dimension: dynamic_timeframe_ticket_created {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field created_at. Insert the Timeframe Aggregation Filter to make it work"
  }

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

#}

#######################
#---CUSTOM DIMENSIONS---#
#######################

#{

  dimension: simplesat_survey_link {
    group_label: "1 - Survey Details"
    type: string
    sql: ${session}  ;;
    html: <a href="https://app.simplesat.io/responses/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=app.simplesat.io" height=16 width=16> {{ value }}</a> ;;
    label: "Survey Link"
    description: "Simplesat Survey Hyperlink"
  }

  dimension: customer_previous_simplesat_survey_link {
    group_label: "4 - Customer Details"
    type: string
    sql: ${TABLE}."PREVIOUS_CUSTOMER_SESSION"  ;;
    html: <a href="https://app.simplesat.io/responses/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=app.simplesat.io" height=16 width=16> {{ value }}</a> ;;
    label: "Previous Customers' Survey Link"
    description: "Previous Customers' Simplesat Survey Hyperlink"
  }

  dimension: admin_link_to_profile {
    group_label: "4 - Customer Details"
    type: string
    sql: ${profile_id} ;;
    html: <a href="https://admin.deel.network/users/{{ value }}/profile" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Admin url link to the profile of the survey responder"
  }

  dimension: admin_link_to_organization {
    group_label: "4 - Customer Details"
    type: string
    sql: ${organization_id} ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}/overview" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Admin url link to the organization of the survey responder"
  }

  dimension: is_nps_score_positive {
    group_label: "1 - Survey Details"
    type: yesno
    hidden: yes
    sql: ${sentiment} in ('positive');;
    description: "Flags if NPS score is positive"
  }

  dimension: is_nps_score_negative {
    group_label: "1 - Survey Details"
    type: yesno
    hidden: yes
    sql: ${sentiment} in ('negative');;
    description: "Flags if NPS score is negative"
  }

  dimension: survey_name_order{
    group_label: "1 - Survey Details"
    label: "Survey Name by Step"
    type: string
    sql: case when contains(${survey_name}, 'Onboarding') = true  then '1 - Onboarding'
          when contains(${survey_name}, 'First') = true then '2 - First Pay'
          when contains(${survey_name}, '6 months') = true then '3 - 6 Months'
          when contains(lower(${survey_name}), '12 months') = true then '4 - 12 Months'
          when contains(${survey_name}, 'Offboarding') = true then '5 - Offboarding'
          when contains(${survey_name}, 'Quarterly') = true then 'Quarterly'
          else 'Other' end ;;
    description: " Custom Survey Name by Step Order. Possible values: Onboarding, First Pay , 6 Months, 12 Months, Offboarding, Quarterly or Not Assigned"
  }

  dimension: issue_key {
    label: "Jira Link"
    group_label: "OPS Feedback"
    type: string
    sql: ${TABLE}.issue_key  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    description: "JIRA Issue Hyperlink"
  }


#}

########################
#----CUSTOM MEASURES----#
########################

#{

  measure: count {
    type: count
    drill_fields: [details*]
    description: "Counts  Survey Cases"
  }

  measure: avg_rating {
    label: " Average NPS rating"
    group_label: "Survey Rating"
    type: average
    sql: ${rating} ;;
    drill_fields: [details*]
    value_format_name: decimal_1
    description: "Average rating for all cases filtered"
  }

  measure: count_nps_score_positive  {
    label: "Count Positive NPS"
    group_label: "NPS Score"
    type: count_distinct
    filters: {
      field: is_nps_score_positive
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [details*]
    description: "Counts if NPS score is positive"
  }

  measure: count_nps_score_negative  {
    label: "Count Negative NPS"
    group_label: "NPS Score"
    type: count_distinct
    filters: {
      field: is_nps_score_negative
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [details*]
    description: "Counts if NPS score is negative"
  }

  measure: pct_nps_positive {
    label: "% Positive NPS "
    group_label: "NPS Score"
    type: number
    value_format: "0.00%"
    sql: 1.00 * ${count_nps_score_positive}/nullif(${count},0) ;;
    drill_fields: [details*]
    description: "Percentage of cases where NPS Score = positive"
  }

  measure: pct_nps_negative {
    label: "% Negative NPS "
    group_label: "NPS Score"
    type: number
    value_format: "0.00%"
    sql: 1.00 * ${count_nps_score_negative}/nullif(${count},0) ;;
    drill_fields: [details*]
    description: "Percentage of cases where NPS Score = negative"
  }

  measure: nps_overall_score {
    label: "NPS Overall Score"
    group_label: "NPS Score"
    type: number
    value_format: "0.00"
    sql: 100*(${count_nps_score_positive}/nullif(${count},0) - ${count_nps_score_negative}/nullif(${count},0)) ;;
    drill_fields: [details*]
    description: "NPS score = ((Positive/Total)-(Negative/Total))*100 - Business Owner: Albert Luque Strażecki"
  }

  measure: average_nps_overall_score {
    label: "Average NPS Overall Score"
    group_label: "NPS Score"
    type: number
    value_format: "0.00"
    sql: (100*(${count_nps_score_positive}/nullif(${count},0) - ${count_nps_score_negative}/nullif(${count},0))) ;;
    drill_fields: [details*]
    description: "Average NPS score = ((Positive/Total)-(Negative/Total))*100 - Business Owner: Albert Luque Strażecki"
  }

  measure: count_converted_customer {
    type: count_distinct
    label: "Count Sentiment Converted"
    group_label: "Sentiment Converted"
    value_format: "0"
    filters: [is_converted_customer: "Yes"]
    sql:case when ${is_converted_customer} = 'Yes' then ${id} end;;
    drill_fields: [details*]
    description: "Total Surveys were Detractor converted"
  }

  measure: pct_converted_customer {
    type: number
    label: "% Sentiment Converted"
    group_label: "Sentiment Converted"
    value_format: "0.00%"
    sql:${count_converted_customer}/nullif(${count},0);;
    drill_fields: [details*]
    description: "Percentage of previous Detractor that were converted in their following survey"
  }

  measure: count_related_to_phone_support {
    type: count_distinct
    label: "Count Related to Phone Support"
    group_label: "Phone Support"
    value_format: "0"
    filters: [is_opsf_nps_ai_response_related_to_phone_support: "Yes"]
    sql:case when ${is_opsf_nps_ai_response_related_to_phone_support} = 'Yes' then ${id} end;;
    drill_fields: [details*]
    description: "Total Surveys where AI detected the feedback is related to phone support"
  }

  measure: pct_related_to_phone_support {
    type: number
    label: "% Related to Phone Support"
    group_label: "Phone Support"
    value_format: "0.00%"
    sql:${count_related_to_phone_support}/nullif(${count},0);;
    drill_fields: [details*]
    description: "Percentage of  Surveys where AI detected the feedback is related to phone support"
  }

  measure: count_turned_promoter {
    type: count_distinct
    label: "Count Turned Promoter"
    group_label: "Turned Promoter"
    value_format: "0"
    filters: [opsf_nps_user_turned_promoter: "Yes"]
    sql:case when ${opsf_nps_user_turned_promoter} = 'Yes' then ${id} end;;
    drill_fields: [details*]
    description: "Total Surveys where a jira ticket was created and marked that the customer turned promoter"
  }

  measure: pct_turned_promoter {
    type: number
    label: "% Turned Promoter"
    group_label: "Turned Promoter"
    value_format: "0.00%"
    sql:${count_turned_promoter}/nullif(${count},0);;
    drill_fields: [details*]
    description: "Percentage of Surveys where a jira ticket was created and marked that the customer turned promoter"
  }






#}


}
