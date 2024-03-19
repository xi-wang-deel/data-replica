include: "/looker/views/dbt_front/base/front_deel__conversations.view.lkml"
view: +front_deel__conversations {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb

## Created date: 2024-02-19

## Updated date: 2024-02-20

## Description: What is the purpose of this view?

##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
  set: conversation_details {
    fields: [conversation_id, conversation_created_at_time, conversation_recipient, inbound_message_count, outbound_message_count]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_in_onboarding_inbox {
    type: yesno
    sql: contains(lower(${conversation_inbox_names}), 'onboarding');;
    description: "Is the conversation in the Onboarding inbox?"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: unique_conversation_count {
    type: count_distinct
    sql: ${conversation_id} ;;
    drill_fields: [conversation_details*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
