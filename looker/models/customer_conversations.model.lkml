connection: "snowflake_analytics"

# Standard includes
include: "/looker/views/core/utilities/*/*.view.lkml"

# Specific includes, order alphabetically
include: "/looker/views/customer_conversations/*"

#case sensistivity
case_sensitive: no

################
#---EXPLORES---#
################


explore: fact_customer_conversation_interactions {
  view_label: "» Customer Conversation Interactions"

  join: fact_customer_conversation_interaction_participants {
    view_label: "Customer Conversation Interaction Participants"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_customer_conversation_interactions.interaction_key} = ${fact_customer_conversation_interaction_participants.interaction_key} ;;
  }

  join: fact_customer_conversation_interaction_user_pairs {
    view_label: "Customer Conversation Interaction User Pairs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_customer_conversation_interactions.interaction_key} = ${fact_customer_conversation_interaction_user_pairs.interaction_key} ;;
  }

}



# VALUE FORMATS
