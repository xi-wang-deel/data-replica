include: "tickets_comment.view.lkml"


view: tickets_comment {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__tickets_comments
    -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__tickets_comments
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets Comment base table;;

#}


##################
#---DIMENSIONS---#
##################

#{


  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}.comment_id ;;
  }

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

#}

}
