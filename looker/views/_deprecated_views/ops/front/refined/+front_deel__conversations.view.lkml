#include: "../base/front_deel__conversations.view.lkml"
#view: +front_deel__conversations {
#
###################
##---VIEW ADMIN---#
###################
#
### Owner: Hannah Webb
#
### Created date: 2024-02-19
#
### Updated date: 2024-02-20
#
### Description: Extends base conversations view.
#
###################
##---PARAMETERS---#
###################
#
##{ -- this enables to expand/collapse the code inside
#
#  parameter: timeframe_picker {
#    label: "Date Aggregation"
#    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations #(Date, Week, Month, etc)"
#    type: string
#    allowed_value: { value: "Date" }
#    allowed_value: { value: "Week" }
#    allowed_value: { value: "Month" }
#    allowed_value: { value: "Quarter" }
#    default_value: "Date"
#  }
#
##}
#
#############
##---SETS---#
#############
#
##{
#  set: conversation_details {
#    fields: [conversation_id, conversation_created_at_time, conversation_recipient, inbound_message_count, #outbound_message_count]
#  }
##}
#
##########################
##---CUSTOM DIMENSIONS---#
##########################
#
##{
#
#  dimension: is_gsc_onboarding_inbox {
#    type: yesno
#    sql: contains(lower(${conversation_inbox_names}), 'onboarding') or contains(lower#(${conversation_inbox_names}), 'beta app') ;;
#    description: "Is the conversation in a GSC Onboarding inbox (Onboarding or Beta App)?"
#  }
#
#  dimension: dynamic_timeframe_conversation_created_at {
#    sql:
#    case
#      when {% parameter timeframe_picker %} = 'Date' then to_char(${conversation_created_at_date})
#      when {% parameter timeframe_picker %} = 'Week' then to_char(${conversation_created_at_week})
#      when {% parameter timeframe_picker %} = 'Month' then to_char(${conversation_created_at_month})
#      when {% parameter timeframe_picker %} = 'Quarter' then to_char(${conversation_created_at_quarter})
#    end ;;
#  }
#
##}
#
##################
##--- MEASURES ---#
##################
#
##{
#
#  measure: count {
#    hidden: no
#    type: count
#    drill_fields: [conversation_details*]
#    description: "Aggregates number of conversations."
#  }
#
#  measure: unique_conversation_count {
#    type: count_distinct
#    sql: ${conversation_id} ;;
#    drill_fields: [conversation_details*]
#    description: "Number of unique conversations based on distinct conversation IDs."
#  }
#
##########################################
##---DUMMY MEASURES - FOR DRILL DOWN SETS---#
##########################################
#
##{
##}
#
#}
#
