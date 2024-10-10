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
    html: <a href="https://letsdeel.slack.com/archives/{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Identifier of the slack channel"
  }

  dimension: organization_id {
    label: "Organization ID"
    group_label: "1 - Channel Details"
    type: string
    sql: ${TABLE}.organization_id ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Identifier of the organization in admin"
  }

  dimension: channel_name {
    label: "Channel Name"
    group_label: "1 - Channel Details"
    type: string
    sql: ${TABLE}.channel_name ;;
    html: <a href="https://letsdeel.slack.com/archives/{{ slack_channel_id._value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Name of the Slack channel"
  }

  dimension: organization_name {
    label: "Organization Name"
    group_label: "1 - Channel Details"
    type: string
    sql: ${TABLE}.organization_name ;;
    html: <a href="https://admin.deel.network/organizations/{{ organization_id._value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Name of the organization supported in the Slack channel"
  }

  dimension: slack_node {
    label: "Node"
    group_label: "1 - Channel Details"
    type: string
    sql: ${TABLE}.slack_node ;;
    description: "Node of the Slack channel"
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

  dimension: is_archived_now {
    label: "Is Archived?"
    group_label: "1 - Channel Details"
    type: yesno
    sql: ${TABLE}.is_archived_now ;;
    description: "Indicates if the Slack channel is currently archived (as of right now, regardless of activity date)"
  }

  dimension: is_cs_support_channel {
    label: "Is CS Support Channel?"
    group_label: "1 - Channel Details"
    type: yesno
    sql: ${TABLE}.is_cs_support_channel ;;
    description: "Indicates whether the Slack channel is a Customer Support (CS) channel. A channel is considered a CS support channel if its name starts with 'cs-' and ends with '-deel'."
  }

  dimension: was_active_on_this_day {
    label: "Was Channel Active on this day?"
    group_label: "4 - Channel Details"
    type: yesno
    sql: ${TABLE}.was_active_on_this_day ;;
    description: "This field indicates whether a public channel was active on a specific day. The value is determined by checking the number of messages posted in the channel on that day. If no messages were posted, the channel is flagged as inactive ('No'); otherwise, it is marked as active ('Yes')."
  }

  dimension: was_active_last_30_days {
    label: "Was Channel Active on the last 30 days?"
    group_label: "4 - Channel Details"
    type: yesno
    sql: ${TABLE}.was_active_last_30_days ;;
    description: "This field indicates whether a public channel was active for in the last 30-day period, including the current day. If the channel was inactive for all 30 days, it is flagged as inactive for the period ('No'); otherwise, if at least one day had messages (human or automated messages) it is marked as active ('Yes')."
  }

  dimension: were_members_active_last_30_days {
    label: "Were members Active on the last 30 days?"
    group_label: "4 - Members Details"
    type: yesno
    sql: ${TABLE}.were_members_active_last_30_days ;;
    description: "This field indicates whether members in a public channel were active for in the last 30-day period, including the current day. If the channel was inactive for all 30 days, it is flagged as inactive for the period ('No'); otherwise, if at least one day had messages it is marked as active ('Yes')."
  }

  dimension_group: channel_activity_date {
    label: "Channel Activity"
    group_label: "2 - Channel Activity Timeframes"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.channel_activity_date ;;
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
