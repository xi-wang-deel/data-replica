view: vitally_notes_api {
  sql_table_name: "DBT_SUCCESS"."VITALLY_NOTES_API" ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }
  dimension: assignee_email {
    type: string
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
  }
  dimension: assignee_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }
  dimension: category_id {
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }
  dimension: category_name {
    type: string
    sql: ${TABLE}."CATEGORY_NAME" ;;
  }
  dimension: completed_date {
    type: date
    sql: ${TABLE}."COMPLETED_DATE" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension: due_date {
    type: string
    sql: ${TABLE}."DUE_DATE" ;;
  }
  dimension: false_handoff_reason {
    type: string
    sql: ${TABLE}."FALSE_HANDOFF_REASON" ;;
  }
  dimension: note_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."NOTE_ID" ;;
  }
  dimension: number_of_eors {
    type: number
    sql: ${TABLE}."NUMBER_OF_EORS" ;;
  }
  dimension_group: offboarding {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OFFBOARDING_DATE" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: stage {
    type: string
    sql: ${TABLE}."STAGE" ;;
  }
  dimension: tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }
  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }
  dimension: vitally_link {
    type: string
    sql: ${TABLE}."VITALLY_LINK" ;;
  }
  measure: count {
    type: count
    drill_fields: [category_name]
  }

  dimension: is_completed {
    description: "Returns TRUE if there completed date is present for a note."
    type: yesno
    sql: ${completed_date} is not null ;;
  }

  measure: count_notes_completed {
    type: count
    filters: [is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  set: object_details {
    fields: [
      note_id,
      vitally_link,
      assignee_email,
      category_name,
      title,
      tags,
      created_date,
      due_date,
      completed_date
    ]
  }








}
