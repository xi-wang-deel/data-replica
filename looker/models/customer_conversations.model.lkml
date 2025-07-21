connection: "snowflake_analytics"

# Standard includes
include: "/looker/views/core/utilities/*/*.view.lkml"

# Specific includes, order alphabetically
include: "/looker/views/customer_conversations/fact_customer_conversation_interactions.view.lkml"


################
#---EXPLORES---#
################


explore: fact_customer_conversation_interactions {
  view_label: "» Customer Conversation Interactions"
}

# VALUE FORMATS
