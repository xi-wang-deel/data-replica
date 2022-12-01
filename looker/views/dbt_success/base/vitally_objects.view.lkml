view: vitally_objects {
  sql_table_name: "DBT_SUCCESS"."VITALLY_OBJECTS"
    ;;
  drill_fields: [vitally_object_id]

  dimension: vitally_object_id {
    label: "Object ID"
    group_label: "Object Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}."VITALLY_OBJECT_ID" ;;
  }

  dimension: assignee_email {
    group_label: "Assignee Dimensions"
    type: string
    sql: ${TABLE}."ASSIGNEE_EMAIL" ;;
  }

  dimension: assignee_id {
    group_label: "Assignee Dimensions"
    type: string
    sql: ${TABLE}."ASSIGNEE_ID" ;;
  }

  dimension: assignee_name {
    group_label: "Assignee Dimensions"
    type: string
    sql: ${TABLE}."ASSIGNEE_NAME" ;;
  }

  dimension: category_id {
    group_label: "Category Dimensions"
    type: string
    sql: ${TABLE}."CATEGORY_ID" ;;
  }

  dimension: category_name {
    group_label: "Category Dimensions"
    type: string
    sql: ${TABLE}."CATEGORY_NAME" ;;
  }

  dimension_group: completed {
    group_label: "Object Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."COMPLETED_DATE" ;;
  }

  dimension: is_completed {
    group_label: "Object Dimensions"
    type: yesno
    sql: ${completed_date} is not null ;;
  }

  dimension_group: created {
    group_label: "Object Dates"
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: description {
    group_label: "Object Dimensions"
    label: "Object Description"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension_group: due {
    group_label: "Object Dates"
    type: time
    timeframes: [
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

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }

  dimension: tags {
    group_label: "Object Dimensions"
    label: "Object Tags"
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: title {
    group_label: "Object Dimensions"
    label: "Object Title"
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: type {
    group_label: "Object Dimensions"
    label: "Object Type"
    description: "String showing is object is task or note."
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: vitally_link {
    group_label: "Object Dimensions"
    label: "Object Link"
    description: "External Link to object in Vitally."
    type: string
    sql: ${TABLE}."VITALLY_LINK" ;;
    # html: <p style="color: white; font-weight: bold; background-color: white; font-size:100%; text-align:left"><button><img src="https://findicons.com/files/icons/756/ginux/64/e_mail.png" height=15 width=20><a href="https://google.com"></button></p></a> ;;
    html: <a href="{{value}}"><button style="border: none; background-color: transparent;">Vitally Details</button></a> ;;
  }

  measure: count {
    description: "Count of individual vitally objects (notes and tasks)."
    type: count
    drill_fields: [vitally_object_id, organization.company_name, type, vitally_link, assignee_name, category_name, title, tags, project_name, created_date, due_date, completed_date]
  }

  measure: count_unique_orgs_meetings {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a meeting type note."
    type: count_distinct
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, category_name, count]
  }

  measure: count_meetings {
    group_label: "Leaderboard Measures"
    description: "Count of meetings type note."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef"]
    drill_fields: [vitally_object_id, organization.company_name, type, vitally_link, assignee_name, category_name, title, tags, project_name, created_date, due_date, completed_date]
  }

  measure: count_unique_orgs_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a business review type note."
    type: count_distinct
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, category_name, count]
  }

  measure: count_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of business reviews type note."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be"]
    drill_fields: [vitally_object_id, organization.company_name, type, vitally_link, assignee_name, category_name, title, tags, project_name, created_date, due_date, completed_date]
  }

}
