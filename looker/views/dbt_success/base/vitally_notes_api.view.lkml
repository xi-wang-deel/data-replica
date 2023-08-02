view: vitally_notes_api {
  sql_table_name: "DBT_SUCCESS"."VITALLY_NOTES_API" ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }
  dimension: note_assignee_email {
    type: string
    sql: ${TABLE}."NOTE_ASSIGNEE_EMAIL" ;;
  }
  dimension: note_assignee_id {
    type: string
    sql: ${TABLE}."NOTE_ASSIGNEE_ID" ;;
  }
  dimension: note_category_id {
    type: string
    sql: ${TABLE}."NOTE_CATEGORY_ID" ;;
  }
  dimension: note_category_name {
    type: string
    sql: ${TABLE}."NOTE_CATEGORY_NAME" ;;
  }
  dimension: note_completed_date {
    type: date
    sql: ${TABLE}."NOTE_COMPLETED_DATE" ;;
  }
  dimension_group: note_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."NOTE_CREATED_AT" ;;
  }
  dimension: note_description {
    type: string
    sql: ${TABLE}."NOTE_DESCRIPTION" ;;
  }
  dimension: note_due_date {
    type: string
    sql: ${TABLE}."NOTE_DUE_DATE" ;;
  }
  dimension: note_false_handoff_reason {
    type: string
    sql: ${TABLE}."NOTE_FALSE_HANDOFF_REASON" ;;
  }
  dimension: note_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."NOTE_ID" ;;
  }
  dimension: note_number_of_eors {
    type: number
    sql: ${TABLE}."NOTE_NUMBER_OF_EORS" ;;
  }
  dimension_group: note_offboarding {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."NOTE_OFFBOARDING_DATE" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: note_stage {
    type: string
    sql: ${TABLE}."NOTE_STAGE" ;;
  }
  dimension: note_tags {
    type: string
    sql: ${TABLE}."NOTE_TAGS" ;;
  }
  dimension: note_subject {
    type: string
    sql: ${TABLE}."NOTE_SUBJECT" ;;
  }
  dimension: note_vitally_link {
    type: string
    sql: ${TABLE}."NOTE_VITALLY_LINK" ;;
    link: {
      label: "Vitally Note"
      url: "{{ value }}"
    }
  }
  measure: count {
    type: count
    drill_fields: [note_category_name]
  }

  dimension: is_completed {
    description: "Returns TRUE if there completed date is present for a note."
    type: yesno
    sql: ${note_completed_date} is not null ;;
  }

  measure: count_notes_completed {
    type: count
    filters: [is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  set: object_details {
    fields: [
      note_id,
      note_vitally_link,
      note_assignee_email,
      note_category_name,
      note_subject,
      note_tags,
      note_created_date,
      note_due_date,
      note_completed_date
    ]
  }








}
