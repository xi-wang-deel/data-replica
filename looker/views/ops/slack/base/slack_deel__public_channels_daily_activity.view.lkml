view: slack_deel__public_channels_daily_activity {
  sql_table_name:
   -- if dev -- @{dev_DATABASE}.@{slack_SCHEMA}.slack_deel__public_channels_daily_activity
   -- if prod -- @{prod_DATABASE}.@{slack_SCHEMA}.slack_deel__public_channels_daily_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/24/24;;
## Updated date:09/24/24;;
## Description:'Table with daily messages sent through public slack channels, daily used by operations to manage messages volumes in channels shared with clients.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    label: "Primary Key"
    group_label: "1 - Channel Details"
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
  }

  dimension: slack_channel_id {
    label: "Channel ID"
    group_label: "1 - Channel Details"
    type: string
    sql: ${TABLE}.slack_channel_id ;;
    description: "Identifier of the slack channel"
  }

  dimension: channel_name {
    label: "Channel Name"
    group_label: "1 - Channel Details"
    type: string
    sql: ${TABLE}.channel_name ;;
    description: "Name of the Slack channel"
  }

  dimension: total_members_count {
    label: "Total Members #"
    group_label: "3 - Members Details"
    type: number
    sql: ${TABLE}.total_members_count ;;
    description: "Total number of members in the Slack channel"
  }

  dimension: full_members_count {
    label: "Full Members #"
    group_label: "3 - Members Details"
    type: number
    sql: ${TABLE}.full_members_count ;;
    description: "Total number of full members in the Slack channel"
  }

  dimension: guest_members_count {
    label: "Guests Members #"
    group_label: "3 - Members Details"
    type: number
    sql: ${TABLE}.guest_members_count ;;
    description: "Total number of guest members in the Slack channel"
  }

  dimension: messages_posted_count {
    label: "Messages Posted #"
    group_label: "4 - Messages Details"
    type: number
    sql: ${TABLE}.messages_posted_count ;;
    description: "Total number of messages posted in the Slack channel"
  }

  dimension: messages_posted_by_members_count {
    label: "Messages Posted by Members #"
    group_label: "4 - Messages Details"
    type: number
    sql: ${TABLE}.messages_posted_by_members_count ;;
    description: "Total number of messages posted by members in the Slack channel"
  }

  dimension: members_who_viewed_count {
    label: "Members who Viewed #"
    group_label: "4 - Messages Details"
    type: number
    sql: ${TABLE}.members_who_viewed_count ;;
    description: "Number of members who viewed messages in the Slack channel"
  }

  dimension: reactions_added_count {
    label: "Reactions Added #"
    group_label: "4 - Messages Details"
    type: number
    sql: ${TABLE}.reactions_added_count ;;
    description: "Total number of reactions added to messages in the Slack channel"
  }

  dimension: is_externally_shared {
    label: "Is Externally Shared?"
    group_label: "1 - Channel Details"
    type: yesno
    sql: ${TABLE}.is_externally_shared ;;
    description: "Indicates if the Slack channel is shared externally"
  }

  dimension: is_org_shared {
    label: "Is Org Shared?"
    group_label: "1 - Channel Details"
    type: yesno
    sql: ${TABLE}.is_org_shared ;;
    description: "Indicates if the Slack channel is shared across the organization"
  }

  dimension: is_cs_support_channel {
    label: "Is CS Support Channel?"
    group_label: "1 - Channel Details"
    type: yesno
    sql: ${TABLE}.is_cs_support_channel ;;
    description: "Indicates whether the Slack channel is a Customer Support (CS) channel. A channel is considered a CS support channel if its name starts with 'cs-' and ends with '-deel'."
  }

  dimension_group: calendar_date {
    label: "Channel Activity"
    group_label: "2 - Channel Activity Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.calendar_date ;;
    description: "The calendar date associated with the data"
  }

  dimension_group: channel_created_at {
    label: "Channel Created"
    group_label: "2 - Channel Created At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.channel_created_at ;;
    description: "Timestamp of when the Slack channel was created"
  }

  dimension_group: channel_last_active_at {
    label: "Channel Last Active"
    group_label: "2 - Channel Last Active At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.channel_last_active_at ;;
    description: "Timestamp of when the Slack channel was last active"
  }

#}

}
