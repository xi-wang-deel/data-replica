view: vitally_projects_api {
  sql_table_name: "DBT_SUCCESS"."VITALLY_PROJECTS_API" ;;

  dimension_group: project_actual_completion {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTUAL_COMPLETION_DATE" ;;
  }
  dimension_group: project_actual_go_live {
    description: "Actual Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.actualGoLiveDate"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTUAL_GO_LIVE_DATE" ;;
  }
  dimension_group: project_actual_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTUAL_START_DATE" ;;
  }
  dimension: project_category_id {
    description: "The ID of the Vitally Project Category"
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY_ID" ;;
  }
  dimension: project_category_name {
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY_NAME" ;;
  }
  dimension: project_country_code {
    type: string
    sql: ${TABLE}."PROJECT_COUNTRY_CODE" ;;
  }
  dimension: project_country_name {
    description: "Country Name recorded as a custom trait on project object. Recorded through custom trait - vitally.custom.gp"
    type: string
    sql: ${TABLE}."PROJECT_COUNTRY_NAME" ;;
  }
  dimension_group: project_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PROJECT_CREATED_AT" ;;
  }
  dimension: project_days_to_go_live {
    description: "Number of days betwee the created_date and the actual_go_live_date"
    type: number
    sql: ${TABLE}."DAYS_TO_GO_LIVE" ;;
  }
  dimension: project_days_to_onboard {
    description: "Number of days betwee the created_date and the actual_complete_date"
    type: number
    sql: ${TABLE}."DAYS_TO_ONBOARD" ;;
  }
  dimension: project_duration_in_days {
    type: string
    sql: ${TABLE}."DURATION_IN_DAYS" ;;
  }
  dimension: project_employees_onboarded {
    description: "Count of employee onboarded in a GP project. Custom trait from - vitally.custom.onboarded"
    type: number
    sql: ${TABLE}."EMPLOYEES_ONBOARDED" ;;
  }
  dimension: project_entity_id {
    type: number
    sql: ${TABLE}."PROJECT_ENTITY_ID" ;;
  }
  dimension: is_project_abandoned {
    description: "Returns YES if status of project is 'Cancelled'"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ABANDONED" ;;
  }
  dimension: is_project_active {
    description: "Returns YES if status of project is 'On Track'"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ACTIVE" ;;
  }
  dimension: is_project_completed {
    description: "Returns YES if project has an actual_complete_date set"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_COMPLETED" ;;
  }
  dimension: is_project_go_live {
    description: "Returns YES if project has a actual_go_live_date set"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_GO_LIVE" ;;
  }
  dimension: is_project_go_live_by_pgl {
    description: "Returns YES if project has an actual_go_live_date equal to or before the planned_go_live_date"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_GO_LIVE_BY_PGL" ;;
  }
  dimension: is_project_planned {
    description: "Returns YES if project has a planned_go_live_date set"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_PLANNED" ;;
  }
  dimension: project_months_since_pgl {
    description: "Number of months between the planned_go_live_date and the current date"
    type: number
    sql: ${TABLE}."MONTHS_SINCE_PGL" ;;
  }
  dimension: project_name {
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }
  dimension: organization_id {
    description: "Internal Deel Organization ID"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: project_owner_email {
    description: "The email of the Vitally Admin who owns the Project"
    type: string
    sql: ${TABLE}."PROJECT_OWNER_EMAIL" ;;
  }
  dimension: project_owner_id {
    description: "The ID of the Vitally Admin who owns the Project"
    type: string
    sql: ${TABLE}."PROJECT_OWNER_ID" ;;
  }
  dimension_group: project_planned_go_live {
    description: "Planned Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.gpDate"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PLANNED_GO_LIVE_DATE" ;;
  }
  dimension: project_id {
    description: "Vitally's unique ID for the Project"
    primary_key: yes
    type: string
    sql: ${TABLE}."PROJECT_ID" ;;
  }
  dimension: project_status {
    type: string
    sql: ${TABLE}."PROJECT_STATUS" ;;
  }
  dimension: project_status_id {
    hidden: yes
    type: string
    sql: ${TABLE}."PROJECT_STATUS_ID" ;;
  }
  dimension_group: project_target_completion {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TARGET_COMPLETION_DATE" ;;
  }
  dimension_group: project_target_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TARGET_START_DATE" ;;
  }
  dimension: project_vitally_link {
    description: "Custom link to the Vitally Project external UI"
    type: string
    sql: ${TABLE}."PROJECT_VITALLY_LINK" ;;
  }








  # To move to refinement...

  measure: count_projects {
    type: count
    drill_fields: [base_proj_fields*]
  }

  measure: count_projects_go_live {
    description: "Count of projects where the actual_go_live_date is not null"
    type: count
    filters: [is_project_go_live: "Yes"]
    drill_fields: [base_proj_fields*, is_project_go_live]
  }

  measure: count_projects_planned {
    description: "Count of projects where the planned_to_go_live date is not null"
    type: count
    filters: [is_project_planned: "Yes"]
    drill_fields: [base_proj_fields*, is_project_planned]
  }

  measure: count_projects_live_by_pgl {
    description: "Count of projects where the actual_go_live_date is less than or equal to the planned_go_live_date"
    type: count
    filters: [is_project_go_live_by_pgl: "Yes"]
    drill_fields: [base_proj_fields*, is_project_go_live_by_pgl]
  }

  measure: count_projects_completed {
    description: "Count of projects where the actual_completion_date is not null"
    type: count
    filters: [is_project_completed: "Yes"]
    drill_fields: [base_proj_fields*, is_project_completed]
  }

  measure: count_projects_abandoned {
    description: "Count of projects where the status is equal to ‘Cancelled’"
    type: count
    filters: [is_project_abandoned: "Yes"]
    drill_fields: [base_proj_fields*, is_project_abandoned]
  }

  measure: sum_days_to_onboard {
    description: "Sum of days between the the project_created_at and the actual_completion_date"
    type: sum
    sql: ${project_days_to_onboard} ;;
    drill_fields: [base_proj_fields*, sum_days_to_onboard]
  }

  measure: avg_days_to_onboard {
    description: "Avg number of days between the the project_created_at and the actual_completion_date"
    type: average
    sql: ${project_days_to_onboard} ;;
    drill_fields: [base_proj_fields*, avg_days_to_onboard]
  }

  measure: sum_days_to_go_live {
    description: "Sum of days between the the project_created_at and the actual_go_live_date"
    type: sum
    sql: ${project_days_to_go_live} ;;
    drill_fields: [base_proj_fields*, sum_days_to_go_live]
  }

  measure: avg_days_to_go_live {
    description: "Avg number of days between the the project_created_at and the actual_go_live_date."
    type: average
    sql: ${project_days_to_go_live} ;;
    drill_fields: [base_proj_fields*, avg_days_to_go_live]
  }

  measure: sum_employees_onboarded {
    description: "Sum of employees onboarded"
    type: sum
    sql: ${project_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, sum_employees_onboarded]
  }

  measure: avg_employees_onboarded {
    description: "Avg number of employees onboarded"
    type: average
    sql: ${project_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, avg_employees_onboarded]
  }

  measure: count_orgs_with_active_onboardings {
    description: "Count of organizations that have a project with an ‘On Track’ status"
    type: count_distinct
    filters: [is_project_active: "Yes"]
    sql_distinct_key: ${organization_id} ;;
    sql: ${organization_id} ;;
    drill_fields: [organization_id, count_active_onboardings]
  }

  measure: count_active_onboardings {
    description: "Count of projects with an ‘On Track’ status"
    type: count
    filters: [is_project_active: "Yes"]
    drill_fields: [base_proj_fields*, is_project_active]
  }

  measure: pct_pts_gp_onboarding {
    description: "The rate that projects are live by the planned_go_live_date, out of all projects planned"
    type: number
    value_format_name: percent_0
    sql:  ${count_projects_live_by_pgl} / nullif(${count_projects_planned},0) ;;
    drill_fields: [base_proj_fields*, is_project_planned, is_project_go_live_by_pgl]
  }

  measure: pct_onboarding_abandonment {
    description: "The rate that projects are abandoned/cancelled, out of all projects"
    type: number
    value_format_name: percent_0
    sql:  ${count_projects_abandoned} / nullif(${count_projects},0) ;;
    drill_fields: [base_proj_fields*, is_project_abandoned]
  }

  set: base_proj_fields {
    fields: [project_id, project_category_name, project_owner_email, organization_id, project_country_name, project_planned_go_live_date, project_actual_go_live_date, project_actual_completion_date, project_created_date]
  }








}
