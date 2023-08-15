include: "tickets_tag.view.lkml"


view: tickets_tag {
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets_tag ;;

  dimension: pk {
    hidden: yes
    primary_key: yes
    sql: concat (${tag} , cast(${ticket_id} as string)) ;;
  }

  dimension: tag {
    type: string
    sql: ${TABLE}.tag ;;
  }

 #dimension: team_name {
 #  type: string
 #  sql: ${TABLE}.team_name ;;
 #}

  dimension: ticket_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

  measure: count {
    type: count
    drill_fields: [tickets.id]
  }
}
