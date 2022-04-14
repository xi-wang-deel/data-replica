include: "tickets_history_fact.view.lkml"

view: tickets_first_time_solved {
  view_label: "Tickets First Time Solved"
  derived_table: {
    sql: with base as
          (SELECT
          tfh.ticket_id
          ,tfh.user_id
          ,u.name
          ,( case when field_name = 'status' and value = 'solved' then updated else null end) as time_response
      FROM dbt_zendesk_support.zd_tickets_field_history as tfh
      LEFT JOIN (
          SELECT ticket_id, created, row_number() over (partition by ticket_id order by created asc) as comment_sequence
          FROM  dbt_zendesk_support.zd_tickets_comment

      ) tc on tc.ticket_id = tfh.ticket_id and tc.comment_sequence = 2
      LEFT JOIN dbt_zendesk_support.zd_users u on u.id = tfh.user_id
      where  time_response is not null
      )
        select ticket_id, user_id, name, max(time_response)
        from base
        group by 1,2,3

      ;;
  }


  dimension: ticket_id {
    type: number
    sql: tickets_first_time_solved.ticket_id ;;
    hidden: yes
    primary_key: yes
  }

  dimension: user_who_first_solved {
    type: string
    sql: tickets_first_time_solved.name ;;
  }


}
