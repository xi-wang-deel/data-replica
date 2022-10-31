view: tickets_norah_history_fact {
    view_label: "Tickets Norah History Fact"
    derived_table: {
      sql:
      with base as (
      SELECT
        tfh.ticket_id,
        MIN(case when field_name = 'group_id' and value = '4758284541329'  then updated else null end)AS first_sent_to_norah
      FROM
        dbt_zendesk_support.zd_tickets_field_history as tfh
      group by 1)

      SELECT
          tfh.ticket_id
          ,MIN(b.first_sent_to_norah) as first_sent_to_norah
          ,MIN(case when field_name = 'assignee_id' then updated else null end) AS initially_assigned
          ,COALESCE(tc.created, MAX(case when field_name = 'status' and value = 'solved' then updated else null end), MAX(case when field_name = 'status' and value = 'closed' then updated else null end)) AS first_response
          ,MIN(case when field_name = 'status' and value in ( 'hold', 'closed', 'solved' ) and (user_role = 'agent' or is_support_l1_group ='Yes')  then updated else null end) AS first_updated_status
          ,MIN(case when field_name = 'status' and value = 'solved' then updated else null end) AS first_solved
          ,MAX(case when field_name = 'status' and value = 'solved' then updated else null end) AS last_solved
          ,MIN(case when field_name = 'status' and value = 'closed' and updated > tc.created then updated else null end) AS first_closed
          ,MAX(case when field_name = 'status' and value = 'closed' then updated else null end) AS max_closed
          ,MIN(case when field_name = 'status' and value in ('solved', 'closed') then updated else null end) AS first_solved_or_closed
          ,MIN(case when field_name = 'status' and value in ('solved', 'closed') and (tfh.updated > te.escalated_at or te.escalated_at is null) then updated else null end) AS first_solved_by_cx
          ,MAX(case when field_name = 'status' and value in ('solved') and (tfh.updated > te.escalated_at or te.escalated_at is null) then updated else null end) AS last_solved_by_cx

      FROM dbt_zendesk_support.zd_tickets_field_history as tfh
      LEFT JOIN base as b
        on b.ticket_id = tfh.ticket_id
      LEFT JOIN (
          SELECT tc.ticket_id, tc.created, row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
          FROM  dbt_zendesk_support.zd_tickets_comment as tc
          LEFT JOIN dbt_zendesk_support.zd_users
            on tc.user_id = zd_users.id
          LEFT JOIN base as b
            on b.ticket_id = tc.ticket_id
          WHERE public = 'TRUE' and is_deel_agent = 'TRUE'  and (is_customer_support = 'TRUE' or is_employee_experience = 'TRUE')  --AND (zd_users.role = 'agent' or zd_users.role is null)
                AND tc.user_id != 384005931138
               AND tc.created > b.first_sent_to_norah
      ) tc on tc.ticket_id = tfh.ticket_id and tc.comment_sequence = 1
      LEFT JOIN
          dbt_zendesk_support.zd_tickets_escalations as te
            on te.ticket_id = tfh.ticket_id
      where tfh.updated > b.first_sent_to_norah and tc.created > b.first_sent_to_norah
      GROUP BY tfh.ticket_id, tc.created;;
    }




####### DIMENSIONS ###########


dimension: ticket_id {
  type: number
  sql: ${TABLE}.ticket_id ;;
  hidden: yes
  primary_key: yes
}


  dimension_group: first_sent_to_norah {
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
    sql: ${TABLE}.first_sent_to_norah ;;
  }

  dimension_group: initially_assigned {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.initially_assigned ;;
  }

  dimension_group: first_response {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_response ;;
  }



dimension_group: first_updated_status {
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
  sql: ${TABLE}.first_updated_status ;;
}


dimension_group: first_solved {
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
  sql:${TABLE}.first_solved ;;
}

  dimension_group: last_solved {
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
    sql:${TABLE}.last_solved ;;
  }

  dimension_group: first_closed {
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
    sql:${TABLE}.first_closed ;;
  }


  dimension_group: max_closed {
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
    sql:${TABLE}.max_closed ;;
  }

dimension_group: first_solved_or_closed {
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
  sql:${TABLE}.first_solved_or_closed ;;
}

dimension_group: first_solved_by_cx {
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
  sql:${TABLE}.first_solved_by_cx ;;
}

dimension_group: last_solved_by_cx {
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
  sql:${TABLE}.last_solved_by_cx ;;
}



########## Measures #######




}
