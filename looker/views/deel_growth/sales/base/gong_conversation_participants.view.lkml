view: gong_conversation_participants {
  sql_table_name:
   -- if dev -- dev_analytics.sales.gong_conversation_participants
   -- if prod -- analytics.sales.gong_conversation_participants
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:07/24/25;;
## Updated date:07/24/25;;
## Description:' This model enriches the Gong conversation participants data with Salesforce users data. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: conversation_key {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.conversation_key ;;
    description: "The Gong key that is present in the majority of the tables and can be used to join the data together"
  }

  dimension: speaker_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.speaker_id ;;
    description: "The Gong id of the speaker. This can either be a deel user or someone external"
  }

  dimension: user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.user_id ;;
    description: "The gong user id. If there is a gong user id this implies the speaker is a deel employee (but not all deel employees have a gong user id - better to use email address if wanting to look at just the deel speakers)"
  }

  dimension: participant_email {
    group_label: "Participant Info"
    type: string
    sql: ${TABLE}.participant_email ;;
    description: "Teh email address of the speaker involved in the call. This can be blank for external speakers if the information isnt captured. This is used to calculate the number of deel attendees on the call"
  }

  dimension: participant_name {
    group_label: "Participant Info"
    type: string
    sql: ${TABLE}.participant_name ;;
    description: "The name of the speaker involved in the call. This isnt blank as, even if hte actual name isnt captured, there will be somehting generic e.g. Caller 1. This field is used to calculate the number of total attendees on the call"
  }

  dimension: participant_type {
    group_label: "Participant Info"
    type: string
    sql: ${TABLE}.participant_type ;;
    description: "Invitee, attendee, optional etc. We will filter for attendee only downstream"
  }

  dimension: salesforce_email {
    group_label: "Participant Salesforce"
    type: string
    sql: ${TABLE}.salesforce_email ;;
    description: "Salesforce email based on participant_email"
  }

  dimension: salesforce_username {
    group_label: "Participant Salesforce"
    type: string
    sql: ${TABLE}.salesforce_username ;;
    description: "Salesforce username based on participant_email"
  }

  dimension: salesforce_user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.salesforce_user_id ;;
    description: "Salesforce user_id based on email or username"
  }

#}

}
