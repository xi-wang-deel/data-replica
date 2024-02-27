include: "/looker/views/dbt_front/base/front_deel__messages.view.lkml"
view: +front_deel__messages {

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
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension_group: time_until_next_outbound_message {
    type: duration
    intervals: [
      second,
      minute,
      hour,
      day
    ]
    label: "Time Until Next Outbound Message is Sent"
    description: "Only relevant for inbound messages: time until next outbound message is sent"
    sql_start: ${message_created_at_time} ;;
    sql_end: ${next_replied_at_time} ;;
  }

  dimension_group: time_since_previous_incoming_message {
    type: duration
    intervals: [
      second,
      minute,
      hour,
      day
    ]
    label: "Time Since Previous Incoming Message was Sent"
    description: "Only relevant for outbound messages: time since previous inbound message was sent"
    sql_start: ${previous_incoming_message_at_time} ;;
    sql_end: ${message_created_at_time} ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
