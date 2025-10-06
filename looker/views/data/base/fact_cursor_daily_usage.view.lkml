view: fact_cursor_daily_usage {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fact_cursor_daily_usage
   -- if prod -- analytics.data_internal.fact_cursor_daily_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'SIMON_CHAMI' ;;
## Created date:09/17/25;;
## Updated date:09/17/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cursor_daily_usage_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.cursor_daily_usage_id ;;
    description: "Unique key combining user_id and date"
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "User email address"
  }

  dimension: client_version {
    type: string
    sql: ${TABLE}.client_version ;;
    description: "Cursor version"
  }

  dimension: most_used_model {
    type: string
    sql: ${TABLE}.most_used_model ;;
    description: "Most frequent AI model"
  }

  dimension: most_used_file_extension_for_tabs {
    type: string
    sql: ${TABLE}.most_used_file_extension_for_tabs ;;
    description: "Most used file extension for tab completions"
  }

  dimension: most_used_file_extension_for_applies {
    type: string
    sql: ${TABLE}.most_used_file_extension_for_applies ;;
    description: "Most used file extension for apply operations"
  }

  dimension: composer_requests {
    type: number
    group_label: "Requests by Feature"
    sql: ${TABLE}.composer_requests ;;
    description: "Composer requests"
  }

  dimension: chat_requests {
    type: number
    group_label: "Requests by Feature"
    sql: ${TABLE}.chat_requests ;;
    description: "Chat requests"
  }

  dimension: agent_requests {
    type: number
    group_label: "Requests by Feature"
    sql: ${TABLE}.agent_requests ;;
    description: "Agent requests"
  }

  dimension: cmdk_usages {
    type: number
    group_label: "Requests by Feature"
    sql: ${TABLE}.cmdk_usages ;;
    description: "Command palette (Cmd+K) uses"
  }

  dimension: bugbot_usages {
    type: number
    group_label: "Requests by Feature"
    sql: ${TABLE}.bugbot_usages ;;
    description: "Bug detection uses"
  }

  dimension: total_requests {
    type: number
    group_label: "Requests by Feature"
    sql: ${TABLE}.total_requests ;;
    description: "Total requests across all features (composer + chat + agent + cmdk + bugbot)"
  }

  dimension: api_key_reqs {
    type: number
    group_label: "Requests by Payment Type"
    sql: ${TABLE}.api_key_reqs ;;
    description: "API key requests"
  }

  dimension: usage_based_reqs {
    type: number
    group_label: "Requests by Payment Type"
    sql: ${TABLE}.usage_based_reqs ;;
    description: "Pay-per-use requests"
  }

  dimension: subscription_included_reqs {
    type: number
    group_label: "Requests by Payment Type"
    sql: ${TABLE}.subscription_included_reqs ;;
    description: "Subscription requests"
  }

  dimension: total_applies {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.total_applies ;;
    description: "Apply operations"
  }

  dimension: total_accepts {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.total_accepts ;;
    description: "Accepted suggestions"
  }

  dimension: total_rejects {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.total_rejects ;;
    description: "Rejected suggestions"
  }

  dimension: acceptance_rate {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.acceptance_rate ;;
    description: "Ratio of accepted suggestions to total applies"
  }

  dimension: total_completion_suggestions {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.total_completion_suggestions ;;
    description: "Total tab completions shown"
  }

  dimension: total_accepted_completion_suggestions {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.total_accepted_completion_suggestions ;;
    description: "Total accepted tab completions"
  }

  dimension: acceptance_rate_for_completion_suggestions {
    type: number
    group_label: "AI Suggestions"
    sql: ${TABLE}.acceptance_rate_for_completion_suggestions ;;
    description: "Ratio of accepted tab completions to total tab completions shown"
  }

  dimension: lines_added_with_ai {
    type: number
    group_label: "Lines Changed"
    sql: ${TABLE}.lines_added_with_ai ;;
    description: "Lines added from accepted AI suggestions"
  }

  dimension: lines_deleted_with_ai {
    type: number
    group_label: "Lines Changed"
    sql: ${TABLE}.lines_deleted_with_ai ;;
    description: "Lines deleted from accepted AI suggestions"
  }

  dimension: lines_changed_with_ai {
    type: number
    group_label: "Lines Changed"
    sql: ${TABLE}.lines_changed_with_ai ;;
    description: "Total lines changed with AI (added + deleted)"
  }

  dimension: total_lines_added {
    type: number
    group_label: "Lines Changed"
    sql: ${TABLE}.total_lines_added ;;
    description: "Lines of code added"
  }

  dimension: total_lines_deleted {
    type: number
    group_label: "Lines Changed"
    sql: ${TABLE}.total_lines_deleted ;;
    description: "Lines of code deleted"
  }

  dimension: total_lines_changed {
    type: number
    group_label: "Lines Changed"
    sql: ${TABLE}.total_lines_changed ;;
    description: "Total lines changed (added + deleted)"
  }

  dimension: ai_lines_changed_rate {
    type: number
    group_label: "Lines Changed"
    value_format_name: percent_2
    sql: ${TABLE}.ai_lines_changed_rate ;;
    description: "Ratio of AI-accepted lines changed to total lines changed"
  }

  dimension: ai_lines_added_rate {
    type: number
    group_label: "Lines Changed"
    value_format_name: percent_2
    sql: ${TABLE}.ai_lines_added_rate ;;
    description: "Ratio of AI-accepted lines added to total lines added"
  }

  dimension: ai_lines_deleted_rate {
    type: number
    group_label: "Lines Changed"
    value_format_name: percent_2
    sql: ${TABLE}.ai_lines_deleted_rate ;;
    description: "Ratio of AI-accepted lines deleted to total lines deleted"
  }

  dimension: ai_usage_30day_rolling_sum {
    type: number
    group_label: "User"
    sql: ${TABLE}.ai_usage_30day_rolling_sum ;;
    description: "30-day rolling sum of AI-accepted lines added and deleted"
  }

  dimension: ai_usage_30day_percentile_rank {
    type: string
    group_label: "User"
    value_format_name: decimal_2
    sql: ${TABLE}.ai_usage_30day_percentile_rank ;;
    description: "Percentile rank (0-1) of user's 30-day rolling AI usage compared to all users on the same date"
  }

  dimension: cumulative_users_ever_active {
    type: number
    hidden: yes
    sql: ${TABLE}.cumulative_users_ever_active ;;
    description: "Distinct number of users that have been active on Cursor up to the date"
  }

  dimension: new_users_on_date {
    type: number
    hidden: yes
    sql: ${TABLE}.new_users_on_date ;;
    description: "Number of users that are active for the first time on the given usage date"
  }

  dimension_group: usage_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.usage_date ;;
    description: "Usage date."
  }

#}

}
