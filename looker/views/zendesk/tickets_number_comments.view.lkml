view: tickets_number_comments {
  view_label: "Tickets Number of Comments"
  derived_table: {
    sql: select ticket_id, count(created) as number_of_comments
      from "ANALYTICS"."DBT_ZENDESK_SUPPORT"."ZD_TICKETS_COMMENT"
      group by 1
      order by 2 asc
       ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  dimension: number_of_comments {
    type: number
    sql: ${TABLE}."NUMBER_OF_COMMENTS" ;;
  }

  set: detail {
    fields: [number_of_comments, tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets_tag.tag,tickets.days_since_updated, assignee.name, groups.name]
  }
}
