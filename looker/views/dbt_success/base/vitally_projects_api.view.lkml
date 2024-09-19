view: vitally_projects_api {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.vitally_projects_api
    -- if prod -- analytics.customer_success.vitally_projects_api
    ;;

  dimension: project_org_country_key {
    description: "This is a join key for joining GP projects to the CSAT submissions for GP onboarding phases"
    hidden: yes
    type: string
    sql: ${TABLE}."PROJECT_ORG_COUNTRY_KEY" ;;
  }

  dimension_group: project_actual_completion {
    group_label: "Project Dates"
    description: "The date the Project was actually completed"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJECT_ACTUAL_COMPLETION_DATE" ;;
  }
  dimension_group: project_actual_go_live {
    group_label: "GP Onboarding Dates"
    description: "Actual Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.actualGoLiveDate"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJECT_ACTUAL_GO_LIVE_DATE" ;;
  }
  dimension_group: project_actual_start {
    group_label: "Project Dates"
    description: "The date the Project was actually started"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJECT_ACTUAL_START_DATE" ;;
  }
  dimension: project_category_id {
    group_label: "Project Dimensions"
    description: "The ID of the Vitally Project Category"
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY_ID" ;;
  }
  dimension: project_category_name {
    group_label: "Project Dimensions"
    description: "The name of the Project's category"
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY_NAME" ;;
  }

  dimension: project_country_name {
    group_label: "GP Onboarding Dimensions"
    description: "Country Name recorded as a custom trait on project object. Recorded through custom trait - vitally.custom.gp"
    type: string
    sql: ${TABLE}."PROJECT_COUNTRY_NAME" ;;
  }
  dimension_group: project_created {
    group_label: "Project Dates"
    description: "Timestamp for when the project was created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PROJECT_CREATED_AT" ;;
  }
  dimension: project_days_to_go_live {
    group_label: "GP Onboarding Dimensions"
    description: "Number of days between the created_date and the actual_go_live_date"
    type: number
    sql: ${TABLE}."PROJECT_DAYS_TO_GO_LIVE" ;;
  }
  dimension: project_days_to_onboard {
    group_label: "GP Onboarding Dimensions"
    description: "Number of days between the created_date and the actual_complete_date"
    type: number
    sql: ${TABLE}."PROJECT_DAYS_TO_ONBOARD" ;;
  }
  dimension: project_duration_in_days {
    group_label: "Project Dimensions"
    description: "The number of days between the project's start date and its completion date. If the project is not completed yet, then the current date is used."
    type: number
    sql: ${TABLE}."PROJECT_DURATION_IN_DAYS" ;;
  }
  dimension: project_employees_onboarded {
    group_label: "GP Onboarding Dimensions"
    description: "Count of employee onboarded in a GP project. Custom trait from - vitally.custom.onboarded"
    type: number
    sql: ${TABLE}."PROJECT_EMPLOYEES_ONBOARDED" ;;
  }
  dimension: project_entity_id {
    group_label: "GP Onboarding Dimensions"
    type: number
    sql: ${TABLE}."PROJECT_PROJECT_ENTITY_ID" ;;
  }
  dimension: is_project_abandoned {
    group_label: "Project Dimensions"
    description: "Returns YES if status of project is 'Cancelled'"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ABANDONED" ;;
  }
  dimension: is_project_active {
    group_label: "Project Dimensions"
    description: "Returns YES if status of project is 'On Track'"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ACTIVE" ;;
  }
  dimension: is_project_completed {
    group_label: "Project Dimensions"
    description: "Returns YES if project has an actual_complete_date set"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_COMPLETED" ;;
  }
  dimension: is_project_actual_go_live_set {
    group_label: "GP Onboarding Dimensions"
    description: "Returns YES if project has a actual_go_live_date set"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ACTUAL_GO_LIVE_SET" ;;
  }
  dimension: is_project_actual_go_live_by_planned_go_live {
    group_label: "GP Onboarding Dimensions"
    description: "Returns YES if project has an actual_go_live_date equal to or before the planned_go_live_date"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_ACTUAL_GO_LIVE_BY_PLANNED_GO_LIVE" ;;
  }
  dimension: is_project_planned_go_live_set {
    group_label: "GP Onboarding Dimensions"
    description: "Returns YES if project has a planned_go_live_date set"
    type: yesno
    sql: ${TABLE}."IS_PROJECT_PLANNED_GO_LIVE_SET" ;;
  }
  dimension: is_project_gp_onboarding{
    group_label: "GP Onboarding Dimensions"
    description: "Returns YES if project has a category ID equal to cbdddb48-6774-438f-b6a6-a3256d815e0d"
    type: yesno
    sql: ${project_category_id} = 'cbdddb48-6774-438f-b6a6-a3256d815e0d' ;;
  }
  dimension: project_months_since_pgl {
    group_label: "GP Onboarding Dimensions"
    description: "Number of months between the planned_go_live_date and the current date"
    type: number
    sql: ${TABLE}."PROJECT_MONTHS_SINCE_PGL" ;;
  }
  dimension: project_name {
    group_label: "Project Dimensions"
    description: "The name of the project"
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }
  dimension: organization_id {
    group_label: "Project Dimensions"
    description: "Internal Deel Organization ID"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: project_owner_email {
    group_label: "Project Dimensions"
    description: "The email of the Vitally Admin who owns the Project"
    type: string
    sql: ${TABLE}."PROJECT_OWNER_EMAIL" ;;
  }
  dimension: project_owner_id {
    group_label: "Project Dimensions"
    description: "The ID of the Vitally Admin who owns the Project"
    type: string
    sql: ${TABLE}."PROJECT_OWNER_ID" ;;
  }
  dimension_group: project_planned_go_live {
    group_label: "GP Onboarding Dates"
    description: "Planned Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.gpDate"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJECT_PLANNED_GO_LIVE_DATE" ;;
  }
  dimension: project_id {
    group_label: "Project Dimensions"
    description: "Vitally's unique ID for the Project"
    primary_key: yes
    type: string
    sql: ${TABLE}."PROJECT_ID" ;;
  }
  dimension: project_status_name {
    group_label: "Project Dimensions"
    description: "Name of status that the project is in"
    type: string
    sql: ${TABLE}."PROJECT_STATUS_NAME" ;;
  }
  dimension: project_status_id {
    hidden: yes
    type: string
    sql: ${TABLE}."PROJECT_STATUS_ID" ;;
  }
  dimension_group: project_target_completion {
    group_label: "Project Dates"
    description: "The date the Project is targeted to complete"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJECT_TARGET_COMPLETION_DATE" ;;
  }
  dimension_group: project_target_start {
    group_label: "Project Dates"
    description: "The date the Project was actually started"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PROJECT_TARGET_START_DATE" ;;
  }
  dimension: project_vitally_link {
    group_label: "Project Dimensions"
    description: "Custom link to the Vitally Project external UI"
    type: string
    sql: ${TABLE}."PROJECT_VITALLY_LINK" ;;
    link: {
      label: "Vitally Project"
      url: "{{ value }}"
    }
  }








  # To move to refinement...

  measure: count_projects {
    group_label: "Project Measures"
    description: "Count of projects in the dataset"
    type: count
    drill_fields: [base_proj_fields*]
  }

  measure: count_projects_completed {
    group_label: "Project Measures"
    description: "Count of projects where the actual_completion_date is not null"
    type: count
    filters: [is_project_completed: "Yes"]
    drill_fields: [base_proj_fields*, is_project_completed]
  }

  measure: count_onboardings {
    group_label: "GP Onboarding Measures"
    description: "Count of projects in the dataset where the project category is Global Payroll"
    type: count
    filters: [is_project_gp_onboarding: "Yes"]
    drill_fields: [base_proj_fields*]
  }

  measure: count_onboardings_actual_go_live_set {
    group_label: "GP Onboarding Measures"
    description: "Count of Global Payroll projects where the actual_go_live_date is not null"
    type: count
    filters: [is_project_gp_onboarding: "Yes", is_project_actual_go_live_set: "Yes"]
    drill_fields: [base_proj_fields*, is_project_actual_go_live_set]
  }

  measure: count_onboardings_planned_go_live_set {
    group_label: "GP Onboarding Measures"
    description: "Count of Global Payroll projects where the planned_to_go_live date is not null"
    type: count
    filters: [is_project_gp_onboarding: "Yes", is_project_planned_go_live_set: "Yes"]
    drill_fields: [base_proj_fields*, is_project_planned_go_live_set]
  }

  measure: count_onboardings_actual_go_live_by_planned_go_live {
    group_label: "GP Onboarding Measures"
    description: "Count of Global Payroll projects where the actual_go_live_date is less than or equal to the planned_go_live_date"
    type: count
    filters: [is_project_gp_onboarding: "Yes", is_project_actual_go_live_by_planned_go_live: "Yes"]
    drill_fields: [base_proj_fields*, is_project_actual_go_live_by_planned_go_live]
  }

  measure: count_onboardings_completed {
    group_label: "GP Onboarding Measures"
    description: "Count of Global Payroll projects where the actual_completion_date is not null"
    type: count
    filters: [is_project_gp_onboarding: "Yes", is_project_completed: "Yes"]
    drill_fields: [base_proj_fields*, is_project_completed]
  }

  measure: count_onboardings_abandoned {
    group_label: "GP Onboarding Measures"
    description: "Count of Global Payroll projects where the status is equal to ‘Cancelled’"
    type: count
    filters: [is_project_gp_onboarding: "Yes", is_project_abandoned: "Yes"]
    drill_fields: [base_proj_fields*, is_project_abandoned]
  }

  measure: sum_days_to_onboard {
    group_label: "GP Onboarding Measures"
    description: "Sum of days between the project_created_at and the actual_completion_date"
    type: sum
    filters: [is_project_gp_onboarding: "Yes"]
    sql: ${project_days_to_onboard} ;;
    drill_fields: [base_proj_fields*, sum_days_to_onboard]
  }

  measure: avg_days_to_onboard {
    group_label: "GP Onboarding Measures"
    description: "Avg number of days between the project_created_at and the actual_completion_date"
    type: average
    filters: [is_project_gp_onboarding: "Yes"]
    sql: ${project_days_to_onboard} ;;
    drill_fields: [base_proj_fields*, avg_days_to_onboard]
  }

  measure: sum_days_to_go_live {
    group_label: "GP Onboarding Measures"
    description: "Sum of days between the project_created_at and the actual_go_live_date"
    type: sum
    filters: [is_project_gp_onboarding: "Yes"]
    sql: ${project_days_to_go_live} ;;
    drill_fields: [base_proj_fields*, sum_days_to_go_live]
  }

  measure: avg_days_to_go_live {
    group_label: "GP Onboarding Measures"
    description: "Avg number of days between the project_created_at and the actual_go_live_date."
    type: average
    filters: [is_project_gp_onboarding: "Yes"]
    sql: ${project_days_to_go_live} ;;
    drill_fields: [base_proj_fields*, avg_days_to_go_live]
  }

  measure: sum_employees_onboarded {
    group_label: "GP Onboarding Measures"
    description: "Sum of employees onboarded"
    type: sum
    filters: [is_project_gp_onboarding: "Yes"]
    sql: ${project_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, sum_employees_onboarded]
  }

  measure: avg_employees_onboarded {
    group_label: "GP Onboarding Measures"
    description: "Avg number of employees onboarded"
    type: average
    filters: [is_project_gp_onboarding: "Yes"]
    sql: ${project_employees_onboarded} ;;
    drill_fields: [base_proj_fields*, avg_employees_onboarded]
  }

  measure: count_orgs_with_active_onboardings {
    group_label: "GP Onboarding Measures"
    description: "Count of organizations that have a Global Payroll project with an ‘On Track’ status"
    type: count_distinct
    filters: [is_project_gp_onboarding: "Yes", is_project_active: "Yes"]
    sql_distinct_key: ${organization_id} ;;
    sql: ${organization_id} ;;
    drill_fields: [organization_id, count_onboardings_active]
  }

  measure: count_onboardings_active {
    group_label: "GP Onboarding Measures"
    description: "Count of Global Payroll projects with an ‘On Track’ status"
    type: count
    filters: [is_project_gp_onboarding: "Yes", is_project_active: "Yes"]
    drill_fields: [base_proj_fields*, is_project_active]
  }

  measure: pct_oboardings_actual_go_live_by_planned_go_live {
    group_label: "GP Onboarding Measures"
    description: "The rate that Global Payroll projects are live by the planned_go_live_date, out of all projects planned"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboardings_actual_go_live_by_planned_go_live} / nullif(${count_onboardings_planned_go_live_set},0) ;;
    drill_fields: [base_proj_fields*, is_project_planned_go_live_set, is_project_actual_go_live_by_planned_go_live]
  }

  measure: pct_onboardings_abandoned {
    group_label: "GP Onboarding Measures"
    description: "The rate that Global Payroll projects are abandoned/cancelled, out of all projects"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboardings_abandoned} / nullif(${count_onboardings},0) ;;
    drill_fields: [base_proj_fields*, is_project_abandoned]
  }

  set: base_proj_fields {
    fields: [project_id, project_category_name, project_owner_email, organization_id, project_country_name, project_planned_go_live_date, project_actual_go_live_date, project_actual_completion_date, project_created_date]
  }








}
