# view: agents_aggregations {
#   #fields_hidden_by_default: yes
#   sql_table_name: dbt_zendesk_support.zendesk_support_deel__agents_aggregations ;;
#
#
#   dimension: user_id {
#     hidden:  yes
#     primary_key: yes
#     type: number
#     sql: ${TABLE}.user_id ;;
#   }
#
#   dimension: agent_name {
#     type: string
#     sql: ${TABLE}.agent_name ;;
#   }
#
#   dimension: support_team {
#     type: string
#     sql: ${TABLE}.support_team_lead ;;
#   }
#
#
#   dimension_group: date {
#     type: time
#     datatype: timestamp
#     timeframes: [
#       raw,
#       day_of_week,
#       day_of_month,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.date ;;
#   }
#
#   dimension: count_daily_engagement {
#     type: number
#     sql: ${TABLE}.count_daily_engagement ;;
#   }
#
#   dimension: count_daily_pending {
#     type: number
#     sql: ${TABLE}.count_daily_pending ;;
#   }
#
#   dimension: count_daily_on_hold {
#     type: number
#     sql: ${TABLE}.count_daily_hold ;;
#   }
#
#   dimension: count_daily_solved {
#     type: number
#     sql: ${TABLE}.count_daily_solved ;;
#   }
#
#
#   ########### MEASURES #################
#
#   measure: count {
#     type: count
#   }
#
#   measure: total_engagements {
#     type: sum
#     sql:  ${count_daily_engagement} ;;
#   }
#
#   measure: total_solved {
#     type: sum
#     sql:  ${count_daily_solved} ;;
#   }
#
#   measure: total_on_hold {
#     type: sum
#     sql:  ${count_daily_on_hold} ;;
#   }
#
#   measure: total_pending {
#     type: sum
#     sql:  ${count_daily_pending} ;;
#   }
#
#   measure: avg_engagements {
#     type: average
#     sql:  ${count_daily_engagement} ;;
#   }
#
#   measure: median_engagements {
#     type: median
#     sql:  ${count_daily_engagement} ;;
#   }
# }
