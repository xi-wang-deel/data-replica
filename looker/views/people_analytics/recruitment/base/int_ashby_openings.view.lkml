view: int_ashby_openings {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_int_recruiting.int_ashby_openings
   -- if prod -- people_analytics.dbt_int_recruiting.int_ashby_openings
   ;;
  
##################
#---VIEW ADMIN---#
##################
  
#{
  
## Owner:'MARLON_MORO' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description:'';;
  
#}
  
##################
#---DIMENSIONS---#
##################
  
#{
  
  dimension: opening_id {
    type: string
    sql: ${TABLE}.opening_id ;;
    primary_key: yes
    description: "The ID of the opening"
  }
  
  dimension: author_id {
    type: string
    sql: ${TABLE}.author_id ;;
    description: "The ID of the person who created or authored the record"
  }
  
  dimension: identifier {
    type: string
    sql: ${TABLE}.identifier ;;
    description: ""
  }
  
  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: ""
  }
  
  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: ""
  }
  
  dimension: author_name {
    type: string
    sql: ${TABLE}.author_name ;;
    description: "The name of the person who created or authored the record"
  }
  
  dimension: author_global_role {
    type: string
    sql: ${TABLE}.author_global_role ;;
    description: "The role of the person who created or authored the record, e.g. INTERVIEWER, ORGANIZATION_ADMIN"
  }
  
  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: ""
  }
  
  dimension: opening_state {
    type: string
    sql: ${TABLE}.opening_state ;;
    description: "The state of the opening related to the opening history id"
  }
  
  dimension: close_reason_text {
    type: string
    sql: ${TABLE}.close_reason_text ;;
    description: "The reason why the job was closed"
  }
  
  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: ""
  }
  
  dimension: hc_planning_group {
    type: string
    sql: ${TABLE}.hc_planning_group ;;
    description: ""
  }
  
  dimension: prm_pim_family {
    type: string
    sql: ${TABLE}.prm_pim_family ;;
    description: ""
  }
  
  dimension: change_history {
    type: string
    sql: ${TABLE}.change_history ;;
    description: ""
  }
  
  dimension: is_backfill {
    type: string
    sql: ${TABLE}.is_backfill ;;
    description: ""
  }
  
  dimension: target_hire_month {
    type: string
    sql: ${TABLE}.target_hire_month ;;
    description: ""
  }
  
  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: ""
  }
  
  dimension: sales_product_line {
    type: string
    sql: ${TABLE}.sales_product_line ;;
    description: ""
  }
  
  dimension: standardized_job_title {
    type: string
    sql: ${TABLE}.standardized_job_title ;;
    description: ""
  }
  
  dimension: department_head {
    type: string
    sql: ${TABLE}.department_head ;;
    description: ""
  }
  
  dimension: sales_region {
    type: string
    sql: ${TABLE}.sales_region ;;
    description: ""
  }
  
  dimension: sales_sub_region {
    type: string
    sql: ${TABLE}.sales_sub_region ;;
    description: ""
  }
  
  dimension: sales_segment {
    type: string
    sql: ${TABLE}.sales_segment ;;
    description: ""
  }
  
  dimension: hc_type {
    type: string
    sql: ${TABLE}.hc_type ;;
    description: ""
  }
  
  dimension: org {
    type: string
    sql: ${TABLE}.org ;;
    description: ""
  }
  
  dimension: director {
    type: string
    sql: ${TABLE}.director ;;
    description: ""
  }
  
  dimension: compensation_range {
    type: string
    sql: ${TABLE}.compensation_range ;;
    description: ""
  }
  
  dimension: employment_type {
    type: string
    sql: ${TABLE}.employment_type ;;
    description: ""
  }
  
  dimension: cf_target_start_date {
    type: string
    sql: ${TABLE}.cf_target_start_date ;;
    description: ""
  }
  
  dimension: sales_lead {
    type: string
    sql: ${TABLE}.sales_lead ;;
    description: ""
  }
  
  dimension: country_tier {
    type: string
    sql: ${TABLE}.country_tier ;;
    description: ""
  }
  
  dimension: entity {
    type: string
    sql: ${TABLE}.entity ;;
    description: ""
  }
  
  dimension: custom_field_target_hire_date {
    type: string
    sql: ${TABLE}.custom_field_target_hire_date ;;
    description: ""
  }
  
  dimension: deel_job_profile {
    type: string
    sql: ${TABLE}.deel_job_profile ;;
    description: ""
  }
  
  dimension: sales_job_profile {
    type: string
    sql: ${TABLE}.sales_job_profile ;;
    description: ""
  }
  
  dimension: change_date {
    type: string
    sql: ${TABLE}.change_date ;;
    description: ""
  }
  
  dimension: audit_test {
    type: string
    sql: ${TABLE}.audit_test ;;
    description: ""
  }
  
  dimension: employment_type_fte_ic {
    type: string
    sql: ${TABLE}.employment_type_fte_ic ;;
    description: ""
  }
  
  dimension: priority {
    type: string
    sql: ${TABLE}.priority ;;
    description: ""
  }
  
  dimension: approved_by {
    type: string
    sql: ${TABLE}.approved_by ;;
    description: ""
  }
  
  dimension: prm_pim_country {
    type: string
    sql: ${TABLE}.prm_pim_country ;;
    description: ""
  }
  
  dimension: sub_team {
    type: string
    sql: ${TABLE}.sub_team ;;
    description: ""
  }
  
  dimension: job_seniority_level {
    type: string
    sql: ${TABLE}.job_seniority_level ;;
    description: ""
  }
  
  dimension: sales_team {
    type: string
    sql: ${TABLE}.sales_team ;;
    description: ""
  }
  
  dimension: cf_hiring_manager {
    type: string
    sql: ${TABLE}.cf_hiring_manager ;;
    description: ""
  }
  
  dimension: hiring_manager {
    type: string
    sql: ${TABLE}.hiring_manager ;;
    description: ""
  }
  
  dimension: recruiter {
    type: string
    sql: ${TABLE}.recruiter ;;
    description: ""
  }
  
  dimension: sourcer {
    type: string
    sql: ${TABLE}.sourcer ;;
    description: ""
  }
  
  dimension: recruiting_coordinator {
    type: string
    sql: ${TABLE}.recruiting_coordinator ;;
    description: ""
  }
  
  measure: number_of_hired_candidates {
    type: number
    sql: ${TABLE}.number_of_hired_candidates ;;
    description: ""
  }
  
  measure: number_of_active_candidates {
    type: number
    sql: ${TABLE}.number_of_active_candidates ;;
    description: ""
  }
  
  measure: total_number_of_candidates {
    type: number
    sql: ${TABLE}.total_number_of_candidates ;;
    description: ""
  }
  
  dimension: is_latest_version {
    type: yesno
    sql: ${TABLE}.is_latest_version ;;
    description: ""
  }
  
  dimension: target_hire_date {
    type: date
    sql: ${TABLE}.target_hire_date ;;
    description: ""
  }
  
  dimension: target_start_date {
    type: date
    sql: ${TABLE}.target_start_date ;;
    description: ""
  }
  
  dimension_group: opening_created_at {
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
    sql: ${TABLE}.opening_created_at ;;
    description: "Timestamp when the opening was created"
  }
  
  dimension_group: opening_updated_at {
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
    sql: ${TABLE}.opening_updated_at ;;
    description: "Timestamp when the opening was updated"
  }
  
  dimension_group: opened_at {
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
    sql: ${TABLE}.opened_at ;;
    description: "Timestamp when the opening was opened"
  }
  
  dimension_group: closed_at {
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
    sql: ${TABLE}.closed_at ;;
    description: "Timestamp when the opening was closed"
  }
  
  dimension: time_to_fill {
    type: number
    sql: ${TABLE}.time_to_fill ;;
  }
  
  dimension: candidate_name {
    type: string
    sql: ${TABLE}.candidate_name ;;
  }
  measure: count_openings {
    type: count
  }
  
#}
  
}
