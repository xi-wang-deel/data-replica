view: deel_mobility_support_requests {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_support_requests
    -- if prod -- analytics.dbt_mobility.deel_mobility_support_requests
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    label: "Mobility Support Request ID"
  }

  dimension: assessment_id {
    type: string
    sql: ${TABLE}."ASSESSMENT_ID" ;;
    label: "VIA ID"
  }

  dimension: assignee_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }

  dimension: authorization_id {
    type: string
    sql: ${TABLE}."AUTHORIZATION_ID" ;;
    label: "WAV ID"
  }

  dimension: jira_issue_id {
    type: string
    sql: ${TABLE}."JIRA_ISSUE_ID" ;;
  }

  dimension: reporter_id {
    type: string
    sql: ${TABLE}."REPORTER_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: expiration {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."EXPIRATION_DATE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: jira_issue_url {
    type: string
    sql: ${TABLE}."JIRA_ISSUE_URL" ;;
  }

  dimension: request_type {
    type: string
    sql: ${TABLE}."REQUEST_TYPE" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
    drill_fields: [id]
  }
}
