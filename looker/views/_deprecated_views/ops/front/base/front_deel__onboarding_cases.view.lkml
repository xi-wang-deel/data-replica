#view: front_deel__onboarding_cases {
#  sql_table_name:
#   -- if dev -- dev_analytics.ops.front_deel__onboarding_cases
#   -- if prod -- analytics.ops.front_deel__onboarding_cases
#   ;;
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'HANNAH_WEBB' ;;
### Created date:04/09/24;;
### Updated date:04/09/24;;
### Description:' "Front Deel Onboarding Cases" surfaces the workload of the GSC Onboarding team. Each case #can span multiple messages and conversations and therefore has to be identified by a common receiver of the #messages (the person being onboarded or the "case recipient"). Each onboarding case begins with the same #message and ends with the same message, so we use these to flag the open and closing timestamps of the Case#. Messages sent to the case recipient in between this opening and closing message are also assigned to the #same onboarding case. We can use this to determine resolution time of each onboarding case. ';;
#
##}
#
###################
##------SETS------#
###################
#
##{
#
#  set: detail {
#    fields: [
#    ]
#  }
#
##}
#
###################
##---DIMENSIONS---#
###################
#
##{
#
#  dimension: onboarding_case_id {
#    type: string
#    primary_key: yes
#    sql: ${TABLE}.onboarding_case_id ;;
#    description: "For messages related to an onboarding case, unique identifier of the onboarding case. #Formed using 'first_message_in_onboarding_case_id' and 'last_message_in_onboarding_case_id'"
#  }
#
#  dimension: first_message_in_onboarding_case_id {
#    type: string
#    group_label: "Message IDs"
#    sql: ${TABLE}.first_message_in_onboarding_case_id ;;
#    description: "For messages related to an onboarding case, unique identifier of the first message in the #case"
#  }
#
#  dimension: last_message_in_onboarding_case_id {
#    type: string
#    group_label: "Message IDs"
#    sql: ${TABLE}.last_message_in_onboarding_case_id ;;
#    description: "For messages related to an onboarding case, unique identifier of the last message in the #case"
#  }
#
#  dimension: onboarding_case_recipient_email {
#    type: string
#    sql: ${TABLE}.onboarding_case_recipient_email ;;
#    description: "Email address of the person related to the onboarding case"
#  }
#
#  dimension: inbound_message_count {
#    type: number
#    group_label: "Message Counts"
#    sql: ${TABLE}.inbound_message_count ;;
#    description: "Number of inbound messages in the onboarding case"
#  }
#
#  dimension: outbound_message_count {
#    type: number
#    group_label: "Message Counts"
#    sql: ${TABLE}.outbound_message_count ;;
#    description: "Number of outbound messages in the onboarding case"
#  }
#
#  dimension: business_hours_onboarding_case_open_to_closed {
#    type: number
#    group_label: "Total Resolution Time (TRT)"
#    label: "Case Resolution Time (Business Hours)"
#    sql: ${TABLE}.business_hours_onboarding_case_open_to_closed ;;
#    description: "Hours between the first and last message in the onboarding case, excluding weekends"
#  }
#
#  dimension: is_onboarding_case_closed {
#    type: yesno
#    sql: ${TABLE}.is_onboarding_case_closed ;;
#    description: "Boolean to indicate if the onboarding case is closed (the 'closing' message has been sent)"
#  }
#
#  dimension: onboarding_case_visa_type {
#    type: string
#    sql: ${TABLE}.onboarding_case_visa_type ;;
#    description: "Type of visa being handled by the onboarding case that this message is part of. This is #currently one of; 'O-1A', 'O-1B', 'H-1B', 'L-1A', 'L-1B', 'EB-1A', 'EB-1C', 'EB-1', 'EB-2', 'E-3', 'B#-1', 'I-485', 'I-539', 'EAD', 'TN', 'AOS', 'F1 STEM OPT', 'STEM OPT', 'Green Card'."
#  }
#
#  dimension_group: onboarding_case_opened_at {
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.onboarding_case_opened_at ;;
#    description: "Timestamp of when the onboarding case was opened (ie. the first message was sent)"
#  }
#
#  dimension_group: onboarding_case_closed_at {
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.onboarding_case_closed_at ;;
#    description: "Timestamp of when the onboarding case was closed (ie. the last message was sent)"
#  }
#
##}
#
###################
##----MEASURES----#
###################
#
##{
#
#  measure: count {
#    hidden: no
#    type: count
#    drill_fields: [detail*]
#  }
#
##}
#
#}
#
