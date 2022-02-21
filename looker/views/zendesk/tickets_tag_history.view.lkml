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
    primary_key: yes
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

   dimension_group: updated {
     type: time
     datatype: timestamp
     timeframes: [
       raw,
       time,
       date,
       week,
       month,
       quarter,
       year
     ]
     sql: ${TABLE}.updated ;;
   }

  dimension: user_id {
    type: number
     hidden: yes
    sql: ${TABLE}.user_id ;;
  }

  dimension: tagger_name {
    type: string
    # hidden: yes
    sql: ${TABLE}.tagger_name ;;
  }

  measure: count {
    label: "Count Tags"
    type: count
    drill_fields: [tag_detail*]
  }

  set: tag_detail {
    fields: [tickets.ticket_link, tickets.created_date, tag, tagger_name, updated_raw]
  }

}
