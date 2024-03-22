view: deel_mobility_wait_list_requests {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_wait_list_requests
        -- if prod -- analytics.dbt_mobility.deel_mobility_wait_list_requests
    ;;

  dimension: visa_wait_list_request_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."VISA_WAIT_LIST_REQUEST_ID" ;;
    label: "Visa Wait List Request ID"
  }

  dimension: requestor_profile_id {
    type: number
    sql: ${TABLE}."REQUESTOR_PROFILE_ID" ;;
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

  dimension_group: recipient_start {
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
    sql: ${TABLE}."RECIPIENT_START_DATE" ;;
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

  dimension: recipient_email {
    type: string
    sql: ${TABLE}."RECIPIENT_EMAIL" ;;
  }

  dimension: recipient_first_name {
    type: string
    sql: ${TABLE}."RECIPIENT_FIRST_NAME" ;;
  }

  dimension: recipient_last_name {
    type: string
    sql: ${TABLE}."RECIPIENT_LAST_NAME" ;;
  }

  dimension: recipient_nationality {
    type: string
    sql: ${TABLE}."RECIPIENT_NATIONALITY" ;;
  }

  dimension: recipient_work_country {
    type: string
    sql: ${TABLE}."RECIPIENT_WORK_COUNTRY" ;;
  }

  dimension: requestor_first_name {
    type: string
    sql: ${TABLE}."REQUESTOR_FIRST_NAME" ;;
  }

  dimension: requestor_last_name {
    type: string
    sql: ${TABLE}."REQUESTOR_LAST_NAME" ;;
  }

  dimension: requestor_type {
    type: string
    sql: ${TABLE}."REQUESTOR_TYPE" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
    drill_fields: [list_of_fields*]
  }

#### SETS ####

  set: list_of_fields {
    fields: [recipient_first_name, recipient_last_name, recipient_nationality, recipient_work_country, requestor_first_name, requestor_last_name]
  }

}
