view: fact_referral_emails {
  sql_table_name: "DBT_PRODUCT"."FACT_REFERRAL_EMAILS"
    ;;

  dimension: email_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."EMAIL_ID" ;;
  }

  dimension_group: email_created {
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
    sql: CAST(${TABLE}."EMAIL_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: email_template_name {
    type: string
    sql:case when ${TABLE}."EMAIL_TEMPLATE_NAME" = 'CLIENT_REFERRAL_CSAT_FOLLOW_UP' then 'CLIENT_OR_CONTRACTOR_REFERRAL_CSAT_FOLLOW_UP' else ${TABLE}."EMAIL_TEMPLATE_NAME" end;;
  }

  dimension: email_address {
    type: string
    sql: ${TABLE}."EMAIL_ADDRESS" ;;
  }

  dimension: subject {
    type: string
    sql: ${TABLE}."SUBJECT" ;;
  }

  dimension_group: send_timestamp {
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
    sql: CAST(${TABLE}."SEND_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: delivery_timestamp {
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
    sql: CAST(${TABLE}."DELIVERY_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: open_timestamp {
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
    sql: CAST(${TABLE}."OPEN_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: click_timestamp {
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
    sql: CAST(${TABLE}."CLICK_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [email_template_name]
  }

  measure: sent_emails {
    type: count_distinct
    sql: case when ${send_timestamp_date} is not null then ${email_id} end;;
  }

  measure: delivered_emails {
    type: count_distinct
    sql: case when ${delivery_timestamp_date} is not null then ${email_id} end;;
  }

  measure: opened_emails {
    type: count_distinct
    sql: case when ${open_timestamp_date} is not null then ${email_id} end;;
  }

  measure: clicked_emails {
    type: count_distinct
    sql: case when ${click_timestamp_date} is not null then ${email_id} end;;
  }

  measure: open_rate {
    type: number
    value_format: "0.0%"
    sql: ${opened_emails}/${delivered_emails};;
  }

  measure: click_trough_rate{
    type: number
    value_format: "0.0%"
    sql: ${clicked_emails}/${opened_emails};;
  }
}
