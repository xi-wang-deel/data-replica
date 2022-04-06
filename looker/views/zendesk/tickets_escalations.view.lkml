#include: "tickets_escalations.view.lkml"

view: tickets_escalations {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZD_TICKETS_ESCALATIONS"
  ;;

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

    dimension_group: last_comment_created {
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
    sql: CAST(${TABLE}."LAST_COMMENT_CREATED" AS TIMESTAMP_NTZ) ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  dimension: first_ex_comment_body {
    type: string
    sql: ${TABLE}."FIRST_EX_COMMENT_BODY" ;;
  }

  dimension: escalation_type {
    type: string
    sql: ${TABLE}."ESCALATION_TYPE" ;;
  }

  dimension: first_ex_comment_email {
    type: string
    sql: ${TABLE}."FIRST_EX_COMMENT_EMAIL" ;;
  }

  dimension: count_comments_from_ex {
    type: number
    sql: ${TABLE}."COUNT_COMMENTS_FROM_EX" ;;
  }

}
