include: "../base/slack_deel__public_channels_daily_activity.view.lkml"


view: +slack_deel__public_channels_daily_activity {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/24/24;;
## Updated date:09/24/24;;
## Description:'Extends Base View'


##################
#------SETS------#
##################

#{

  set: count_detail {
    fields: [channel_activity_date_date, slack_channel_id, channel_name, is_cs_support_channel, organization_id, organization_name, sum_total_members_count,
            sum_messages_posted_count, sum_messages_posted_by_members_count, sum_reactions_added_count,
            sum_members_who_viewed_count
    ]
  }

  set: sum_detail {
    fields: [channel_activity_date_date, slack_channel_id, channel_name, is_cs_support_channel, organization_id, organization_name
    ]
  }

#}

##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

  dimension: dynamic_timeframe_activity_date {
    label: "Channel Activity Dynamic Timeframe"
    group_label: "2 - Channel Activity Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${channel_activity_date_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${channel_activity_date_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${channel_activity_date_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${channel_activity_date_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field calendar_date. Insert the Timeframe Aggregation Filter to make it work"
  }

  dimension: dynamic_timeframe_created {
    label: "Channel Created Dynamic Timeframe"
    group_label: "2 - Channel Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${channel_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${channel_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${channel_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${channel_created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field Created_At. Insert the Timeframe Aggregation Filter to make it work"
  }

  dimension: dynamic_timeframe_last_active {
    label: "Channel Last Active"
    group_label: "2 - Channel Last Active At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${channel_last_active_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${channel_last_active_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${channel_last_active_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${channel_last_active_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field last_active_at. Insert the Timeframe Aggregation Filter to make it work"
  }

  #}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{

  dimension: is_channel_active_flag {
    label: "Is Channel Active?"
    group_label: "4 - Channel Details"
    type: yesno
    sql: ${messages_posted_count} > 0 ;;
    description: "Flags the channel as inactive if no messages were posted."
  }


 #}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [count_detail*]
  }

  measure: count_distinct_channels {
    label: "Count Distinct Channels"
    group_label: "1 - Channel Details"
    hidden: no
    type: count_distinct
    sql: ${slack_channel_id} ;;
    drill_fields: [count_detail*]
  }

  measure: sum_total_members_count {
    label: "Total Members #"
    group_label: "3 - Members Details"
    type: sum
    sql: ${total_members_count} ;;
    drill_fields: [sum_detail*, sum_total_members_count]
    description: "Measure for the Number of Total Members Count"
  }

  measure: sum_full_members_count {
    label: "Full Members #"
    group_label: "3 - Members Details"
    type: sum
    sql: ${full_members_count} ;;
    drill_fields: [sum_detail*, sum_full_members_count]
    description: "Measure for the Number of Total Full Members Count"
  }

  measure: sum_guests_members_count {
    label: "Guests Members #"
    group_label: "3 - Members Details"
    type: sum
    sql: ${guest_members_count} ;;
    drill_fields: [sum_detail*, sum_guests_members_count]
    description: "Measure for the Number of Total Guests Members Count"
  }

  measure: sum_messages_posted_count {
    label: "Messages Posted #"
    group_label: "4 - Messages Details"
    type: sum
    sql: ${messages_posted_count} ;;
    drill_fields: [sum_detail*, sum_messages_posted_count]
    description: "Measure for the Number of Total Messages Posted Count"
  }

  measure: sum_messages_posted_by_members_count {
    label: "Messages Posted by Members #"
    group_label: "4 - Messages Details"
    type: sum
    sql: ${messages_posted_by_members_count} ;;
    drill_fields: [sum_detail*, sum_messages_posted_by_members_count]
    description: "Measure for the Number of Total Messages Posted by Members Count"
  }

  measure: sum_members_who_viewed_count {
    label: "Members who Viewed #"
    group_label: "4 - Messages Details"
    type: sum
    sql: ${members_who_viewed_count} ;;
    drill_fields: [sum_detail*, sum_members_who_viewed_count]
    description: "Measure for the Number of Total Members Who Viewed Count"
  }

  measure: sum_reactions_added_count {
    label: "Reactions Added #"
    group_label: "4 - Messages Details"
    type: sum
    sql: ${reactions_added_count} ;;
    drill_fields: [sum_detail*, sum_reactions_added_count]
    description: "Measure for the Total number of reactions added to messages in the Slack channel"
  }

  measure: avg_total_members_count {
    label: "Average Total Members"
    group_label: "3 - Members Details"
    type: average
    value_format: "0.0"
    sql: ${total_members_count} ;;
    drill_fields: [sum_detail*, avg_total_members_count]
    description: "Measure for the Average Number of Total Members Count"
  }

  measure: avg_full_members_count {
    label: "Average Full Members"
    group_label: "3 - Members Details"
    type: average
    value_format: "0.0"
    sql: ${full_members_count} ;;
    drill_fields: [sum_detail*, avg_full_members_count]
    description: "Measure for the Average Number of Total Full Members Count"
  }

  measure: avg_guests_members_count {
    label: "Average Guests Members"
    group_label: "3 - Members Details"
    type: average
    value_format: "0.0"
    sql: ${guest_members_count} ;;
    drill_fields: [sum_detail*, avg_guests_members_count]
    description: "Measure for the Average Number of Total Guests Members Count"
  }

  measure: avg_messages_posted_count {
    label: "Average Messages Posted"
    group_label: "4 - Messages Details"
    type: average
    value_format: "0.0"
    sql: ${messages_posted_count} ;;
    drill_fields: [sum_detail*, avg_messages_posted_count]
    description: "Measure for the Average Number of Total Messages Posted Count"
  }

  measure: avg_messages_posted_by_members_count {
    label: "Average Messages Posted by Members"
    group_label: "4 - Messages Details"
    type: average
    value_format: "0.0"
    sql: ${messages_posted_by_members_count} ;;
    drill_fields: [sum_detail*, avg_messages_posted_by_members_count]
    description: "Measure for the Average Number of Total Messages Posted by Members Count"
  }

  measure: avg_members_who_viewed_count {
    label: "Average Members who Viewed"
    group_label: "4 - Messages Details"
    type: average
    value_format: "0.0"
    sql: ${members_who_viewed_count} ;;
    drill_fields: [sum_detail*, avg_members_who_viewed_count]
    description: "Measure for the Average Number of Members Who Viewed Count"
  }

  measure: avg_reactions_added_count {
    label: "Average Reactions Added"
    group_label: "4 - Messages Details"
    type: average
    value_format: "0.0"
    sql: ${reactions_added_count} ;;
    drill_fields: [sum_detail*, avg_reactions_added_count]
    description: "Measure for the Average Number of Reactions Added to Messages"
  }

  measure: median_total_members_count {
    label: "Median Total Members"
    group_label: "3 - Members Details"
    type: median
    sql: ${total_members_count} ;;
    drill_fields: [sum_detail*, median_total_members_count]
    description: "Measure for the Median Number of Total Members Count"
  }

  measure: median_full_members_count {
    label: "Median Full Members"
    group_label: "3 - Members Details"
    type: median
    sql: ${full_members_count} ;;
    drill_fields: [sum_detail*, median_full_members_count]
    description: "Measure for the Median Number of Total Full Members Count"
  }

  measure: median_guests_members_count {
    label: "Median Guests Members"
    group_label: "3 - Members Details"
    type: median
    sql: ${guest_members_count} ;;
    drill_fields: [sum_detail*, median_guests_members_count]
    description: "Measure for the Median Number of Total Guests Members Count"
  }

  measure: median_messages_posted_count {
    label: "Median Messages Posted"
    group_label: "4 - Messages Details"
    type: median
    sql: ${messages_posted_count} ;;
    drill_fields: [sum_detail*, median_messages_posted_count]
    description: "Measure for the Median Number of Total Messages Posted Count"
  }

  measure: median_messages_posted_by_members_count {
    label: "Median Messages Posted by Members"
    group_label: "4 - Messages Details"
    type: median
    sql: ${messages_posted_by_members_count} ;;
    drill_fields: [sum_detail*, median_messages_posted_by_members_count]
    description: "Measure for the Median Number of Total Messages Posted by Members Count"
  }

  measure: median_members_who_viewed_count {
    label: "Median Members who Viewed"
    group_label: "4 - Messages Details"
    type: median
    sql: ${members_who_viewed_count} ;;
    drill_fields: [sum_detail*, median_members_who_viewed_count]
    description: "Measure for the Median Number of Members Who Viewed Count"
  }

  measure: median_reactions_added_count {
    label: "Median Reactions Added"
    group_label: "4 - Messages Details"
    type: median
    sql: ${reactions_added_count} ;;
    drill_fields: [sum_detail*, median_reactions_added_count]
    description: "Measure for the Median Number of Reactions Added to Messages"
  }


 #}

   }
