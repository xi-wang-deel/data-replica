include: "/looker/views/data/base/dim_deelers_information.view.lkml"

view: +dim_deelers_information {

  dimension: hris_employment_id {
    group_label: "IDs"
  }

  dimension: legal_entity_id {
    group_label: "IDs"
  }

  dimension: contract_id {
    group_label: "IDs"
  }

  dimension: external_id {
    group_label: "IDs"
  }

  dimension: deel_people_id {
    group_label: "IDs"
  }

  dimension: slack_user_id {
    group_label: "IDs"
  }

  dimension: worker_id {
    group_label: "IDs"
  }

  dimension: hris_profile_id {
    group_label: "IDs"
  }

  dimension: group_id {
    group_label: "IDs"
  }

  dimension: contract_status {
    group_label: "Contract & Employment Details"
  }

  dimension: contract_type {
    group_label: "Contract & Employment Details"
  }

  dimension: worker_start_date {
    group_label: "Contract & Employment Details"
  }

  dimension: contract_start_date {
    group_label: "Contract & Employment Details"
  }

  dimension: worker_status {
    group_label: "Contract & Employment Details"
  }

  dimension: type {
    group_label: "Contract & Employment Details"
  }

  dimension: legal_entity_name {
    group_label: "Contract & Employment Details"
  }

  dimension: preferred_first_name {
    group_label: "Worker Personal & Contact Information"
  }

  dimension: preferred_last_name {
    group_label: "Worker Personal & Contact Information"
  }

  dimension: preferred_name {
    group_label: "Worker Personal & Contact Information"
  }

  dimension: work_email {
    group_label: "Worker Personal & Contact Information"
  }

  dimension: tenure_days {
    group_label: "Tenure Information"
  }

  dimension: tenure_months {
    group_label: "Tenure Information"
  }

  dimension: tenure_years {
    group_label: "Tenure Information"
  }

  dimension: tenure_tier {
    group_label: "Tenure Information"
  }

  dimension: tenure_category {
    group_label: "Tenure Information"
  }

  dimension: job_title {
    group_label: "Role & Job Information"
  }

  dimension: seniority_level {
    group_label: "Role & Job Information"
  }

  dimension: job_profile {
    group_label: "Role & Job Information"
  }

  dimension: job_level {
    group_label: "Role & Job Information"
  }

  dimension: job_level_description {
    group_label: "Role & Job Information"
  }

  dimension: job_level_number {
    group_label: "Role & Job Information"
  }

  dimension: eeo_category {
    group_label: "Role & Job Information"
  }

  dimension: days_in_current_role {
    group_label: "Role & Job Information"
  }

  dimension: months_in_current_role {
    group_label: "Role & Job Information"
  }

  dimension: years_in_current_role {
    group_label: "Role & Job Information"
  }

  dimension: time_in_role_bucket {
    group_label: "Role & Job Information"
  }

  dimension: group_name {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: count_direct_reports {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_preferred_name {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_first_name {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_last_name {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_work_email {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_worker_id {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_2 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_3 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_4 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_5 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_6 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_7 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_8 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_9 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_level_10 {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_route {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: manager_email_route {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: is_manager {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: has_manager_role {
    group_label: "Organizational Hierarchy & Reporting"
  }

  dimension: parent_department {
    group_label: "Department & Business Unit Information"
  }

  dimension: department_top_level {
    group_label: "Department & Business Unit Information"
  }

  dimension: division {
    group_label: "Department & Business Unit Information"
  }

  dimension: department {
    group_label: "Department & Business Unit Information"
  }

  dimension: finance_department {
    group_label: "Department & Business Unit Information"
  }

  dimension: department_route {
    group_label: "Department & Business Unit Information"
  }

  dimension: department_tier_2 {
    group_label: "Department & Business Unit Information"
  }

  dimension: department_tier_3 {
    group_label: "Department & Business Unit Information"
  }

  dimension: department_tier_4 {
    group_label: "Department & Business Unit Information"
  }

  dimension: department_tier_5 {
    group_label: "Department & Business Unit Information"
  }

  dimension: business_control {
    group_label: "Department & Business Unit Information"
  }

  dimension: hc_planning_group {
    group_label: "Department & Business Unit Information"
  }

  dimension: acquired_org {
    group_label: "Department & Business Unit Information"
  }

  dimension: hr_business_partner {
    group_label: "HR & Support"
  }

  dimension: hrbp_email {
    group_label: "HR & Support"
  }

  dimension: department_head {
    group_label: "HR & Support"
  }

  dimension: timezone {
    group_label: "Geographical & Sales Related"
  }

  dimension: region {
    group_label: "Geographical & Sales Related"
  }

  dimension: residence_country {
    group_label: "Geographical & Sales Related"
  }

  dimension: residence_country_code {
    group_label: "Geographical & Sales Related"
  }

  dimension: sales_product_line {
    group_label: "Geographical & Sales Related"
  }

  dimension: sales_region {
    group_label: "Geographical & Sales Related"
  }

  dimension: sales_segment {
    group_label: "Geographical & Sales Related"
  }

  dimension: sales_subregion {
    group_label: "Geographical & Sales Related"
  }

  dimension: sales_team {
    group_label: "Geographical & Sales Related"
  }

  dimension: generation_bucket {
    group_label: "Demographics / Other"
  }

  measure: count_total_workers {
    label: "Total Active Workers"
    group_label: "Headcount"
    type: count_distinct
    filters: [worker_status: "active"]
    sql: ${worker_id} ;;
  }

  measure: count_total_inactive_workers {
    label: "Total Terminated Workers"
    group_label: "Headcount"
    type: count_distinct
    filters: [worker_status: "terminated"]
    sql: ${worker_id} ;;
  }

  measure: count_total_future_workers {
    label: "Total Future Starters"
    group_label: "Headcount"
    type: count_distinct
    filters: [worker_status: "future start"]
    sql: ${worker_id} ;;
  }

  }
