#include: "tickets_escalations.view.lkml"

view: tickets_escalations {
  view_label: "Tickets Escalation"
  derived_table: {
    sql: with escalated as (
            select
                tic.id as ticket_id,
                min(tg.updated) as escalated_at
            from dbt_zendesk_support.zd_tickets as tic
            left join dbt_zendesk_support.zd_tickets_tag_history tg on tg.ticket_id = tic.id
            where tg.tag in ('escalate_to_emp_exp')
            group by 1
            )

            select distinct
                e.ticket_id,
                e.escalated_at,
                first_value(comm.created) over(partition by comm.ticket_id order by created) as first_ex_comment_created,
                first_value(comm.body) over(partition by comm.ticket_id order by created) as first_ex_comment_body,
                first_value(u.signature) over(partition by comm.ticket_id order by created) as first_ex_comment_signature,
                first_value(u.email) over(partition by comm.ticket_id order by created) as first_ex_comment_email,
                count(1) over(partition by comm.ticket_id) as count_comments_from_ex

            from escalated e
            left join dbt_zendesk_support.zd_tickets_comment comm on e.ticket_id = comm.ticket_id
            left join dbt_zendesk_support.zd_users u on u.id = comm.user_id
            left join dbt_zendesk_support.zd_groups g on g.id = u.organization_id
            where comm.created >= e.escalated_at
            and comm.public = true
            and signature ilike any('%employee%','%experience%')
             ;;
  }

  dimension_group: escalated_at {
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
    sql: CAST(${TABLE}."ESCALATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_ex_comment_created {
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
    sql: CAST(${TABLE}."FIRST_EX_COMMENT_CREATED" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  dimension: first_ex_comment_body {
    type: number
    sql: ${TABLE}."FIRST_EX_COMMENT_BODY" ;;
  }

  dimension: first_ex_comment_signature {
    type: number
    sql: ${TABLE}."FIRST_EX_COMMENT_SIGNATURE" ;;
  }

  dimension: first_ex_comment_email {
    type: number
    sql: ${TABLE}."FIRST_EX_COMMENT_EMAIL" ;;
  }

  dimension: count_comments_from_ex {
    type: number
    sql: ${TABLE}."COUNT_COMMENTS_FROM_EX" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
