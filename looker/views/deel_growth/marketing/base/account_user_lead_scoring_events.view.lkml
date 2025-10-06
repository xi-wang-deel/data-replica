view: account_user_lead_scoring_events {

  sql_table_name:
  -- if dev -- dev_analytics.marketing.account_user_lead_scoring_events
  -- if prod -- analytics.marketing.account_user_lead_scoring_events
  ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY_TURMEN' ;;
## Created date:05/29/25;;
## Updated date:05/29/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: event_id {
    primary_key: yes
    hidden: yes
    label: "Event ID"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier of the user event."
  }

  dimension: account_user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.account_user_id ;;
    description: "Surrogate key generated from lead_id if one exists, otherwise contact_id"
  }

  dimension: account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.account_id ;;
    description: "Account ID tied to the user's Contact on Salesforce"
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view"
    }
  }

  dimension: event_action {
    type: string
    sql: ${TABLE}.event_action;;
    description: "The specific user action."
  }

  dimension: event_category {
    type: string
    sql: ${TABLE}.event_category;;
    description: "The category of the event. It provides further details to action."
  }

  dimension: event_label {
    type: string
    sql: ${TABLE}.event_label;;
    description: "The object the action is performed on. e.g., form title for form fill action, event name for the event attendance action."
  }

  dimension: event_score {
    type: number
    sql: ${TABLE}.event_score;;
    description: "The score of the event."
  }

  dimension: event_engagement_level {
    type: string
    sql: ${TABLE}.event_engagement_level;;
    description: "The engagement level associated with the event, providing contextual information about user interaction e.g., demo, hot lead."
  }

  dimension: products_of_interest {
    type: string
    sql: ${TABLE}.products_of_interest;;
    description: "List of primary products associated with the event."
  }

  dimension: marketing_qualified_reason {
    type: string
    sql: ${TABLE}.marketing_qualified_reason;;
    description: "Marketing qualified reason associated with the event."
  }

  dimension_group: event {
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
    sql: ${TABLE}.event_at;;
    description: "The timestamp of when the event occurred."
  }

  #}

##################
#---MEASURES---#
##################

  measure: num_marketing_engaged {
    group_label: "Counts"
    type: count_distinct
    label: "# MEL"
    sql: ${account_user_id} ;;
  }

  measure: num_events {
    group_label: "Counts"
    type: count_distinct
    label: "# Events"
    sql: ${event_id} ;;
  }

  measure: perc_event_mql {
    type: number
    group_label: "Ratios"
    label: "% Event > MQL"
    sql: ${account_user_marketing_qualification.num_marketing_qualified} / ${num_marketing_engaged} ;;
    value_format_name: percent_1
  }

  }
