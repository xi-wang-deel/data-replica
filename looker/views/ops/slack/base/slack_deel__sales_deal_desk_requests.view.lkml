view: slack_deel__sales_deal_desk_requests {
  sql_table_name:
   -- if dev -- dev_analytics.ops.slack_deel__sales_deal_desk_requests
   -- if prod -- analytics.ops.slack_deel__sales_deal_desk_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:10/28/24;;
## Updated date:10/28/24;;
## Description:'      Table with all messages sent to Sales Deal Desk Request slack channel, daily used by sales to manage tasks that require fast action.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: channel_message_id {
    group_label: "1 - Requests Details"
    primary_key: yes
    type: string
    sql: ${TABLE}.channel_message_id ;;
    html: <a href="https://letsdeel.slack.com/archives/C05PFD9KMPE/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key"
  }

  dimension: salesforce_opportunity_id {
    label: "Salesforce Opportunity ID"
    group_label: "1 - Requests Details"
    hidden: yes
    type: string
    sql: ${TABLE}.salesforce_opportunity_id ;;
    description: "Description of the `salesforce_opportunity_id` field. Explains how the ID is extracted and used, particularly for tracking purposes in Salesforce."
  }

  dimension: organization_id {
    label: "Organization ID"
    group_label: "1 - Requests Details"
    hidden: yes
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Description of the `organization_id` field, extracted from the Admin Link URL. Explains how it links to the organization in Deel's system."
  }

  dimension: requester_name {
    label: "Requeter Name"
    group_label: "3 - Users Details"
    type: string
    sql: ${TABLE}.requester_name ;;
    description: "Display name of the slack user"
  }

  dimension: requester_email {
    label: "Requester Email"
    group_label: "3 - Users Details"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Deel email address of the slack user"
  }

  dimension: requester_manager_name {
    label: "Manager Name"
    group_label: "3 - Users Details"
    type: string
    sql: ${TABLE}.requester_manager_name ;;
    description: "Display name of the slack user"
  }

  dimension: manager_email {
    label: "Manager Email"
    group_label: "3 - Users Details"
    type: string
    sql: ${TABLE}.manager_email ;;
    description: "Deel email address of the slack user"
  }

  dimension: request_type {
    label: "Type"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_type ;;
    description: "Request Type Value"
  }

  dimension: request_type_category {
    label: "Type Category"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_type_category ;;
    description: "Request Type Category"
  }

  dimension: request_region {
    label: "Region"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_region ;;
    description: "Description of the `request_region` field. Provide details about what this field represents, any transformations applied, or business logic involved."
  }

  dimension: request_segment {
    label: "Segment"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_segment ;;
    description: "Description of the `request_segment` field. Define the segments and explain any specific categorizations."
  }

  dimension: salesforce_opportunity_link {
    label: "Salesforce Opportunity Link"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.salesforce_opportunity_link ;;
    html: <a href="https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.salesforce.com" height=16 width=16> {{ value }}</a> ;;
    description: "Description of the `salesforce_opportunity_link` field, providing a direct URL to the Salesforce opportunity."
  }

  dimension: dealhub_quote_link {
    label: "Quote Link"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.dealhub_quote_link ;;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.dealhub.com" height=16 width=16> {{ value }}</a> ;;
    description: "Description of the `dealhub_quote_link` field, providing a direct URL to the quote opportunity."
  }

  dimension: organization_admin_link {
    label: "Organization Link"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.organization_admin_link ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
    description: "Details about the `organization_admin_link` field, providing an admin link for organization management."
  }

  dimension: was_sop_reviewed {
    label: "SOP Reviewed?"
    group_label: "1 - Requests Details"
    type: yesno
    sql: ${TABLE}.was_sop_reviewed ;;
    description: "Details about whether the SOP was reviewed (`was_sop_reviewed` field). This is a boolean indicator of SOP review status."
  }

  dimension: request_description {
    label: "Description"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_description ;;
    description: "Description of the `request_description` field, containing a summary of the request details."
  }

  dimension: problem_statement {
    label: "Problem Statement"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.problem_statement ;;
    description: "Problem statement field from the Deel Desk Falcon app. This field helps identify and categorize request types that were 'Not included in the list', enabling better classification and potential addition of new categories. When populated, provides context about the specific issue or challenge the requester is facing."
  }

  dimension: expected_outcome {
    label: "Expected Outcome"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.expected_outcome ;;
    description: "Expected outcome field from the Deel Desk Falcon app. This field helps identify and categorize request types that were 'Not included in the list', enabling better classification and potential addition of new categories. When populated, describes what the requester expects to achieve as a result of their request."
  }

  dimension: emoji_reactions {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.emoji_reactions ;;
    description: "Emojis applied to the message"
  }

  dimension_group: created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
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
    description: "Timestamp for message creation"
  }

  dimension_group: updated_at {
    label: "Updated"
    group_label: "2 - Updated At Timeframes"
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
    description: "Timestamp for message update"
  }

  dimension: resolution_agent_name {
    label: "Resolution Agent Name"
    group_label: "4 - Resolution Details"
    type: string
    sql: ${TABLE}.resolution_agent_name ;;
    description: "Name of the agent who resolved the request in the Deal Desk channel"
  }

  dimension: resolution_rating_submitted_by_email {
    label: "Rating Submitted By"
    group_label: "4 - Resolution Details"
    type: string
    sql: ${TABLE}.resolution_rating_submitted_by_email ;;
    description: "Email address of the person who submitted the satisfaction rating"
  }

  dimension: resolution_rating {
    label: "Resolution Rating"
    group_label: "4 - Resolution Details"
    type: number
    sql: ${TABLE}.resolution_rating ;;
    description: "Numerical satisfaction rating (1-5) provided by the requestor for the resolution"
    value_format_name: decimal_0
  }

  dimension_group: resolution_rating_submitted_at {
    label: "Rating Submitted"
    group_label: "4 - Resolution Details"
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
    sql: ${TABLE}.resolution_rating_submitted_at ;;
    description: "Timestamp when the resolution rating was submitted by the requestor"
  }

#}

}
