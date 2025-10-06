view: fact_customer_conversation_interaction_participants {
  sql_table_name:
   -- if dev -- dev_analytics.customer_conversations.fact_customer_conversation_interaction_participants
   -- if prod -- analytics.customer_conversations.fact_customer_conversation_interaction_participants
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:08/13/25;;
## Updated date:08/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key composed of interaction_key and participant_email"
  }

  dimension: interaction_key {
    type: string
    sql: ${TABLE}.interaction_key ;;
    description: "Unique key of interaction"
  }

  dimension: conversation_key {
    type: string
    sql: ${TABLE}.conversation_key ;;
    description: "Conversation key linking multiple interactions"
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    description: "Channel where the interaction took place"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization with whom the interaction took place"
  }

  dimension: participant_email {
    type: string
    sql: ${TABLE}.participant_email ;;
    description: "Email address of participant"
  }

  dimension: is_deel {
    type: yesno
    sql: ${TABLE}.is_deel ;;
    description: "Flag indicating if participant is a Deel employee"
  }

  dimension: is_sender {
    type: yesno
    sql: ${TABLE}.is_sender ;;
    description: "Flag indicating if participant is the sender of the interaction"
  }

  dimension: last_profile_id {
    type: number
    sql: ${TABLE}.last_profile_id ;;
    description: "Last-created profile ID of participant"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "Profile Type of participant"
  }

  dimension: profile_category {
    type: string
    sql: ${TABLE}.profile_category ;;
    description: "Profile Category of participant"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Most recent Contract OID of participant within the organization, if available"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title corresponding to the above Contract OID"
  }

#}

}
