# include: "tickets_slas_policy_metrics_history.view.lkml"
#
#
# view: tickets_slas_policy_metrics_history {
#   sql_table_name: dbt_zendesk_support.zd_sla_policy_metric_history ;;
#
#
#   dimension: sla_policy_id {
#     type: string
#     sql: ${TABLE}.sla_policy_id ;;
#   }
#
#   dimension: priority {
#     type: string
#     sql: ${TABLE}.priority ;;
#   }
#
#   dimension: metric {
#     type: string
#     # hidden: yes
#     sql: ${TABLE}.metric ;;
#   }
#
#   dimension: target {
#     type: number
#     # hidden: yes
#     sql: ${TABLE}.target ;;
#   }
#
# }
