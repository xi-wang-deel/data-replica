# #include: "tickets_slas_policy.view.lkml"
 #
 #
 #view: tickets_slas_policy {
 #  sql_table_name: dbt_zendesk_support.zd_tickets_sla_policy;;
 #
 #  dimension: ticket_id {
 #    sql: ${TABLE}.ticket_id ;;
 #  }
 #
 #  dimension: sla_policy_id {
 #    type: string
 #    sql: ${TABLE}.sla_policy_id ;;
 #  }
 #}
