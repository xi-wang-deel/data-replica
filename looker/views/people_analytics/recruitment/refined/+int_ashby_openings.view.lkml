include: "../base/int_ashby_openings.view.lkml"
view: +int_ashby_openings {

  dimension: base_month {
    group_label: "Dates"
  }

  dimension: opening_id {
    group_label: "Identifiers & Keys"
  }

  dimension: job_id {
    group_label: "Identifiers & Keys"
  }

  dimension: identifier {
    group_label: "Identifiers & Keys"
  }

  dimension: worker_id {
    group_label: "Identifiers & Keys"
  }

  dimension: description {
    group_label: "Core Opening Details"
  }

  dimension: opening_state {
    group_label: "Core Opening Details"
  }

  dimension: close_reason_text {
    group_label: "Core Opening Details"
  }

  dimension: is_backfill {
    group_label: "Core Opening Details"
  }

  dimension: backfill_name {
    group_label: "Core Opening Details"
  }

  dimension: is_backfill_active {
    group_label: "Core Opening Details"
  }

  dimension: priority {
    group_label: "Core Opening Details"
  }

  dimension: opening_created_at {
    group_label: "Core Opening Details"
  }

  dimension: opening_updated_at {
    group_label: "Core Opening Details"
  }

  dimension: opened_at {
    group_label: "Core Opening Details"
  }

  dimension: closed_at {
    group_label: "Core Opening Details"
  }

  dimension: is_archived {
    group_label: "Core Opening Details"
  }

  dimension: is_job_confidential {
    group_label: "Core Opening Details"
  }

  dimension: time_to_fill {
    group_label: "Core Opening Details"
  }

  dimension: team_name {
    group_label: "Team & Org Structure"
  }

  dimension: team_route {
    group_label: "Team & Org Structure"
  }

  dimension: team_top_level {
    group_label: "Team & Org Structure"
  }

  dimension: hc_planning_group {
    group_label: "Team & Org Structure"
  }

  dimension: org {
    group_label: "Team & Org Structure"
  }

  dimension: sub_team {
    group_label: "Team & Org Structure"
  }

  dimension: standardized_job_title {
    group_label: "Job Classification & Standardization"
  }

  dimension: hc_type {
    group_label: "Job Classification & Standardization"
  }

  dimension: prm_pim_family {
    group_label: "Job Classification & Standardization"
  }

  dimension: sales_product_line {
    group_label: "Sales-Specific Dimensions"
  }

  dimension: sales_region {
    group_label: "Sales-Specific Dimensions"
  }

  dimension: sales_sub_region {
    group_label: "Sales-Specific Dimensions"
  }

  dimension: sales_segment {
    group_label: "Sales-Specific Dimensions"
  }

  dimension: target_hire_month {
    group_label: "Headcount & Approval Tracking"
  }

  dimension: target_hire_date {
    group_label: "Headcount & Approval Tracking"
  }

  dimension: target_start_date {
    group_label: "Headcount & Approval Tracking"
  }

  dimension: cf_target_start_date {
    group_label: "Headcount & Approval Tracking"
  }

  dimension: custom_field_target_hire_date {
    group_label: "Headcount & Approval Tracking"
  }

  dimension: number_of_hired_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: number_of_active_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: number_of_archived_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: number_of_lead_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: number_of_preinterviewscreen_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: number_of_offer_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: total_number_of_candidates {
    group_label: "Headcount & Approval Tracking"
    hidden: yes
  }

  dimension: finance_department {
    group_label: "Finance & Department Info"
  }

  dimension: country_tier {
    group_label: "Finance & Department Info"
  }

  dimension: prm_pim_country {
    group_label: "Finance & Department Info"
  }

  dimension: hired_worker {
    group_label: "People & Roles"
  }

  dimension: hired_worker_email {
    group_label: "People & Roles"
  }

  dimension: author_name {
    group_label: "People & Roles"
  }

  dimension: author_global_role {
    group_label: "People & Roles"
  }

  dimension: department_head {
    group_label: "People & Roles"
  }

  dimension: director {
    group_label: "People & Roles"
  }

  dimension: cf_hiring_manager {
    group_label: "People & Roles"
  }

  dimension: hiring_manager {
    group_label: "People & Roles"
  }

  dimension: hiring_manager_email {
    group_label: "People & Roles"
  }

  dimension: recruiter {
    group_label: "People & Roles"
  }

  dimension: sourcer {
    group_label: "People & Roles"
  }

  dimension: recruiting_coordinator {
    group_label: "People & Roles"
  }

  dimension: manager_preferred_name {
    group_label: "People & Roles"
  }

  dimension: manager_worker_id {
    group_label: "People & Roles"
  }

  dimension: change_history {
    group_label: "Audit & Change Tracking"
  }

  dimension: change_date {
    group_label: "Audit & Change Tracking"
  }

  dimension: was_found_in_hris {
    group_label: "Audit & Change Tracking"
  }

  measure: avg_time_to_fill {
    type: average
    label: "Average Time to Fill"
    value_format: "#.##"
    sql: datediff(day, ${opened_at}, ${closed_at}) ;;
    description: "The average time between the open and close dates of an opening"
  }

  measure: count_openings {
    type: count
    group_label: "Counts"
    label: "Total Openings Count"
    description: "The general number of distinct openings"
  }

  measure: count_filled_openings {
    type: count
    group_label: "Counts"
    label: "Filled Openings Count"
    description: "The number of distinct filled openings"
    filters: [opening_state: "Filled"]
  }

  measure: count_closed_openings {
    type: count
    group_label: "Counts"
    label: "Closed Openings Count"
    description: "The number of distinct closed openings"
    filters: [opening_state: "Closed"]
  }

  measure: count_open_openings {
    type: count
    group_label: "Counts"
    label: "Open Openings Count"
    description: "The number of distinct open openings"
    filters: [opening_state: "Open"]
  }

  measure: count_approved_openings {
    type: count
    group_label: "Counts"
    label: "Approved Openings Count"
    description: "The number of distinct approved openings"
    filters: [opening_state: "Approved"]
  }

  measure: count_draft_openings {
    type: count
    group_label: "Counts"
    label: "Draft Openings Count"
    description: "The number of distinct draft openings"
    filters: [opening_state: "Draft"]
  }


}
