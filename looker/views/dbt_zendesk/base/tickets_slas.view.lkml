# view: tickets_slas{
#   view_label: "Tickets SLAs Status"
#   derived_table: {
#     sql: select ((t.created_at-CURRENT_TIMESTAMP) - tickets_slas_policy_metrics_history.metric) as sla_kpi
#       from "ANALYTICS"."DBT_ZENDESK_SUPPORT"."ZD_TICKETS" t
#       left join "ANALYTICS"."DBT_ZENDESK_SUPPORT"."ZD_TICKETS_SLA_POLICY" ts on ts.ticket_id = t.id
#       left join "ANALYTICS"."DBT_ZENDESK_SUPPORT"."ZD_SLA_POLICY_METRIC_HISTORY" sp on sp.sla_policy_id = ts.sla_policy_id;;
#   }
#
#   dimension: sla_kpi {
#     type: number
#     sql: ${TABLE}."sla_kpi" ;;
#   }
#
#   dimension: sla_status {
#     type: string
#     sql: case when ${sla_kpi} >= 0 THEN 'OK'
#               when ${sla_kpi} < 0 THEN 'Overdue'
#               else null end;;
#     description: "Sla Status"
#   }
#
#   dimension: ticket_id {
#     type: number
#     sql: ${TABLE}."ticket_id" ;;
#   }
#
#   measure: count {
#     type: count
#     drill_fields: [sla_kpi]
#   }
#
#   set: detail {
#     fields: [ticket_id, sla_kpi]
#   }
# }
