view: eor_template_redline_requests {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_eor_experience.eor_template_redline_requests
   -- if prod -- analytics.dbt_deel_eor_experience.eor_template_redline_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:08/30/24;;
## Updated date:08/30/24;;
## Description:'Table containing data of each template redline request and its associated items. One row per redline request x item';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "unique key of model; using template_redline_request_id and template_redline_request_item_id"
    group_label: "IDs"
  }

  dimension: template_redline_request_id {
    type: string
    sql: ${TABLE}.template_redline_request_id ;;
    description: "Unique ID of the Template Redline Request model - one per request"
    group_label: "IDs"
  }

  dimension: creator_profile_id {
    type: number
    sql: ${TABLE}.creator_profile_id ;;
    description: "Unique ID of the Deel profile that created the redline request"
    group_label: "Creator"
  }

  dimension: creator_organization_id {
    type: number
    sql: ${TABLE}.creator_organization_id ;;
    description: "Unique ID of the organization that created the request"
    group_label: "Creator"
  }

  dimension: jira_issue_key {
    type: string
    sql: ${TABLE}.jira_issue_key ;;
    description: "Jira issue key linked to the request"
    group_label: "Jira"
  }

  dimension: template_redline_request_item_id {
    type: string
    sql: ${TABLE}.template_redline_request_item_id ;;
    description: "Unique ID of the template redline request"
    group_label: "IDs"
  }

  dimension: template_redline_request_item_settings_id {
    type: string
    sql: ${TABLE}.template_redline_request_item_settings_id ;;
    description: "Unique ID of the template redline request item setting"
    group_label: "IDs"
  }

  dimension: template_redline_request_status {
    type: string
    sql: ${TABLE}.template_redline_request_status ;;
    description: "Status of the redline request"
    group_label: "Redline Requests"
  }

  dimension: template_redline_request_item_status {
    type: string
    sql: ${TABLE}.template_redline_request_item_status ;;
    description: "Status of the Redline request item; new, cancelled, in_review, rejected, approved"
    group_label: "Redline Request Items"
  }

  dimension: current_step {
    type: string
    sql: ${TABLE}.current_step ;;
    description: "Current step of the redline request"
    group_label: "Redline Requests"
  }

  dimension: redline_request_setting_type {
    type: string
    sql: ${TABLE}.redline_request_type ;;
    description: "Code string for the type of change requested"
    group_label: "Redline Request Item Settings"
  }

  dimension: redline_request_item_reason_type {
    type: string
    sql: ${TABLE}.redline_request_reason_type ;;
    description: "Reason for the Redline request change"
    group_label: "Redline Request Items"
  }

  dimension: custom_redline_request_item_reason_type {
    type: string
    sql: ${TABLE}.custom_redline_request_reason_type ;;
    description: "Details of the Redline request item"
    group_label: "Redline Request Items"
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}.creator_email ;;
    description: "Email of the person creating the redline request; pulled from 'participants'"
    group_label: "Creator"
  }

  dimension: creator_name {
    type: string
    sql: ${TABLE}.creator_name ;;
    description: "Name of the person creating the redline request; pulled from 'participants'"
    group_label: "Creator"
  }

  dimension: is_completed {
    type: yesno
    sql: ${TABLE}.is_completed ;;
    description: "Boolean to indicate if the request is completed"
    group_label: "Flags"
  }

  dimension: is_advanced {
    type: yesno
    sql: ${TABLE}.is_advanced ;;
    description: "Boolean to indicate if the item settings is advanced"
    group_label: "Flags"
  }

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}.is_enabled ;;
    description: "Boolean to indicate if the item settings is enabled"
    group_label: "Flags"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the redline request was created"
  }

  dimension_group: resolution_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month
    ]
    sql: ${TABLE}.resolution_at ;;
    description: "Timestamp when the redline request was resolved"
  }

  dimension_group: cancellation_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month
    ]
    sql: ${TABLE}.cancellation_at ;;
    description: "Timestamp when the redline request was cancelled"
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
    description: "Timestamp when the redline request was updated"
    hidden: yes
  }

#}

}
