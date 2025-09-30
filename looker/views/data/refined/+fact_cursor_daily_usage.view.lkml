include: "../base/fact_cursor_daily_usage.view.lkml"

view: +fact_cursor_daily_usage {

  ##################
  #---DIMENSIONS---#
  ##################

  dimension: user_ai_usage_category {
    type: string
    sql: case
          when ${ai_usage_30day_percentile_rank} <= 0.25 then '4. Bottom 25%'
          when ${ai_usage_30day_percentile_rank} <= 0.5 then '3. Between 25-50%'
          when ${ai_usage_30day_percentile_rank} <= 0.75 then '2. Between 50-75%'
          else '1. Top 25%'
        end ;;
    description: "Percentile rank of user's 30-day rolling AI usage compared to all users on the same date"
  }

  ##################
  #---MEASURES---#
  ##################

  measure: cumulative_users_ever_active_measure {
    type: max
    label: "Cumulative Users Ever Active"
    sql: ${cumulative_users_ever_active} ;;
    description: "Distinct users ever active up to the usage date"
  }

  measure: new_users_on_date_measure {
    type: max
    label: "New Users on Date"
    sql: ${new_users_on_date} ;;
    description: "Number of new users on the usage date"
  }

  measure: total_composer_requests {
    type: sum
    group_label: "Requests by Feature"
    sql: ${composer_requests} ;;
    description: "Total composer requests"
  }

  measure: total_chat_requests {
    type: sum
    group_label: "Requests by Feature"
    sql: ${chat_requests} ;;
    description: "Total chat requests"
  }

  measure: total_agent_requests {
    type: sum
    group_label: "Requests by Feature"
    sql: ${agent_requests} ;;
    description: "Total agent requests"
  }

  measure: total_cmdk_usages {
    type: sum
    group_label: "Requests by Feature"
    sql: ${cmdk_usages} ;;
    description: "Total command palette (Cmd+K) uses"
  }

  measure: total_bugbot_usages {
    type: sum
    group_label: "Requests by Feature"
    sql: ${bugbot_usages} ;;
    description: "Total bug detection uses"
  }

  measure: sum_total_requests {
    type: sum
    sql: ${total_requests} ;;
    description: "Total requests across all features"
  }

  measure: total_api_key_reqs {
    type: sum
    group_label: "Requests by Payment Type"
    sql: ${api_key_reqs} ;;
    description: "Total API key requests"
  }

  measure: total_usage_based_reqs {
    type: sum
    group_label: "Requests by Payment Type"
    sql: ${usage_based_reqs} ;;
    description: "Total pay-per-use requests"
  }

  measure: total_subscription_included_reqs {
    type: sum
    group_label: "Requests by Payment Type"
    sql: ${subscription_included_reqs} ;;
    description: "Total subscription requests"
  }

  measure: sum_total_applies {
    type: sum
    group_label: "AI Suggestions"
    sql: ${total_applies} ;;
    description: "Total apply operations"
  }

  measure: sum_total_accepts {
    type: sum
    group_label: "AI Suggestions"
    sql: ${total_accepts} ;;
    description: "Total accepted suggestions"
  }

  measure: sum_total_rejects {
    type: sum
    group_label: "AI Suggestions"
    sql: ${total_rejects} ;;
    description: "Total rejected suggestions"
  }

  measure: sum_total_completion_suggestions {
    type: sum
    group_label: "AI Suggestions"
    sql: ${total_completion_suggestions} ;;
    description: "Total tab completions shown"
  }

  measure: sum_total_accepted_completion_suggestions {
    type: sum
    group_label: "AI Suggestions"
    sql: ${total_accepted_completion_suggestions} ;;
    description: "Total accepted tab completions"
  }

  measure: sum_total_lines_added_with_ai {
    type: sum
    group_label: "Lines Changed"
    sql: ${lines_added_with_ai} ;;
    description: "Total lines added from accepted AI suggestions"
  }

  measure: sum_total_lines_deleted_with_ai {
    type: sum
    group_label: "Lines Changed"
    sql: ${lines_deleted_with_ai} ;;
    description: "Total lines deleted from accepted AI suggestions"
  }

  measure: sum_total_lines_changed_with_ai {
    type: sum
    group_label: "Lines Changed"
    sql: ${lines_changed_with_ai} ;;
    description: "Total lines changed with AI (added + deleted)"
  }

  measure: sum_total_lines_added {
    type: sum
    group_label: "Lines Changed"
    sql: ${total_lines_added} ;;
    description: "Total lines of code added"
  }

  measure: sum_total_lines_deleted {
    type: sum
    group_label: "Lines Changed"
    sql: ${total_lines_deleted} ;;
    description: "Total lines of code deleted"
  }

  measure: sum_total_lines_changed {
    type: sum
    group_label: "Lines Changed"
    sql: ${total_lines_changed} ;;
    description: "Total lines changed (added + deleted)"
  }

  measure: acceptance_rate_measure {
    type: number
    label: "Acceptance Rate for Chat/Agent/Composer"
    group_label: "AI Suggestions"
    value_format_name: percent_2
    sql: ${sum_total_accepts} / nullif(coalesce(${sum_total_accepts}, 0) + coalesce(${sum_total_rejects}, 0), 0) ;;
    description: "Average acceptance rate (accepted suggestions / total suggestions)"
  }

  measure: acceptance_rate_for_completion_suggestions_measure {
    type: number
    label: "Acceptance Rate for Completion Suggestions"
    group_label: "AI Suggestions"
    value_format_name: percent_2
    sql: ${sum_total_accepted_completion_suggestions} / nullif(${sum_total_completion_suggestions}, 0) ;;
    description: "Average acceptance rate for completion suggestions"
  }

  measure: overall_acceptance_rate_measure {
    type: number
    label: "Overall Acceptance Rate"
    group_label: "AI Suggestions"
    value_format_name: percent_2
    sql: (coalesce(${sum_total_accepts}, 0) + coalesce(${sum_total_accepted_completion_suggestions}, 0)) / nullif(coalesce(${sum_total_accepts}, 0) + coalesce(${sum_total_rejects}, 0) + coalesce(${sum_total_completion_suggestions}, 0), 0) ;;
    description: "Average acceptance rate for all AI suggestions"
  }

  measure: ai_lines_changed_rate_measure {
    type: number
    label: "AI Lines Changed Rate"
    group_label: "Lines Changed"
    value_format_name: percent_2
    sql: ${sum_total_lines_changed_with_ai} / nullif(${sum_total_lines_changed}, 0) ;;
    description: "Average ratio of AI-accepted lines changed to total lines changed"
  }

  measure: ai_lines_added_rate_measure {
    type: number
    label: "AI Lines Added Rate"
    group_label: "Lines Changed"
    value_format_name: percent_2
    sql: ${sum_total_lines_added_with_ai} / nullif(${sum_total_lines_added}, 0) ;;
    description: "Average ratio of AI-accepted lines added to total lines added"
  }

  measure: ai_lines_deleted_rate_measure {
    type: number
    label: "AI Lines Deleted Rate"
    group_label: "Lines Changed"
    value_format_name: percent_2
    sql: ${sum_total_lines_deleted_with_ai} / nullif(${sum_total_lines_deleted}, 0) ;;
    description: "Average ratio of AI-accepted lines deleted to total lines deleted"
  }

}