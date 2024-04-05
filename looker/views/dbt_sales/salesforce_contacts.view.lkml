view: salesforce_contacts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales.salesforce_contacts
    -- if prod -- analytics.dbt_sales.salesforce_contacts
    ;;

  dimension: opportunity_id {
    primary_key: yes
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension_group: opportunity_created_date {
    type: time
    group_label: "Opportunity Info"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."OPPORTUNITY_CREATED_DATE" ;;
  }

  dimension: stage_name {
    type: string
    group_label: "Opportunity Info"
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: type {
    type: number
    group_label: "Opportunity Info"
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: owner_id {
    type: string
    group_label: "Opportunity Info"
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: contact_id {
    type: string
    group_label: "Contact Info"
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: contact_email {
    type: string
    group_label: "Contact Info"
    sql: ${TABLE}."CONTACT_EMAIL" ;;
  }

  dimension: contact_status {
    type: string
    group_label: "Contact Info"
    sql: ${TABLE}."CONTACT_STATUS" ;;
  }

  dimension: contact_name {
    type: string
    group_label: "Contact Info"
    sql: ${TABLE}."CONTACT_NAME" ;;
  }

  dimension_group: last_login {
    type: time
    group_label: "Last Login Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_LOGIN" ;;
  }

  dimension_group: last_login_google {
    type: time
    group_label: "Last Login Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_LOGIN_GOOGLE" ;;
  }

  dimension_group: last_login_password {
    type: time
    group_label: "Last Login Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_LOGIN_PASSWORD" ;;
  }

  dimension_group: last_login_totp {
    type: time
    group_label: "Last Login Periods"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_LOGIN_TOTP" ;;
  }

}
