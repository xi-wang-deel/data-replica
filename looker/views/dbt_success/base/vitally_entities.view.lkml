view: vitally_entities {
  sql_table_name: "DBT_SUCCESS"."VITALLY_ENTITIES" ;;

  dimension: unique_key {
    group_label: "Object Dimensions"
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: is_object_qbr_declined {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."IS_OBJECT_QBR_DECLINED" ;;
  }
  dimension: is_project_abandoned {
    group_label: "Project Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ABANDONED" ;;
  }
  dimension: is_project_active {
    group_label: "Project Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ACTIVE" ;;
  }
  dimension: is_project_completed {
    group_label: "Project Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_COMPLETED" ;;
  }
  dimension: is_project_go_live {
    group_label: "Project Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_GO_LIVE" ;;
  }
  dimension: is_project_go_live_by_pgl {
    group_label: "Project Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_GO_LIVE_BY_PGL" ;;
  }
  dimension: is_project_planned {
    group_label: "Project Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_PLANNED" ;;
  }
  dimension: obj_account_id {
    group_label: "Object Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."OBJ_ACCOUNT_ID" ;;
  }
  dimension_group: obj_archived {
    group_label: "Object Dates"
    hidden: yes
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."OBJ_ARCHIVED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: obj_assignee_email {
    group_label: "Object Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."OBJ_ASSIGNEE_EMAIL" ;;
  }
  dimension: obj_assignee_id {
    group_label: "Object Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."OBJ_ASSIGNEE_ID" ;;
  }
  dimension: obj_category_id {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_CATEGORY_ID" ;;
  }
  dimension: obj_category_name {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_CATEGORY_NAME" ;;
  }
  dimension_group: obj_completed {
    group_label: "Object Dates"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OBJ_COMPLETED_DATE" ;;
  }
  dimension_group: obj_created {
    group_label: "Object Dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."OBJ_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: obj_description {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_DESCRIPTION" ;;
  }
  dimension_group: obj_due {
    group_label: "Object Dates"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OBJ_DUE_DATE" ;;
  }
  dimension: obj_false_handoff_reason {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_FALSE_HANDOFF_REASON" ;;
  }
  dimension: obj_id {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_ID" ;;
  }
  dimension: obj_number_of_eors {
    group_label: "Object Dimensions"
    type: number
    sql: ${TABLE}."OBJ_NUMBER_OF_EORS" ;;
  }
  dimension_group: obj_offboarding {
    group_label: "Object Dates"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OBJ_OFFBOARDING_DATE" ;;
  }
  dimension: obj_stage {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_STAGE" ;;
  }
  dimension: obj_tags {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_TAGS" ;;
  }
  dimension: obj_title {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_TITLE" ;;
  }
  dimension: obj_type {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_TYPE" ;;
  }
  dimension: obj_vitally_link {
    group_label: "Object Dimensions"
    type: string
    sql: ${TABLE}."OBJ_VITALLY_LINK" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension_group: proj_actual_completion {
    group_label: "Project Dates"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJ_ACTUAL_COMPLETION_DATE" ;;
  }
  dimension_group: proj_actual_go_live {
    group_label: "Project Dates"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJ_ACTUAL_GO_LIVE_DATE" ;;
  }
  dimension: proj_category {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_CATEGORY" ;;
  }
  dimension: proj_category_id {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_CATEGORY_ID" ;;
  }
  dimension: proj_country_code {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_COUNTRY_CODE" ;;
  }
  dimension: proj_country_name {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_COUNTRY_NAME" ;;
  }
  dimension_group: proj_created {
    group_label: "Project Dates"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PROJ_CREATED_AT" ;;
  }
  dimension: proj_days_to_go_live {
    group_label: "Project Dimensions"
    type: number
    sql: ${TABLE}."PROJ_DAYS_TO_GO_LIVE" ;;
  }
  dimension: proj_days_to_onboard {
    group_label: "Project Dimensions"
    type: number
    sql: ${TABLE}."PROJ_DAYS_TO_ONBOARD" ;;
  }
  dimension: proj_employees_onboarded {
    group_label: "Project Dimensions"
    type: number
    sql: ${TABLE}."PROJ_EMPLOYEES_ONBOARDED" ;;
  }
  dimension: proj_entity_id {
    group_label: "Project Dimensions"
    type: number
    sql: ${TABLE}."PROJ_ENTITY_ID" ;;
  }
  dimension: proj_id {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_ID" ;;
  }
  dimension: proj_months_since_pgl {
    group_label: "Project Dimensions"
    type: number
    sql: ${TABLE}."PROJ_MONTHS_SINCE_PGL" ;;
  }
  dimension: proj_name {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_NAME" ;;
  }
  dimension: proj_owner_email {
    group_label: "Project Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."PROJ_OWNER_EMAIL" ;;
  }
  dimension: proj_owner_id {
    group_label: "Project Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}."PROJ_OWNER_ID" ;;
  }
  dimension_group: proj_planned_go_live {
    group_label: "Project Dates"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJ_PLANNED_GO_LIVE_DATE" ;;
  }
  dimension: proj_status {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_STATUS" ;;
  }
  dimension: proj_vitally_link {
    group_label: "Project Dimensions"
    type: string
    sql: ${TABLE}."PROJ_VITALLY_LINK" ;;
  }
  measure: count {
    type: count
    drill_fields: [proj_name, proj_country_name, obj_category_name]
  }










  # To move to refinement...

  measure: count_projects {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    drill_fields: [base_proj_fields*]
  }

  measure: count_projects_go_live {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    filters: [is_project_go_live: "Yes"]
    drill_fields: [base_proj_fields*, is_project_go_live]
  }

  measure: count_projects_planned {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    filters: [is_project_planned: "Yes"]
    drill_fields: [base_proj_fields*, is_project_planned]
  }

  measure: count_projects_live_by_pgl {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    filters: [is_project_go_live_by_pgl: "Yes"]
    drill_fields: [base_proj_fields*, is_project_go_live_by_pgl]
  }

  measure: count_projects_completed {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    filters: [is_project_completed: "Yes"]
    drill_fields: [base_proj_fields*, is_project_completed]
  }

  measure: count_projects_abandoned {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    filters: [is_project_abandoned: "Yes"]
    drill_fields: [base_proj_fields*, is_project_abandoned]
  }

  measure: sum_days_to_onboard {
    group_label: "Project Measures"
    type: sum
    sql: ${proj_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, sum_days_to_onboard]
  }

  measure: avg_days_to_onboard {
    group_label: "Project Measures"
    type: average
    sql: ${proj_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, avg_days_to_onboard]
  }

  measure: sum_days_to_go_live {
    group_label: "Project Measures"
    type: sum
    sql: ${proj_days_to_go_live} ;;
    drill_fields: [base_proj_fields*, sum_days_to_go_live]
  }

  measure: avg_days_to_go_live {
    group_label: "Project Measures"
    type: average
    sql: ${proj_days_to_go_live} ;;
    drill_fields: [base_proj_fields*, avg_days_to_go_live]
  }

  measure: sum_employees_onboarded {
    group_label: "Project Measures"
    type: sum
    sql: ${proj_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, sum_employees_onboarded]
  }

  measure: avg_employees_onboarded {
    group_label: "Project Measures"
    type: average
    sql: ${proj_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, avg_employees_onboarded]
  }

  measure: count_orgs_with_active_onboardings {
    group_label: "Project Measures"
    type: count_distinct
    filters: [is_project_active: "Yes"]
    sql_distinct_key: ${organization_id} ;;
    sql: ${organization_id} ;;
    drill_fields: [organization_id, count_active_onboardings]
  }

  measure: count_active_onboardings {
    group_label: "Project Measures"
    type: count_distinct
    sql_distinct_key: ${proj_id} ;;
    sql: ${proj_id} ;;
    filters: [is_project_active: "Yes"]
    drill_fields: [base_proj_fields*, is_project_active]
  }

  measure: pts_gp_onboarding {
    group_label: "Project Measures"
    type: number
    value_format_name: percent_0
    sql:  ${count_projects_live_by_pgl} / nullif(${count_projects_planned},0) ;;
    drill_fields: [base_proj_fields*, is_project_planned, is_project_go_live_by_pgl]
  }

  measure: rate_onboarding_abandonment {
    group_label: "Project Measures"
    type: number
    value_format_name: percent_0
    sql:  ${count_projects_abandoned} / nullif(${count_projects},0) ;;
    drill_fields: [base_proj_fields*, is_project_abandoned]
  }

  set: base_proj_fields {
    fields: [proj_id, proj_category, proj_owner_email, organization_id, proj_country_name, proj_planned_go_live_date, proj_actual_go_live_date, proj_actual_completion_date, proj_created_date]
  }





  dimension: is_object_completed {
    group_label: "Object Dimensions"
    description: "Returns TRUE if there completed date is present for a task or note."
    type: yesno
    sql: ${obj_completed_date} is not null ;;
  }

  measure: count_tasks {
    group_label: "Object Measures"
    type: count
    filters: [obj_type: "task"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_completed {
    group_label: "Object Measures"
    type: count
    filters: [obj_type: "task", is_object_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_tasks_completed {
    group_label: "Object Measures"
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_completed}) / nullif(${count_tasks}, 0) ;;
  }

  measure: count_notes {
    group_label: "Object Measures"
    type: count
    filters: [obj_type: "note"]
    drill_fields: [object_details*]
  }

  measure: count_notes_completed {
    group_label: "Object Measures"
    type: count
    filters: [obj_type: "note", is_object_completed: "Yes"]
    drill_fields: [object_details*]
  }

  set: object_details {
    fields: [
      obj_id,
      organization.company_name,
      obj_type,
      obj_vitally_link,
      obj_assignee_email,
      obj_category_name,
      obj_title,
      obj_tags,
      proj_name,
      obj_created_date,
      obj_due_date,
      obj_completed_date
    ]
  }











}
