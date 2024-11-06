connection: "snowflake_analytics"

# Source schema includes
include: "@{front_PATH}/*/*.view.lkml"


# Specific other schemas includes, order alphabetically




################
#---EXPLORES---#
################

explore: front_deel__messages {
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/dbt_front/explore_messages.md"
  label: "Messages"
  view_label: "» Front Messages"
  join: front_deel__conversations {
    view_label: "Front Conversations"
    type: left_outer
    sql_on: ${front_deel__messages.conversation_id} = ${front_deel__conversations.conversation_id} ;;
    relationship: many_to_one
  }
  join: front_deel__teammates {
    view_label: "Message Author Team Member"
    type: left_outer
    sql_on: ${front_deel__teammates.teammate_id} = ${front_deel__messages.author_id} ;;
    relationship: many_to_one
  }
  join: conversation_assignee {
    from: front_deel__teammates
    view_label: "Conversation Team Member"
    type: left_outer
    sql_on: ${front_deel__teammates.teammate_id} = coalesce(${front_deel__conversations.teammate_id}, ${front_deel__conversations.most_frequent_message_author_id}) ;;
    relationship: many_to_one
  }
  join: front_deel__onboarding_cases {
    view_label: "Front Onboarding Cases"
    type: left_outer
    sql_on: ${front_deel__messages.onboarding_case_id} = ${front_deel__onboarding_cases.onboarding_case_id} ;;
    relationship: many_to_one
  }
}
