include: "tickets_history_fact.view.lkml"

view: tickets_history_fact {
  view_label: "Tickets History Fact"
  derived_table: {
    sql: SELECT
          tfh.ticket_id
          ,COALESCE(MIN(case when field_name = 'assignee_id' then updated else null end),tc.created, MAX(case when field_name = 'status' and value = 'solved' then updated else null end)) as chats_proxy_first_assigment
          ,case
              when
                  (min(tchat.chat_first_response) > tc.created or min(tchat.chat_first_response) is NULL)
                  then COALESCE(tc.created, MAX(case when field_name = 'status' and value = 'solved' then updated else null end), MAX(case when field_name = 'status' and value = 'closed' then updated else null end))
              when
                  (min(tchat.chat_first_response) < tc.created or tc.created is NULL)
                  then COALESCE( min(tchat.chat_first_response), MAX(case when field_name = 'status' and value = 'solved' then updated else null end), MAX(case when field_name = 'status' and value = 'closed' then updated else null end))
          end as first_response
          ,MIN(case when field_name = 'status' and value in ('hold', 'closed', 'solved' ) and (user_role = 'agent' or is_support_l1_group ='Yes') then updated else null end) AS first_updated_status
          ,MAX(case when field_name = 'status' then updated else null end) AS last_updated_status
          ,MAX(case when field_name = 'assignee_id' then updated else null end) AS last_updated_by_assignee
          ,MAX(case when field_name = 'requester_id' then updated else null end) AS last_updated_by_requester
          ,MAX(case when field_name = 'status' and value = 'solved' then updated else null end) AS solved
          ,MIN(case when field_name = 'status' and value = 'solved' then updated else null end) AS first_solved
          ,MIN(case when field_name = 'status' and value in ('solved', 'closed') then updated else null end) AS first_solved_or_closed
          ,MIN(case when field_name = 'status' and value = 'solved' and (tfh.updated > te.escalated_at or te.escalated_at is null) then updated else null end) AS first_solved_by_ex
          ,MAX(case when field_name = 'status' and value = 'closed' then updated else null end) AS closed
          ,MIN(case when field_name = 'status' and value = 'closed' and updated > tc.created then updated else null end) AS first_closed
          ,MIN(case when field_name = 'status' and value = 'closed' and (tfh.updated > te.escalated_at or te.escalated_at is null) then updated else null end) AS first_closed_by_ex
          ,MAX(updated) AS updated
          ,MIN(case when field_name = 'assignee_id' then updated else null end) AS initially_assigned
          ,MIN(case when field_name = 'assignee_id' and (tfh.updated > te.escalated_at or te.escalated_at is null) then updated else null end) AS initially_assigned_to_ex
          ,SUM(case when field_name = 'assignee_id' then 1 else 0 end) as number_of_assignee_changes
          ,count(distinct case when field_name = 'assignee_id' then value else null end) as number_of_distinct_assignees
          ,count(distinct case when field_name = 'group_id' then value else null end) as number_of_distinct_groups
      FROM dbt_zendesk_support.zd_tickets_field_history as tfh
      LEFT JOIN (
          SELECT ticket_id, created, row_number() over (partition by ticket_id order by created asc) as comment_sequence
          FROM  dbt_zendesk_support.zd_tickets_comment
          LEFT JOIN dbt_zendesk_support.zd_users
            on zd_tickets_comment.user_id = zd_users.id
          WHERE public = 'TRUE' and is_deel_agent = 'TRUE' and comment_author_role != 'Requester'
               AND (zd_users.role = 'agent' or zd_users.role is null)
      ) tc on tc.ticket_id = tfh.ticket_id and tc.comment_sequence = 1
      LEFT JOIN
          dbt_zendesk_support.zd_tickets_chats as tchat
            on tchat.ticket_id = tfh.ticket_id
      LEFT JOIN
          dbt_zendesk_support.zd_tickets_escalations as te
            on te.ticket_id = tfh.ticket_id

      GROUP BY tfh.ticket_id, tc.created ;;
  }

####### proxy temporary calculaiton for chats
  dimension_group: chats_proxy_first_assigment {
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
    sql: ${TABLE}.chats_proxy_first_assigment ;;
  }



#######




  dimension_group: first_response {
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
    sql: ${TABLE}.first_response ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}.ticket_id ;;
    hidden: yes
    primary_key: yes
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

  dimension_group: last_updated_status {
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
    sql: ${TABLE}.last_updated_status ;;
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
    sql: ${TABLE}.updated;;
    hidden: yes
    # why is this not = to the field on ticket on some occasions? should be redundant.
  }

  dimension_group: last_updated_by_assignee {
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
    sql: ${TABLE}.last_updated_by_assignee;;
  }

  dimension_group: last_updated_by_requester {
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
    sql: ${TABLE}.last_updated_by_assignee ;;
  }

  dimension_group: solved {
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
    sql:${TABLE}.solved ;;
  }

  dimension_group: closed {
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
    sql:${TABLE}.closed ;;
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

  dimension_group: first_solved_by_ex {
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
    sql:${TABLE}.first_solved_by_ex ;;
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

  dimension_group: first_closed_by_ex {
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
    sql:${TABLE}.first_closed_by_ex ;;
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

  dimension_group: initially_assigned_to_ex {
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
    sql: ${TABLE}.initially_assigned_to_ex ;;
  }

  dimension: number_of_assignee_changes {
    type: number
    sql: ${TABLE}.number_of_assignee_changes ;;
    description: "Number of times the assignee changed for a ticket (including initial assignemnt)"
  }

  dimension: number_of_distinct_assignees {
    type: number
    sql: ${TABLE}.number_of_distinct_assignees ;;
    description: "Number of distinct assignees for a ticket"
  }

  dimension: number_of_distinct_groups {
    type: number
    sql: ${TABLE}.number_of_distinct_groups ;;
    description: "Number of distinct groups for a ticket"
  }


  measure: total_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: sum
    sql: ${number_of_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: average_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: average
    sql: ${number_of_distinct_assignees} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: median
    sql: ${number_of_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: sum
    sql: ${number_of_assignee_changes} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: average
    sql: ${number_of_assignee_changes} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: median
    sql: ${number_of_assignee_changes} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: sum
    sql: ${number_of_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: average
    sql: ${number_of_distinct_groups} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: median
    sql: ${number_of_distinct_groups} ;;
    drill_fields: [detail*]
  }

  set: detail {
    fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets_tag.tag, assignee.name, groups.name, tickets_reopened.reopened, tickets.hours_to_first_response,tickets.days_to_solve, tickets_rating.score, tickets_rating.comment]
  }

}
