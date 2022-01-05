  view: tickets_first_ever_assignee {
    view_label: "Tickets First Ever Assignee"
    derived_table: {
      sql: with base as
        (SELECT
        tfh.ticket_id
        ,tfh.value
        ,u.name
        ,(case when field_name = 'assignee_id' then updated else null end) AS initially_assigned
        FROM dbt_zendesk_support.zd_tickets_field_history as tfh
        LEFT JOIN dbt_zendesk_support.zd_users u on u.id = tfh.value
        where field_name = 'assignee_id'
        and value is not null
        and u.profile_type not in  ('client')

        )
    select ticket_id, value , name, initially_assigned
    from (select
          ticket_id, value , name, initially_assigned, min(initially_assigned) over (partition by ticket_id) as min_assigned
          from base ) a
    where initially_assigned = min_assigned
    and name is not null
    ;;
    }


    dimension: ticket_id {
      type: number
      sql: ${TABLE}.ticket_id ;;
      hidden: yes
      primary_key: yes
    }

    dimension: first_ever_assignee_id {
      type: number
      hidden:  yes
      sql: ${TABLE}.value ;;
      description: "1st assignee assigned to ticket"
    }

    dimension: first_ever_assignee_name {
      type: string
      sql: ${TABLE}.name ;;
      description: "The 1st ever assignee name"
    }
  }
