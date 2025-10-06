view: fact_customer_conversation_interaction_user_pairs {
  sql_table_name:
   -- if dev -- dev_analytics.customer_conversations.fact_customer_conversation_interaction_user_pairs
   -- if prod -- analytics.customer_conversations.fact_customer_conversation_interaction_user_pairs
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
    description: "Unique key composed of interaction_key, deel_participant_email, and client_participant_email"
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

  dimension: client_organization_id {
    type: string
    sql: ${TABLE}.client_organization_id ;;
    description: "Organization with whom the interaction took place"
  }

  dimension: deel_participant_email {
    type: string
    sql: ${TABLE}.deel_participant_email ;;
    description: "Participant email of Deel employee in the interaction"
  }

  dimension: client_participant_email {
    type: string
    sql: ${TABLE}.client_participant_email ;;
    description: "Participant email of Client employee in the interaction"
  }

  dimension: deel_participant_profile_id {
    type: number
    sql: ${TABLE}.deel_participant_profile_id ;;
    description: "Profile ID of Deel employee in the interaction"
  }

  dimension: deel_participant_profile_type {
    type: string
    sql: ${TABLE}.deel_participant_profile_type ;;
    description: "Profile Type of Deel employee in the interaction"
  }

  dimension: deel_participant_profile_category {
    type: string
    sql: ${TABLE}.deel_participant_profile_category ;;
    description: "Profile Category of Deel employee in the interaction"
  }

  dimension: deel_participant_contract_oid {
    type: string
    sql: ${TABLE}.deel_participant_contract_oid ;;
    description: "Contract OID of Deel employee in the interaction"
  }

  dimension: deel_participant_job_title {
    type: string
    sql: ${TABLE}.deel_participant_job_title ;;
    description: "Job Title of Deel employee in the interaction"
  }

  dimension: client_participant_profile_id {
    type: number
    sql: ${TABLE}.client_participant_profile_id ;;
    description: "Profile ID of client employee in the interaction"
  }

  dimension: client_participant_profile_type {
    type: string
    sql: ${TABLE}.client_participant_profile_type ;;
    description: "Profile Type of client employee in the interaction"
  }

  dimension: client_participant_profile_category {
    type: string
    sql: ${TABLE}.client_participant_profile_category ;;
    description: "Profile Category of client employee in the interaction"
  }

  dimension: client_participant_contract_oid {
    type: string
    sql: ${TABLE}.client_participant_contract_oid ;;
    description: "Contract OID of client employee in the interaction"
  }

  dimension: client_participant_job_title {
    type: string
    sql: ${TABLE}.client_participant_job_title ;;
    description: "Job Title of client employee in the interaction"
  }

#}

}
