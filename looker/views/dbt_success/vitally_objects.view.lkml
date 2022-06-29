view: vitally_objects {
  sql_table_name: "DBT_VITALLY"."VITALLY_OBJECTS"
    ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: assignee_id {
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }

  dimension: assignee_name {
    type: string
    sql: ${TABLE}."ASSIGNEE_NAME" ;;
  }

  dimension: category_id {
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }

  dimension: category_name {
    type: string
    sql: ${TABLE}."CATEGORY_NAME" ;;
  }

  dimension_group: completed {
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
    sql:CAST(${TABLE}."COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension_group: due {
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
    sql: ${TABLE}."DUE_DATE" ;;
  }

  dimension: object_id {
    type: string
    sql: ${TABLE}."OBJECT_ID" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: projects {
    type: string
    sql: ${TABLE}."PROJECTS" ;;
  }

  dimension: status {
    # this field is used to measure the status of both notes and tasks
    # for tasks, we use the completed date
    # for notes, we use the due date under the assumption that an incomplete QBR will have an updated due date.
    type: string
    sql: case when ${completed_date} is not null and ${type} = 'Task' then 'Complete'
      when ${due_date} < ${current_date} and ${type} = 'Note' then 'Complete' else 'To Do' end;;
  }

  dimension: subject {
    type: string
    sql: ${TABLE}."SUBJECT" ;;
  }

  dimension: tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: [object_base*]
  }

  dimension: current_date {
    type: date
    sql: current_date ;;
  }

# -----------------------------
# Leaderboard metrics
# -----------------------------

  dimension: is_prev_month {
    type: yesno
    sql:  date_trunc(month,${due_date}::date) = date_trunc(month,current_timestamp()) - interval '1 month';;
  }

  measure: count_distinct_meetings_comp_prev_month {
    type: count_distinct
    sql: ${object_id};;
    filters: [is_prev_month: "yes", status: "Complete", category_name: "Meeting"]
    drill_fields: [object_base*]
  }

  measure: count_distinct_qbr_comp_prev_month {
    type: count_distinct
    sql: ${object_id};;
    filters: [is_prev_month: "yes", status: "Complete", category_name: "📊 Business Review"]
    drill_fields: [object_base*]
  }

  # -----------------------------
  # Drill sets
  # -----------------------------

  set: object_base {
    fields: [object_id, assignee_name, category_name, organization_id, due_date, subject, completed_date, status, tags, projects]
  }

}
