include: "tickets_comment.view.lkml"


view: tickets_comment {
  sql_table_name: dbt_zendesk_support.zendesk_support_deel__tickets_comments ;;

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}.comment_id ;;
  }

  # dimension: comment_author {
  #  type: string
  #  sql: CASE WHEN ${requester.id} = ${user_id} THEN 'Requester'
  #            WHEN ${assignee.id} = ${user_id} THEN 'Assignee'
  #            ELSE 'Other'
  #            END
  #  ;;
  #}

  dimension: comment_author {
    type: string
    sql: ${TABLE}.comment_author_role ;;
  }

  dimension: body {
    type: string
    sql: ${TABLE}.body ;;
  }

  dimension_group: created {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      hour_of_day,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created ;;
  }

  dimension: facebook_comment {
    type: yesno
    sql: ${TABLE}.is_facebook_comment ;;
  }

  dimension: public {
    type: yesno
    sql: ${TABLE}.is_public ;;
  }

  dimension: ticket_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.ticket_id ;;
  }

  dimension: tweet {
    type: yesno
    sql: ${TABLE}.is_tweet ;;
  }

  dimension: user_id {
    type: number
    # hidden: yes
    sql: ${TABLE}.user_id ;;
  }

  dimension: voice_comment {
    type: yesno
    sql: ${TABLE}.is_voice_comment ;;
  }

  dimension: is_deel_agent {
    type: yesno
    sql: ${TABLE}.is_deel_agent ;;
  }

  dimension: is_employee_experience {
    type: yesno
    sql: ${TABLE}.is_employee_experience ;;
  }

  dimension: is_payroll {
    type: yesno
    sql: ${TABLE}.is_payroll ;;
  }

  dimension: is_customer_support {
    type: yesno
    sql: ${TABLE}.is_customer_support ;;
  }

  measure: count {
    type: count
    drill_fields: [id, users.id, users.custom_lead_or_contact_first_name, users.name, tickets.id]
  }

  measure: days_since_last_comment {
    type: number
    sql: datediff(hour, max(${created_time}), current_timestamp())/24;;
    value_format: "0.0"
  }

  measure: hours_since_last_comment {
    type: number
    sql: datediff(minute, max(${created_time}), current_timestamp())/60 ;;
    value_format: "0.0"
  }

  measure: days_since_last_agent_comment {
    type: number
    sql: datediff(hour, max(case when ${comment_author} = 'Agent' then ${created_time} end), current_timestamp())/24;;
    value_format: "0.0"
  }

  measure: days_since_last_ex_agent_comment {
    type: number
    sql: datediff(hour, max(case when ${comment_author} = 'Agent' then ${created_time} end), current_timestamp())/24;;
    value_format: "0.0"
  }

  measure: days_since_last_requestor_comment {
    type: number
    sql: datediff(hour, max(case when ${comment_author} = 'Requester' then ${created_time} end), current_timestamp())/24;;
    value_format: "0.0"
  }

}
