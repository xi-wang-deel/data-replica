include: "tickets_tag_history.view.lkml"


view: tickets_tag_history {
  sql_table_name: dbt_zendesk_support.zd_tickets_tag_history ;;

  dimension: tag {
    type: string
    sql: ${TABLE}.tag ;;
  }

  dimension: tagged {
    type: yesno
    sql: ${TABLE}.tagged ;;
  }

  dimension: ticket_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

  # dimension_group: updated {
  #   type: time
  #   datatype: timestamp
  #   timeframes: [
  #     raw,
  #     time,
  #     date,
  #     week,
  #     month,
  #     quarter,
  #     year
  #   ]
  #   sql: ${TABLE}.created_at ;;
  # }

  dimension: user_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.user_id ;;
  }

  measure: count {
    type: count
    drill_fields: [users.id, users.custom_lead_or_contact_first_name, users.name, tickets.id]
  }
}
