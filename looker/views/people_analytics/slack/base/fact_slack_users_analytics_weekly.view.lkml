view: fact_slack_users_analytics_weekly {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_slack_deel.fact_slack_users_analytics_weekly
   -- if prod -- people_analytics.dbt_slack_deel.fact_slack_users_analytics_weekly
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:10/17/24;;
## Updated date:10/17/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The unique key is built from the week and user id columns"
  }

  dimension: original_email {
    type: string
    sql: ${TABLE}.original_email ;;
    description: "The first e-mail that user used to log in Slack"
  }

  dimension: current_email {
    type: string
    sql: ${TABLE}.current_email ;;
    description: "The current e-mail that user uses to log in Slack"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "The canonical, organization-wide user ID this row concerns"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

  dimension: location {
    type: string
    sql: ${TABLE}.location ;;
    description: "Employment country"
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker manager"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: week {
    type: date
    sql: ${TABLE}.week ;;
    description: "The first day of the week related to the row"
  }

  dimension: total_channel_msg {
    type: number
    sql: ${TABLE}.total_channel_msg ;;
    description: "Total messages posted by the user in private channels and public channels in the week, not including direct messages"
  }

  dimension: total_files_sent {
    type: number
    sql: ${TABLE}.total_files_sent ;;
    description: "Total files uploaded by the user in the week"
  }

  dimension: total_messages_sent {
    type: number
    sql: ${TABLE}.total_messages_sent ;;
    description: "Total messages posted by the user in the week to all message and conversation types, whether public, private, multi-person direct message, etc."
  }

  dimension: total_reactions {
    type: number
    sql: ${TABLE}.total_reactions ;;
    description: "Total reactions added to any message type in any conversation type by the user in the week. Removing reactions is not included. This metric is not de-duplicated by message—if a user adds 3 different reactions to a single message, we will report 3 reactions"
  }

  dimension: total_searches {
    type: number
    sql: ${TABLE}.total_searches ;;
    description: "The number of searches this user performed in Slack in the week"
  }

  dimension: total_slack_calls {
    type: number
    sql: ${TABLE}.total_slack_calls ;;
    description: "Total number of Slack calls made or joined in the week, excluding any calls using third party software besides Slack calls"
  }

  dimension: total_huddles {
    type: number
    sql: ${TABLE}.total_huddles ;;
    description: "Total number of Slack Huddles made or joined in the week"
  }

  dimension: total_calls_count {
    type: number
    sql: ${TABLE}.total_calls_count ;;
    description: "Total number of calls made or joined in the week, including Huddles, Slack native calls and calls made using third party software besides Slack calls"
  }

  dimension: total_active_days {
    type: number
    sql: ${TABLE}.total_active_days ;;
    description: "The count of how many days the user has posted a message or read at least one channel or direct message in the week"
  }

  dimension: has_used_android {
    type: yesno
    sql: ${TABLE}.has_used_android ;;
    description: "Boolean to indicate if user has posted a message or read at least one channel or direct message in the week via the Slack Android App"
  }

  dimension: has_used_apps {
    type: yesno
    sql: ${TABLE}.has_used_apps ;;
    description: "Returns true when this member has interacted with a Slack app or custom integration in the week, or if such an app or integration has performed an action on the user's behalf, such as updating their custom status"
  }

  dimension: has_used_desktop {
    type: yesno
    sql: ${TABLE}.has_used_desktop ;;
    description: "Boolean to indicate if user has posted a message or read at least one channel or direct message in the week via the Slack Desktop App"
  }

  dimension: has_used_ios {
    type: yesno
    sql: ${TABLE}.has_used_ios ;;
    description: "Boolean to indicate if user has posted a message or read at least one channel or direct message in the week via the Slack iOS App"
  }

  dimension: has_used_slack_connect {
    type: yesno
    sql: ${TABLE}.has_used_slack_connect ;;
    description: "Returns true when the member is considered active on Slack Connect, in that they've read or posted a message to a channel or direct message shared with at least one external workspace in the week"
  }

  dimension: has_used_workflows {
    type: yesno
    sql: ${TABLE}.has_used_workflows ;;
    description: "Returns true when this member has interacted with at least one workflow in the week"
  }

  dimension: was_billable_seat {
    type: yesno
    sql: ${TABLE}.was_billable_seat ;;
    description: "User is classified as a billable user (included in the bill) for invoiced customers in the weel."
  }

  dimension: was_guest {
    type: yesno
    sql: ${TABLE}.was_guest ;;
    description: "User is classified as a guest (not a full workspace member) in the week"
  }

  dimension: avg_daily_messages {
    type: number
    sql: ${TABLE}.avg_daily_messages ;;
    description: "The number of total messages sent in the week divided by the total active days in that week"
  }

  dimension: was_never_claimed {
    type: yesno
    sql: ${TABLE}.was_never_claimed ;;
    description: "If the user has never signed in to any workspace within the grid organization"
  }

#}

}
