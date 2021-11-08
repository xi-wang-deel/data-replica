include: "tickets_rating.view.lkml"


view: tickets_rating {
  sql_table_name: dbt_zendesk_support.zd_satisfaction_rating ;;

  dimension: id {
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.id ;;
  }

  dimension: score {
    type: string
    sql: ${TABLE}.score ;;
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
    sql: ${TABLE}.created_at ;;
  }

  dimension: comment {
    type: string
    sql: ${TABLE}.comment ;;
  }

  dimension: ticket_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

  measure: count {
    type: count
    drill_fields: [response_detail*]
  }

  measure: count_good {
    type: sum
    sql: case
          when ${score} = 'good' then 1
          else 0
        end;;
    filters: {
      field: score
      value: "good"
    }
    drill_fields: [response_detail*]
  }

  measure: good_percentage {
    type: number
    value_format: "0.0%"
    sql: ${count_good}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [response_detail*]
  }

  measure: count_bad {
    type: sum
    sql: case
          when ${score} = 'bad' then 1
          else 0
        end;;
    filters: {
      field: score
      value: "bad"
    }
    drill_fields: [response_detail*]
  }

  measure: bad_percentage {
    type: number
    value_format: "0.0%"
    sql: ${count_bad}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [response_detail*]
  }

  set: response_detail {
    fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets_tag.tag, assignee.name, groups.name, tickets.hours_to_first_response,tickets.days_to_solve, score, comment]
  }



}
