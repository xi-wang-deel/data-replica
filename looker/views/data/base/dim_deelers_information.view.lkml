view: dim_deelers_information {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.dim_deelers_information
   -- if prod -- analytics.data_internal.dim_deelers_information
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:07/30/25;;
## Updated date:07/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: hris_employment_id {
    type: string
    sql: ${TABLE}.hris_employment_id ;;
    description: "Unique Identifier of the HRIS Employment.
    This is not unique, as a single HRIS Employment can change details (e.g. compensation) over-time.
    Refer to the unique_key column for unique Employment Terms."
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: ""
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Unique Identifier of the Worker Contract.
    The contract corresponds to the worker's primary employment."
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}.external_id ;;
    description: "External ID provided by customer to point to 3rd party system of record"
  }

  dimension: deel_people_id {
    type: string
    sql: ${TABLE}.deel_people_id ;;
    description: "HRIS Profile ID of the Worker"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "The canonical, organization-wide user ID this row concerns"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Primary key for each record"
  }

  dimension: group_id {
    type: string
    sql: ${TABLE}.group_id ;;
    description: ""
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: "Current status of the Contract. Possible statuses include:

    new - Contract has just been created. May apply to EOR quotes in draft
    onboarding - Contract is currently in the onboarding process (e.g. pending document submissions)
    waiting_for_employee_contract - Applies to EOR contracts; currently waiting for agreement to be signed between Employee and Deel -
    waiting_for_contractor_sign - Waiting for signature from Independent Contractor
    waiting_for_employee_sign - Waiting for signature from EOR or PEO Employee
    waiting_for_hris_employee_sign - Waiting for signature from direct employee
    waiting_for_eor_sign - Waiting for signature from the Employer of Record (typically a local Deel entity)
    waiting_for_client_sign - Waiting for signature from the Deel client
    waiting_for_provider_sign - Waiting for signature from Deel (applied to Contractor of Record contracts)
    awaiting_deposit_payment - Waiting for deposit payment
    under_review - Documents are currently under review
    onboarded - Contract is fully-onboarded
    in_progress - Contract is fully active. Some contracts may assume this status even before their first work date.
    completed - Contract has been completed; End Date has lapsed.
    user_cancelled - User cancelled the contract
    cancelled - Contract is cancelled
    rejected - Contract quote was rejected"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "The type of a contract. Some examples are: pay_as_you_go_time_based, contractor_outside_deel, hris_direct_employee"
  }

  dimension: worker_start_date {
    type: date
    sql: ${TABLE}.worker_start_date ;;
    description: "Start date of the worker. May differ from the Contract Start date if the worker has changed contracts in the past."
  }

  dimension: contract_start_date {
    type: date
    sql: ${TABLE}.contract_start_date ;;
    description: "Contract Start Date corresponding to what is set in the Employment Terms"
  }

  dimension: worker_status {
    type: string
    sql: ${TABLE}.worker_status ;;
    description: "Employment hiring status of the worker."
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the contract, whether a contractor or full time employee (fte)"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: preferred_first_name {
    type: string
    sql: ${TABLE}.preferred_first_name ;;
    description: "The worker's preferred first name."
  }

  dimension: preferred_last_name {
    type: string
    sql: ${TABLE}.preferred_last_name ;;
    description: "The worker's preferred last name."
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "The worker's full name."
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "The worker's work email address."
  }

  dimension: tenure_days {
    type: number
    sql: ${TABLE}.tenure_days ;;
    description: "The number of days the worker has been with the company."
  }

  dimension: tenure_months {
    type: number
    sql: ${TABLE}.tenure_months ;;
    description: "The number of months the worker has been with the company."
  }

  dimension: tenure_years {
    type: number
    sql: ${TABLE}.tenure_years ;;
    description: "The number of years the worker has been with the company."
  }

  dimension: tenure_tier {
    type: string
    sql: ${TABLE}.tenure_tier ;;
    description: "Tiers from tenure days. It has the following values: 0-5 months, 6-11 months, 1-2 years and 2+ years."
  }

  dimension: tenure_category {
    type: string
    sql: ${TABLE}.tenure_category ;;
    description: ""
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title"
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}.seniority_level ;;
    description: "Employment seniority level"
  }

  dimension: job_profile {
    type: string
    sql: ${TABLE}.job_profile ;;
    description: "A standardized classification that defines the responsibilities, required skills, and role expectations for a job, distinct from the job title."
  }

  dimension: job_level {
    type: string
    sql: ${TABLE}.job_level ;;
    description: ""
  }

  dimension: job_level_description {
    type: string
    sql: ${TABLE}.job_level_description ;;
    description: ""
  }

  dimension: job_level_number {
    type: string
    sql: ${TABLE}.job_level_number ;;
    description: ""
  }

  dimension: eeo_category {
    type: string
    sql: ${TABLE}.eeo_category ;;
    description: ""
  }

  dimension: days_in_current_role {
    type: number
    sql: ${TABLE}.days_in_current_role ;;
    description: "How many days the worker is in the current role"
  }

  dimension: months_in_current_role {
    type: number
    sql: ${TABLE}.months_in_current_role ;;
    description: "How many months the worker is in the current role"
  }

  dimension: years_in_current_role {
    type: number
    sql: ${TABLE}.years_in_current_role ;;
    description: "How many years the worker is in the current role"
  }

  dimension: time_in_role_bucket {
    type: string
    sql: ${TABLE}.time_in_role_bucket ;;
    description: "The category of the time in role"
  }

  dimension: group_name {
    type: string
    sql: ${TABLE}.group_name ;;
    description: "Name of the group that the Worker's contract is in. Groups can be created by a client to organize workers by team, type, or other classification."
  }

  dimension: count_direct_reports {
    type: number
    sql: ${TABLE}.count_direct_reports ;;
    description: "The number of direct reports the worker has."
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: manager_first_name {
    type: string
    sql: ${TABLE}.manager_first_name ;;
    description: "The first name of the worker's manager."
  }

  dimension: manager_last_name {
    type: string
    sql: ${TABLE}.manager_last_name ;;
    description: "The last name of the worker's manager."
  }

  dimension: manager_work_email {
    type: string
    sql: ${TABLE}.manager_work_email ;;
    description: "The work email of the worker's manager."
  }

  dimension: manager_worker_id {
    type: number
    sql: ${TABLE}.manager_worker_id ;;
    description: "The worker ID of the worker's manager."
  }

  dimension: manager_level_2 {
    type: string
    sql: ${TABLE}.manager_level_2 ;;
    description: "The preferred name of the worker second level manager"
  }

  dimension: manager_level_3 {
    type: string
    sql: ${TABLE}.manager_level_3 ;;
    description: "The preferred name of the worker third level manager"
  }

  dimension: manager_level_4 {
    type: string
    sql: ${TABLE}.manager_level_4 ;;
    description: "The preferred name of the worker fourth level manager"
  }

  dimension: manager_level_5 {
    type: string
    sql: ${TABLE}.manager_level_5 ;;
    description: "The preferred name of the worker fifth level manager"
  }

  dimension: manager_level_6 {
    type: string
    sql: ${TABLE}.manager_level_6 ;;
    description: "The preferred name of the worker sixth level manager"
  }

  dimension: manager_level_7 {
    type: string
    sql: ${TABLE}.manager_level_7 ;;
    description: "The preferred name of the worker seventh level manager"
  }

  dimension: manager_level_8 {
    type: string
    sql: ${TABLE}.manager_level_8 ;;
    description: "The preferred name of the worker eighth level manager"
  }

  dimension: manager_level_9 {
    type: string
    sql: ${TABLE}.manager_level_9 ;;
    description: "The preferred name of the worker ninth level manager"
  }

  dimension: manager_level_10 {
    type: string
    sql: ${TABLE}.manager_level_10 ;;
    description: "The preferred name of the worker tenth level manager"
  }

  dimension: manager_route {
    type: string
    sql: ${TABLE}.manager_route ;;
    description: "The hierarchy structure of the managers. It brings the name of every manager beginning from the direct manager all the way up to the CEO."
  }

  dimension: manager_email_route {
    type: string
    sql: ${TABLE}.manager_email_route ;;
    description: ""
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "A boolean indicating whether the worker is a manager."
  }

  dimension: has_manager_role {
    type: yesno
    sql: ${TABLE}.has_manager_role ;;
    description: "Boolean indicating if the worker has a management role.
    The conditions are:
    1 - Job Level includes PM, TM or E
    2 - Job title contains a comma (,), the Job Level does not include P, S, or T and the job title does not include their acquired org name
    3 - The worker has direct reports"
  }

  dimension: parent_department {
    type: string
    sql: ${TABLE}.parent_department ;;
    description: "Name of the Parent Deparment"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
  }

  dimension: division {
    type: string
    sql: ${TABLE}.division ;;
    description: "Org structure which will be used to map General Manager Business Units. This will be used to map workers who fall outside of direct orgs/reporting lines but support GM-led initiatives"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "In what Finance Department the worker belongs to"
  }

  dimension: department_route {
    type: string
    sql: ${TABLE}.department_route ;;
    description: "The hierarchy structure of the departments. Each entry in the department route is called tier, that can go to 1 to 5 tiers."
  }

  dimension: department_tier_2 {
    type: string
    sql: ${TABLE}.department_tier_2 ;;
    description: "The second department in the department route hierarchy"
  }

  dimension: department_tier_3 {
    type: string
    sql: ${TABLE}.department_tier_3 ;;
    description: "The third department in the department route hierarchy"
  }

  dimension: department_tier_4 {
    type: string
    sql: ${TABLE}.department_tier_4 ;;
    description: "The fourth department in the department route hierarchy"
  }

  dimension: department_tier_5 {
    type: string
    sql: ${TABLE}.department_tier_5 ;;
    description: "The fifth department in the department route hierarchy"
  }

  dimension: business_control {
    type: string
    sql: ${TABLE}.business_control ;;
    description: "Auxiliary temporary field to transitioning from one department to two departments"
  }

  dimension: hc_planning_group {
    type: string
    sql: ${TABLE}.hc_planning_group ;;
    description: "How the teams are grouped in Deel for roles division"
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to"
  }

  dimension: hr_business_partner {
    type: string
    sql: ${TABLE}.hr_business_partner ;;
    description: "The HR Business Partner (HRBP) assigned to the worker"
  }

  dimension: hrbp_email {
    type: string
    sql: ${TABLE}.hrbp_email ;;
    description: "The e-mail of the Human Resources Business Partner for the department"
  }

  dimension: department_head {
    type: string
    sql: ${TABLE}.department_head ;;
    description: "The Head of the department"
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.timezone ;;
    description: "The timezone of the worker."
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region in the world where the worker is assigned"
  }

  dimension: sales_product_line {
    type: string
    sql: ${TABLE}.sales_product_line ;;
    description: "The worker sales product line"
  }

  dimension: sales_region {
    type: string
    sql: ${TABLE}.sales_region ;;
    description: "The worker sales region"
  }

  dimension: sales_segment {
    type: string
    sql: ${TABLE}.sales_segment ;;
    description: "The worker sales segment"
  }

  dimension: sales_subregion {
    type: string
    sql: ${TABLE}.sales_subregion ;;
    description: "The worker sales subregion"
  }

  dimension: sales_team {
    type: string
    sql: ${TABLE}.sales_team ;;
    description: "The worker sales team"
  }

  dimension: generation_bucket {
    type: string
    sql: ${TABLE}.generation_bucket ;;
    description: "The generation that the worker belongs depending on their year of birth"
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}.residence_country ;;
    description: "Residence country of the worker"
  }

  dimension: residence_country_code {
    type: string
    sql: ${TABLE}.residence_country_code ;;
    description: "Residence country code of the worker"
  }

#}

}
