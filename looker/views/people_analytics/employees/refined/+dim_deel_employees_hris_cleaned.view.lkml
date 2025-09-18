include: "../base/dim_deel_employees_hris_cleaned.view.lkml"
view: +dim_deel_employees_hris_cleaned {

  parameter: enable_manager_filter_str {
    label: "Only Managers or Own Access"
    type: string
    allowed_value: { value: "Yes" }
    allowed_value: { value: "No" }
    default_value: "No"
  }

  dimension: hris_employment_id {
    group_label: "Employment and Identification"
  }

  dimension: worker_id {
    group_label: "Employment and Identification"
    primary_key: yes
  }

  dimension: external_id {
    group_label: "Employment and Identification"
  }

  dimension: deel_people_id {
    group_label: "Employment and Identification"
  }

  dimension: hris_profile_id {
    group_label: "Employment and Identification"
  }

  dimension: sfdc_user_id {
    group_label: "Employment and Identification"
  }

  dimension: slack_user_id {
    group_label: "Employment and Identification"
  }

  dimension: contract_id {
    group_label: "Contract and Status"
  }

  dimension: contract_status {
    group_label: "Contract and Status"
  }

  dimension: type {
    group_label: "Contract and Status"
  }

  dimension: contract_type {
    group_label: "Contract and Status"
  }

  dimension: contract_type_main {
    group_label: "Contract and Status"
  }

  dimension: detailed_status {
    group_label: "Contract and Status"
  }

  dimension: worker_status {
    group_label: "Contract and Status"
  }

  dimension: termination_end_date {
    group_label: "Contract and Status"
  }

  dimension: last_date_of_work {
    group_label: "Contract and Status"
  }

  dimension: termination_impact {
    group_label: "Contract and Status"
  }

  dimension: termination_reason {
    group_label: "Contract and Status"
  }

  dimension: custom_termination_reason {
    group_label: "Contract and Status"
  }

  dimension: termination_type {
    group_label: "Contract and Status"
  }

  dimension: is_eligible_for_rehire {
    group_label: "Contract and Status"
  }

  dimension: is_future_contract {
    group_label: "Contract and Status"
  }

  dimension: legal_entity_id {
    group_label: "Legal Entity and Company Information"
  }

  dimension: legal_entity_name {
    group_label: "Legal Entity and Company Information"
  }

  dimension: group_id {
    group_label: "Legal Entity and Company Information"
  }

  dimension: group_name {
    group_label: "Legal Entity and Company Information"
  }

  dimension: company_tax_id {
    group_label: "Legal Entity and Company Information"
  }

  dimension: company_vat_id {
    group_label: "Legal Entity and Company Information"
  }

  dimension: acquired_org {
    group_label: "Legal Entity and Company Information"
  }

  dimension: business_control {
    group_label: "Legal Entity and Company Information"
  }

  dimension: preferred_first_name {
    group_label: "Personal Information"
  }

  dimension: preferred_last_name {
    group_label: "Personal Information"
  }

  dimension: preferred_name {
    group_label: "Personal Information"
  }

  dimension: legal_first_name {
    group_label: "Personal Information"
  }

  dimension: legal_middle_name {
    group_label: "Personal Information"
  }

  dimension: legal_last_name {
    group_label: "Personal Information"
  }

  dimension: date_of_birth {
    group_label: "Personal Information"
  }

  dimension: birthday {
    group_label: "Personal Information"
  }

  dimension: generation_bucket {
    group_label: "Personal Information"
  }

  dimension: gender {
    group_label: "Personal Information"
  }

  dimension: nationality {
    group_label: "Personal Information"
  }

  dimension: ethnicity {
    group_label: "Personal Information"
  }

  dimension: dietary_restrictions {
    group_label: "Personal Information"
  }

  dimension: tshirt_size {
    group_label: "Personal Information"
  }

  dimension: language {
    group_label: "Personal Information"
  }

  dimension: is_on_visa {
    group_label: "Personal Information"
  }

  dimension: visa_type {
    group_label: "Personal Information"
  }

  dimension: visa_expiration_date {
    group_label: "Personal Information"
  }

  dimension: passport_number {
    group_label: "Personal Information"
  }

  dimension: passport_issuing_country {
    group_label: "Personal Information"
  }

  dimension: is_accredited_investor {
    group_label: "Personal Information"
  }

  dimension: work_email {
    group_label: "Contact Information"
  }

  dimension: personal_email {
    group_label: "Contact Information"
  }

  dimension: phone_number {
    group_label: "Contact Information"
  }

  dimension: full_address {
    group_label: "Address Information"
  }

  dimension: full_postal_address {
    group_label: "Address Information"
  }

  dimension: full_contract_address {
    group_label: "Address Information"
  }

  dimension: street {
    group_label: "Address Information"
  }

  dimension: city {
    group_label: "Address Information"
  }

  dimension: state_province {
    group_label: "Address Information"
  }

  dimension: zip_code {
    group_label: "Address Information"
  }

  dimension: residence_country_code {
    group_label: "Address Information"
  }

  dimension: residence_country {
    group_label: "Address Information"
  }

  dimension: residence_deel_region {
    group_label: "Address Information"
  }

  dimension: residence_deel_sub_region {
    group_label: "Address Information"
  }

  dimension: region {
    group_label: "Address Information"
  }

  dimension: contract_country_code {
    group_label: "Address Information"
  }

  dimension: contract_country {
    group_label: "Address Information"
  }

  dimension: contract_deel_region {
    group_label: "Address Information"
  }

  dimension: contract_deel_sub_region {
    group_label: "Address Information"
  }

  dimension: country_tier {
    group_label: "Address Information"
  }

  dimension: region_tier {
    group_label: "Address Information"
  }

  dimension: original_start_date {
    group_label: "Employment Dates and Tenure"
  }

  dimension_group: worker_start {
    group_label: "Employment Dates and Tenure"
  }

  dimension: week_day_worker_start {
    group_label: "Employment Dates and Tenure"
  }

  dimension_group: contract_start{
    group_label: "Employment Dates and Tenure"
  }

  dimension_group: contract_created {
    group_label: "Employment Dates and Tenure"
  }

  dimension: eor_probation_period {
    group_label: "Employment Dates and Tenure"
  }

  dimension: tenure_days {
    group_label: "Employment Dates and Tenure"
  }

  dimension: tenure_months {
    group_label: "Employment Dates and Tenure"
  }

  dimension: tenure_years {
    group_label: "Employment Dates and Tenure"
  }

  dimension: tenure_tier {
    group_label: "Employment Dates and Tenure"
  }

  dimension: job_title {
    group_label: "Role and Job Information"
  }

  dimension: job_profile {
    group_label: "Role and Job Information"
  }

  dimension: job_level {
    group_label: "Role and Job Information"
  }

  dimension: job_level_number {
    group_label: "Role and Job Information"
  }

  dimension: job_level_description {
    group_label: "Role and Job Information"
  }

  dimension: job_level_group {
    group_label: "Role and Job Information"
  }

  dimension: seniority_level {
    group_label: "Role and Job Information"
  }

  dimension_group: role_change_date {
    group_label: "Role and Job Information"
  }

  dimension: days_in_current_role {
    group_label: "Role and Job Information"
  }

  dimension: months_in_current_role {
    group_label: "Role and Job Information"
  }

  dimension: years_in_current_role {
    group_label: "Role and Job Information"
  }

  dimension: time_in_role_bucket {
    group_label: "Role and Job Information"
  }

  dimension: eeo_category {
    group_label: "Role and Job Information"
  }

  dimension: is_manager {
    group_label: "Management and Reporting"
  }

  dimension: has_manager_role {
    group_label: "Management and Reporting"
  }

  dimension: count_direct_reports {
    group_label: "Management and Reporting"
  }

  dimension: manager_worker_id {
    group_label: "Management and Reporting"
  }

  dimension: manager_preferred_name {
    group_label: "Management and Reporting"
  }

  dimension: manager_first_name {
    group_label: "Management and Reporting"
  }

  dimension: manager_last_name {
    group_label: "Management and Reporting"
  }

  dimension: manager_work_email {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_2 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_3 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_4 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_5 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_6 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_7 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_8 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_9 {
    group_label: "Management and Reporting"
  }

  dimension: manager_level_10 {
    group_label: "Management and Reporting"
  }

  dimension: manager_route_inclusive {
    group_label: "Management and Reporting"
  }

  dimension: manager_route {
    group_label: "Management and Reporting"
  }

  dimension: manager_email_route {
    group_label: "Management and Reporting"
  }

  dimension: division {
    group_label: "Department and Organization Structure"
  }

  dimension: finance_department {
    group_label: "Department and Organization Structure"
  }

  dimension: department_route {
    group_label: "Department and Organization Structure"
  }

  dimension: parent_department {
    group_label: "Department and Organization Structure"
  }

  dimension: department {
    group_label: "Department and Organization Structure"
  }

  dimension: department_top_level {
    group_label: "Department and Organization Structure"
  }

  dimension: department_tier_2 {
    group_label: "Department and Organization Structure"
  }

  dimension: department_tier_3 {
    group_label: "Department and Organization Structure"
  }

  dimension: department_tier_4 {
    group_label: "Department and Organization Structure"
  }

  dimension: department_tier_5 {
    group_label: "Department and Organization Structure"
  }

  dimension: hc_planning_group {
    group_label: "Department and Organization Structure"
  }

  dimension: hr_business_partner {
    group_label: "Department and Organization Structure"
  }

  dimension: hrbp_email {
    group_label: "Department and Organization Structure"
  }

  dimension: department_head {
    group_label: "Department and Organization Structure"
  }

  dimension: sot_finance_department {
    group_label: "Department and Organization Structure"
  }

  dimension: is_correct_finance_department {
    group_label: "Department and Organization Structure"
  }

  dimension: team {
    group_label: "Department and Organization Structure"
  }

  dimension: base_pay_currency {
    group_label: "Compensation and Benefits"
  }

  dimension: base_pay_scale {
    group_label: "Compensation and Benefits"
  }

  dimension: base_pay_rate {
    group_label: "Compensation and Benefits"
  }

  dimension: base_annual_compensation {
    group_label: "Compensation and Benefits"
  }

  dimension: estimated_usd_base_annual_compensation {
    group_label: "Compensation and Benefits"
  }

  dimension: compensation_mid_value {
    group_label: "Compensation and Benefits"
  }

  dimension: flc_multiplier {
    group_label: "Compensation and Benefits"
  }

  dimension: ote_usd {
    group_label: "Compensation and Benefits"
  }

  dimension: annual_benefits_plan_cost {
    group_label: "Compensation and Benefits"
  }

  dimension: annual_worker_cost_usd_estimated {
    group_label: "Compensation and Benefits"
  }

  dimension: monthly_worker_cost_usd_estimated {
    group_label: "Compensation and Benefits"
  }

  dimension: current_equity_target {
    group_label: "Compensation and Benefits"
  }

  dimension_group: bonus_effective {
    group_label: "Bonus"
  }

  dimension: bonus_currency {
    group_label: "Bonus"
  }

  dimension: bonus_type {
    group_label: "Bonus"
  }

  dimension: bonus_frequency {
    group_label: "Bonus"
  }

  dimension: target_bonus_amount {
    group_label: "Bonus"
  }

  dimension: target_annual_bonus {
    group_label: "Bonus"
  }

  dimension: target_bonus_annual_amount_estimated_usd {
    group_label: "Bonus"
  }

  dimension: target_annual_bonus_pct_base_pay {
    group_label: "Bonus"
  }

  dimension: target_annual_bonus_pct_total_compensation {
    group_label: "Bonus"
  }

  dimension_group: commission_effective {
    group_label: "Commission"
  }

  dimension: commission_currency {
    group_label: "Commission"
  }

  dimension: commission_type {
    group_label: "Commission"
  }

  dimension: commission_frequency {
    group_label: "Commission"
  }

  dimension: on_target_commission {
    group_label: "Commission"
  }

  dimension: target_commission_amount_estimated_usd {
    group_label: "Commission"
  }

  dimension: commission_split_percentage {
    group_label: "Commission"
  }

  dimension: equity_level {
    group_label: "Commission"
  }

  dimension: is_salesforce_user {
    group_label: "Salesforce Related"
  }

  dimension: sfdc_team {
    group_label: "Salesforce Related"
  }

  dimension: sfdc_products {
    group_label: "Salesforce Related"
  }

  dimension: sfdc_sales_lead {
    group_label: "Salesforce Related"
  }

  dimension: salesforce_region {
    group_label: "Salesforce Related"
  }

  dimension: salesforce_sub_region {
    group_label: "Salesforce Related"
  }

  dimension: user_sales_segment {
    group_label: "Salesforce Related"
  }

  dimension: sales_product_line {
    group_label: "Sales Related (General)"
  }

  dimension: sales_region {
    group_label: "Sales Related (General)"
  }

  dimension: sales_segment {
    group_label: "Sales Related (General)"
  }

  dimension: sales_subregion {
    group_label: "Sales Related (General)"
  }

  dimension: timezone {
    group_label: "Miscellaneous / Other"
  }

  dimension: ats_request_number {
    group_label: "Miscellaneous / Other"
  }

  dimension: referred_by {
    group_label: "Miscellaneous / Other"
  }

  dimension: is_rehire {
    group_label: "Miscellaneous / Other"
  }

  dimension: source_ats {
    group_label: "Miscellaneous / Other"
  }

  dimension: is_sponsored_by_deel {
    group_label: "Miscellaneous / Other"
  }

  dimension: is_hybrid {
    group_label: "Miscellaneous / Other"
  }

  dimension: tax_doc_name {
    group_label: "Miscellaneous / Other"
  }

  dimension: tax_doc_number {
    group_label: "Miscellaneous / Other"
  }

  dimension: ssn {
    group_label: "Miscellaneous / Other"
  }

  dimension: has_open_investigation {
    group_label: "Miscellaneous / Other"
  }

  dimension: is_currently_on_pip {
    group_label: "Miscellaneous / Other"
  }

  dimension: had_pip_in_last_6_months {
    group_label: "Miscellaneous / Other"
  }

  dimension: has_received_1_or_2 {
    group_label: "Miscellaneous / Other"
  }

  dimension: is_eligible_mobility {
    group_label: "Miscellaneous / Other"
  }

  dimension_group: loaded_at {
    group_label: "Miscellaneous / Other"
  }

  measure: count {
    label: "Number of Workers"
    type: count
    drill_fields: [detail*]
    description: "Number of workers"
  }

  measure: number_of_active_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [worker_status: "active"]
    drill_fields: [detail*]
    description: "Number of Workers that are active in the current day"
  }

  measure: number_of_terminated_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [worker_status: "terminated"]
    drill_fields: [detail*]
    description: "Number of Workers that were terminated. It doesn't take into account multiples contract for the same person"
  }

  measure: number_of_onboarding_workers {
    type: count_distinct
    sql: ${worker_id} ;;
    filters: [detailed_status: "onboarding"]
    drill_fields: [detail*]
    description: "Number of Workers that are currently onboarding"
  }

}
