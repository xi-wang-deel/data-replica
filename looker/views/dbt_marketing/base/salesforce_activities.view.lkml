view: salesforce_activities {
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_activities
    -- if prod -- analytics.salesforce.salesforce_activities
    ;;

##################
#---DIMENSIONS---#
##################

#{

  dimension: activity_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.activity_id ;;
    description: "Identifier for an event or a task"
    link: {
      label: "View Task in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Task/{{ value }}/view"
    }
    link: {
      label: "View Event in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Event/{{ value }}/view"
    }
  }

  dimension: activity_owner_id {
    type: string
    sql: ${TABLE}.activity_owner_id ;;
    description: "User ID of the Deel user performing an activity"
  }

  dimension: activity_creator_id {
    type: string
    sql: ${TABLE}.activity_creator_id ;;
    description: "User ID of the Deel user that created the activity (may be an integration like Outreach)"
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "The account an activity relates to"
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view"
    }
  }

  dimension: call_disposition {
    type: string
    sql: ${TABLE}.call_disposition ;;
    description: "The outcome of a call"
  }

  dimension: who_id {
    type: string
    sql: ${TABLE}.who_id ;;
    description: "For Salesforce events and tasks, internally 'who_id' refers to the lead or contact that the activity relates to (e.g.
    the external user that received a phone call or email). This matches lead_id or contact_id (can be either) in the
    respective tables"
  }

  dimension: activity_category {
    type: string
    sql: ${TABLE}.activity_category ;;
    description: "'Event' or 'Task'"
  }

  dimension: activity_sub_category {
    type: string
    sql: ${TABLE}.activity_sub_category ;;
    description: "Confusingly called sub_type in Salesforce, but really a superset of task/event types:
    - ListEmail
    - Call
    - Email
    - Task
    - Event"
  }

  dimension: activity_type {
    type: string
    sql: ${TABLE}.activity_type ;;
    description: "A specific type of event or task, subtype of activity_sub_category"
  }

  dimension: subject {
    type: string
    sql: ${TABLE}.subject ;;
    description: "Subject of the activity in Salesforce"
  }

  dimension: inbound_product_interest {
    type: string
    sql: ${TABLE}.inbound_product_interest ;;
    description: "Product interest that relates to the task/event"
  }

  dimension: response_status {
    type: string
    sql: ${TABLE}.response_status ;;
    description: "The contact's response to an event invite:
    - Declined
    - NotResponded
    - Accepted
    - Maybe"
  }

  dimension: meeting_type {
    type: string
    sql: ${TABLE}.meeting_type ;;
    description: "Type of meeting, to filter out personal ones"
  }

  dimension: task_type_details {
    type: string
    sql: ${TABLE}.task_type_details ;;
    description: "Details of the type of task, for Task activities only"
  }

  dimension: call_duration_seconds {
    type: number
    sql: ${TABLE}.call_duration_seconds ;;
    description: ""
  }

  dimension: is_more_than_three_mins {
    type: yesno
    sql: ${TABLE}.is_more_than_three_mins ;;
    description: "True if call_duration_in_seconds is higher than 180"
  }

  dimension_group: activity {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activity_date ;;
    description: "The time when the activity started"
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      hour,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "The time when the activity started"
  }

  dimension_group: completed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      hour,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completed_at ;;
    description: "The time when the activity ended"
  }

  dimension_group: last_modified {
    type: time
    timeframes: [
      raw,
      time,
      date,
      hour,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_modified_at ;;
    description: "The time when the activity was last modified on Salesforce"
  }

  dimension: minutes_since_last_activity_completed {
    type: number
    sql: ${TABLE}.minutes_since_last_activity_completed ;;
    description: "The number of minutes since the previous activity on the same account"
  }

  dimension: has_contact {
    type: yesno
    sql: ${TABLE}.has_contact ;;
  }

  dimension: is_no_show {
    type: yesno
    sql: ${TABLE}.is_no_show ;;
  }

  dimension: days_since_last_activity_date {
    type: number
    sql: ${TABLE}.days_since_last_activity_date ;;
    description: "The number of minutes since the previous activity on the same account"
  }

  dimension: is_past {
    type: yesno
    sql: ${TABLE}.is_past ;;
    description: "True if the activity start time is in the past"
  }

  dimension: contact_id {
    type: string
    sql: ${TABLE}.contact_id ;;
    description: "ID of the contact listed as who_id on the activity"
    link: {
      label: "View Contact in Salesforce"
      url: "https://deel.my.salesforce.com/{{ value }}"
    }
  }

  dimension: lead_id {
    type: string
    sql: ${TABLE}.lead_id ;;
    description: "ID of the lead listed as who_id on the activity"
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "ID of the opportunity listed as what_id on the activity"
  }


##################
#----MEASURES----#
##################


}
