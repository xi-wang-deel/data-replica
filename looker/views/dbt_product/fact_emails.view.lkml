view: fact_emails {
  sql_table_name: "DBT_PRODUCT"."FACT_EMAILS"
    ;;

  dimension: email_address {
    type: string
    sql: ${TABLE}."EMAIL_ADDRESS" ;;
  }

  dimension_group: email_bounced {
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
    sql: ${TABLE}."EMAIL_BOUNCED_AT" ;;
  }

  dimension_group: email_clicked {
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
    sql: ${TABLE}."EMAIL_CLICKED_AT" ;;
  }

  dimension_group: email_complaint {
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
    sql: ${TABLE}."EMAIL_COMPLAINT_AT" ;;
  }

  dimension: email_data {
    type: string
    sql: ${TABLE}."EMAIL_DATA" ;;
  }

  dimension_group: email_delivered {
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
    sql: ${TABLE}."EMAIL_DELIVERED_AT" ;;
  }

  dimension: email_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."EMAIL_ID" ;;
  }

  dimension_group: email_opened {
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
    sql: ${TABLE}."EMAIL_OPENED_AT" ;;
  }

  dimension_group: email_rendering_failure {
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
    sql: ${TABLE}."EMAIL_RENDERING_FAILURE_AT" ;;
  }

  dimension_group: email_sent {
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
    sql: ${TABLE}."EMAIL_SENT_AT" ;;
  }

  dimension: email_subject {
    type: string
    sql: ${TABLE}."EMAIL_SUBJECT" ;;
  }

  dimension: email_template_name {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_NAME" ;;
  }

  dimension: email_template_subject {
    type: string
    sql: ${TABLE}."EMAIL_TEMPLATE_SUBJECT" ;;
  }

  dimension: has_bounced {
    type: yesno
    sql: ${TABLE}."HAS_BOUNCED" ;;
  }

  dimension: has_clicked {
    type: yesno
    sql: ${TABLE}."HAS_CLICKED" ;;
  }

  dimension: has_complaint {
    type: yesno
    sql: ${TABLE}."HAS_COMPLAINT" ;;
  }

  dimension: has_delivered {
    type: yesno
    sql: ${TABLE}."HAS_DELIVERED" ;;
  }

  dimension: has_opened {
    type: yesno
    sql: ${TABLE}."HAS_OPENED" ;;
  }

  dimension: has_rendered_failure {
    type: yesno
    sql: ${TABLE}."HAS_RENDERED_FAILURE" ;;
  }

  dimension: has_sent {
    type: yesno
    sql: ${TABLE}."HAS_SENT" ;;
  }

  dimension: other_recipients {
    type: string
    sql: ${TABLE}."OTHER_RECIPIENTS" ;;
  }

  measure: count {
    type: count
    drill_fields: [email_template_name]
  }
}
