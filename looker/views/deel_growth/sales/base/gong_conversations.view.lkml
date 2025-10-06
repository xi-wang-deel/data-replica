view: gong_conversations {
  sql_table_name:
   -- if dev -- dev_analytics.sales.gong_conversations
   -- if prod -- analytics.sales.gong_conversations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:07/24/25;;
## Updated date:07/24/25;;
## Description:'All conversations from Gong';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    hidden:  yes
    description: ""
  }

  dimension: conversation_key {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.conversation_key ;;
    description: "The Gong key that is present in the majority of the tables and can be used to join the data together"
  }

  dimension: conversation_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.conversation_id ;;
    description: "The Gong ID of the conversation"
  }

  dimension: meeting_key_list {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.meeting_key_list ;;
    description: "The list of Gong IDs of the meeting"
  }

  dimension: owner_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.owner_id ;;
    description: "The owner of the call as provided by Gong. This is not necessarily the primary speaker on the call as the call can be set up by someone and run by another"
  }

  dimension: conversation_title {
    group_label: "Call information"
    type: string
    sql: ${TABLE}.conversation_title ;;
    description: "Title or subject of the meeting"
  }

  dimension_group: conversation_start_ {
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    type: time
    sql: ${TABLE}.conversation_start_date ;;
    description: "The start date of the conversation as provided by Gong"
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
    description: "Renamed from etl_modified_datetime as provided by Gong"
  }

  dimension: is_meeting {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_meeting ;;
    description: "Indicates whether the conversation was a scheduled meeting (A conversation marked as a meeting is not considered a call)"
  }

  dimension: is_call {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_call ;;
    description: "Indicates whether the conversation was an unscheduled, ad-hoc call.(A conversation marked as a call is not considered a meeting)"
  }

  dimension: call_language {
    group_label: "Call information"
    type: string
    sql: ${TABLE}.call_language ;;
    description: "The language as detected by Gong"
  }

  dimension: call_duration_minutes {
    group_label: "Call information"
    type: number
    sql: ${TABLE}.call_duration_minutes ;;
    description: "The difference, in minutes, between start_datetime and end_datetime"
  }

  dimension: participant_email_list {
    group_label: "Attendees"
    type: string
    sql: ${TABLE}.participant_email_list ;;
    description: "List of participants emails"
  }

  dimension: salesforce_user_id_list {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.salesforce_user_id_list ;;
    description: "List of the participants Salesforce user IDs"
  }

  dimension: number_of_attendees {
    group_label: "Attendees"
    type: number
    sql: ${TABLE}.number_of_attendees ;;
    description: "The total number of attendees on the call (Calculated by counting the distinct pariticipant names for each call)"
  }

  dimension: number_of_deel_attendees {
    group_label: "Attendees"
    type: number
    sql: ${TABLE}.number_of_deel_attendees ;;
    description: "The total number of attendees on the call (Calculated by counting the distinct pariticipant emails which contain deel.com)"
  }

  dimension: only_deel_attendees {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.only_deel_attendees ;;
    description: "True if the number_of_attendees equals number_of_deel_attendees, meaning that all participants are Deelers"
  }

  dimension: owner_salesforce_user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.owner_salesforce_user_id ;;
    description: "True if the number_of_attendees equals number_of_deel_attendees, meaning that all participants are Deelers"
  }
#}

}
