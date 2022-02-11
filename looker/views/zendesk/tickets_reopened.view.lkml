view: tickets_reopened{
  view_label: "Tickets Reopened"
  derived_table: {
    sql: select ticket_id, count(*) as reopened
      from "ANALYTICS"."DBT_ZENDESK_SUPPORT"."ZD_TICKETS_FIELD_HISTORY"
      where new_status IN  ('reopened')
      group by 1
      having reopened > 0
      order by 2 desc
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

  dimension: reopened {
    type: number
    sql: ${TABLE}."REOPENED" ;;
  }

  set: detail {
    fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets_tag.tag, assignee.name, groups.name, reopened, tickets.hours_to_first_response,tickets.days_to_solve, tickets_rating.score, tickets_rating.comment]
  }
}
