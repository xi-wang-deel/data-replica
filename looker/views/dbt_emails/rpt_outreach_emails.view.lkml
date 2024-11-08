view: rpt_outreach_emails {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_sales.rpt_outreach_emails
   -- if prod -- analytics.dbt_sales.rpt_outreach_emails
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:11/01/24;;
## Updated date:11/01/24;;
## Description:'Explore to show all Outreach emails and the sender information';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: email_id {
    type: string
    sql: ${TABLE}.email_id ;;
    description: ""
  }

  dimension: relationship_mailbox_id {
    type: number
    sql: ${TABLE}.relationship_mailbox_id ;;
    description: ""
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: ""
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: ""
  }

  dimension: subject {
    type: string
    sql: ${TABLE}.subject ;;
    description: ""
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: ""
  }

  dimension_group: scheduled_at {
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
    sql: ${TABLE}.scheduled_at ;;
    description: ""
  }

  dimension_group: delivered_at {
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
    sql: ${TABLE}.delivered_at ;;
    description: ""
  }

  dimension_group: opened_at {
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
    sql: ${TABLE}.opened_at ;;
    description: ""
  }

  dimension: open_count {
    type: number
    sql: ${TABLE}.open_count ;;
    description: ""
  }

  dimension_group: bounced_at {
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
    sql: ${TABLE}.bounced_at ;;
    description: ""
  }

  dimension_group: clicked_at {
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
    sql: ${TABLE}.clicked_at ;;
    description: ""
  }

  dimension: click_count {
    type: number
    sql: ${TABLE}.click_count ;;
    description: ""
  }

  dimension_group: replied_at {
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
    sql: ${TABLE}.replied_at ;;
    description: ""
  }

  dimension: template_name {
    type: string
    sql: ${TABLE}.template_name ;;
    description: ""
  }

  dimension: mailbox_id {
    type: number
    sql: ${TABLE}.mailbox_id ;;
    description: ""
  }

  dimension: mailbox_user_id {
    type: number
    sql: ${TABLE}.mailbox_user_id ;;
    description: ""
  }

  dimension: outreach_user_id {
    type: number
    sql: ${TABLE}.outreach_user_id ;;
    description: ""
  }

  dimension: outreach_user_name {
    type: string
    sql: ${TABLE}.outreach_user_name ;;
    description: ""
  }

  dimension: outreach_user_email {
    type: string
    sql: ${TABLE}.outreach_user_email ;;
    description: ""
  }

  dimension: outreach_region {
    type: string
    sql: ${TABLE}.outreach_region ;;
    description: ""
  }

  dimension: outreach_sub_region {
    type: string
    sql: ${TABLE}.outreach_sub_region ;;
    description: ""
  }

  dimension: team_list {
    type: string
    sql: ${TABLE}.team_list ;;
    description: ""
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: ""
  }

#}

}
