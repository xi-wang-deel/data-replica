view: dim_deel_employees_hris_cleaned {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_employees.dim_deel_employees_hris_cleaned
   -- if prod -- people_analytics.dbt_employees.dim_deel_employees_hris_cleaned
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:09/01/25;;
## Updated date:09/01/25;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

# ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      worker_id,
      contract_id,
      preferred_first_name,
      preferred_last_name,
      preferred_name,
      department

    ]
  }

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

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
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

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Primary key for each record"
  }

  dimension: sfdc_user_id {
    type: string
    sql: ${TABLE}.sfdc_user_id ;;
    description: "The Salesforce user ID of that worker"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "The canonical, organization-wide user ID this row concerns"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Unique Identifier of the Worker Contract.
    The contract corresponds to the worker's primary employment."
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

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the contract, whether a contractor or full time employee (fte)"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "The type of a contract. Some examples are: pay_as_you_go_time_based, contractor_outside_deel, hris_direct_employee"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: detailed_status {
    type: string
    sql: ${TABLE}.detailed_status ;;
    description: "The detailed status of a worker. Some examples are: offboarding, pending_invite, onboarding_at_risk"
  }

  dimension: worker_status {
    type: string
    sql: ${TABLE}.worker_status ;;
    description: "Employment hiring status of the worker"
  }

  dimension: termination_end_date {
    type: date
    sql: ${TABLE}.termination_end_date ;;
    description: "Final date when the contract termination was effective"
  }

  dimension: last_date_of_work {
    type: date
    sql: ${TABLE}.last_date_of_work ;;
    description: "The last date a worker was in the Company"
  }

  dimension: termination_impact {
    type: string
    sql: ${TABLE}.termination_impact ;;
    description: "Impact of termination, primary values are Regrettable / Non-Regrettable."
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}.termination_reason ;;
    description: "Technical name indicating termination reason"
  }

  dimension: custom_termination_reason {
    type: string
    sql: ${TABLE}.custom_termination_reason ;;
    description: ""
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "Indicates whether the termination is Voluntary or Involuntary"
  }

  dimension: is_eligible_for_rehire {
    type: string
    sql: ${TABLE}.is_eligible_for_rehire ;;
    description: "Flag indicating if the contract is eligible to be re-hired."
  }

  dimension: is_future_contract {
    type: yesno
    sql: ${TABLE}.is_future_contract ;;
    description: "Boolean to indicate if the contract start date is in a future date"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: ""
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: group_id {
    type: string
    sql: ${TABLE}.group_id ;;
    description: ""
  }

  dimension: group_name {
    type: string
    sql: ${TABLE}.group_name ;;
    description: "Name of the group that the Worker's contract is in. Groups can be created by a client to organize workers by team, type, or other classification."
  }

  dimension: company_tax_id {
    type: string
    sql: ${TABLE}.company_tax_id ;;
    description: ""
  }

  dimension: company_vat_id {
    type: string
    sql: ${TABLE}.company_vat_id ;;
    description: ""
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to
    "
  }

  dimension: business_control {
    type: string
    sql: ${TABLE}.business_control ;;
    description: "Auxiliary temporary field to transitioning from one department to two departments"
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

  dimension: legal_first_name {
    type: string
    sql: ${TABLE}.legal_first_name ;;
    description: "The worker's legal first name."
  }

  dimension: legal_middle_name {
    type: string
    sql: ${TABLE}.legal_middle_name ;;
    description: "The worker's legal middle name."
  }

  dimension: legal_last_name {
    type: string
    sql: ${TABLE}.legal_last_name ;;
    description: "The worker's legal last name."
  }

  dimension: date_of_birth {
    type: date
    sql: ${TABLE}.date_of_birth ;;
    description: "The worker's date of birth."
  }

  dimension: birthday {
    type: string
    sql: ${TABLE}.birthday ;;
    description: "Birthday of the person linked to the hris profile"
  }

  dimension: generation_bucket {
    type: string
    sql: ${TABLE}.generation_bucket ;;
    description: "The generation that the worker belongs depending on their year of birth"
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: "The worker's gender."
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}.nationality ;;
    description: "The worker's nationality."
  }

  dimension: ethnicity {
    type: string
    sql: ${TABLE}.ethnicity ;;
    description: "The worker's ethnicity."
  }

  dimension: dietary_restrictions {
    type: string
    sql: ${TABLE}.dietary_restrictions ;;
    description: "Worker dietary restrictions"
  }

  dimension: tshirt_size {
    type: string
    sql: ${TABLE}.tshirt_size ;;
    description: "Worker size of tshirt"
  }

  dimension: language {
    type: string
    sql: ${TABLE}.language ;;
    description: "Worker main language"
  }

  dimension: is_on_visa {
    type: yesno
    sql: ${TABLE}.is_on_visa ;;
    description: ""
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}.visa_type ;;
    description: ""
  }

  dimension: visa_expiration_date {
    type: string
    sql: ${TABLE}.visa_expiration_date ;;
    description: ""
  }

  dimension: passport_number {
    type: string
    sql: ${TABLE}.passport_number ;;
    description: ""
  }

  dimension: passport_issuing_country {
    type: string
    sql: ${TABLE}.passport_issuing_country ;;
    description: ""
  }

  dimension: is_accredited_investor {
    type: yesno
    sql: ${TABLE}.is_accredited_investor ;;
    description: ""
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "The worker's work email address."
  }

  dimension: personal_email {
    type: string
    sql: ${TABLE}.personal_email ;;
    description: "The worker's personal email address."
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}.phone_number ;;
    description: "The worker's phone number."
  }

  dimension: full_address {
    type: string
    sql: ${TABLE}.full_address ;;
    description: "The worker's home full address."
  }

  dimension: full_postal_address {
    type: string
    sql: ${TABLE}.full_postal_address ;;
    description: "The worker's full postal address."
  }

  dimension: full_contract_address {
    type: string
    sql: ${TABLE}.full_contract_address ;;
    description: "The worker's full contract address."
  }

  dimension: street {
    type: string
    sql: ${TABLE}.street ;;
    description: "The street part of the worker's address."
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "The city part of the worker's address."
  }

  dimension: state_province {
    type: string
    sql: ${TABLE}.state_province ;;
    description: "The state or province part of the worker's address."
  }

  dimension: zip_code {
    type: string
    sql: ${TABLE}.zip_code ;;
    description: "The country part of the worker's address."
  }

  dimension: residence_country_code {
    type: string
    sql: ${TABLE}.residence_country_code ;;
    description: "The country code of the worker's residence."
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}.residence_country ;;
    description: "Residence country of the worker"
  }

  dimension: residence_deel_region {
    type: string
    sql: ${TABLE}.residence_deel_region ;;
    description: "Region the country is in, as defined by the RevOps team"
  }

  dimension: residence_deel_sub_region {
    type: string
    sql: ${TABLE}.residence_deel_sub_region ;;
    description: "Sub-region the country is in, as defined by the RevOps team"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region in the world where the worker is assigned"
  }

  dimension: contract_country_code {
    type: string
    sql: ${TABLE}.contract_country_code ;;
    description: "The country code where the worker's contract is based."
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "Contract Country"
  }

  dimension: contract_deel_region {
    type: string
    sql: ${TABLE}.contract_deel_region ;;
    description: "Region the country is in, as defined by the RevOps team"
  }

  dimension: contract_deel_sub_region {
    type: string
    sql: ${TABLE}.contract_deel_sub_region ;;
    description: "Sub-region the country is in, as defined by the RevOps team"
  }

  dimension: country_tier {
    type: number
    sql: ${TABLE}.country_tier ;;
    description: "The tier of a country. It goes from 1 to 4, where 1 is the highest tier and 4 is the lowest."
  }

  dimension: region_tier {
    type: string
    sql: ${TABLE}.region_tier ;;
    description: "Tier of the region"
  }

  dimension: original_start_date {
    type: string
    sql: ${TABLE}.original_start_date ;;
    description: "The start date when the worker started for the first time"
  }
  dimension_group: worker_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_start_date ;;
    description: "Start date of the worker. May differ from the Contract Start date if the worker has changed contracts in the past."
  }

  dimension_group: contract_start {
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
    sql: ${TABLE}.contract_start_date ;;
    description: "Contract Start Date corresponding to what is set in the Employment Terms"
  }

  dimension_group: contract_created {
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
    sql: ${TABLE}.contract_created_at ;;
    description: "When contract was created"
  }

  dimension: eor_probation_period {
    type: number
    sql: ${TABLE}.eor_probation_period ;;
    description: "Flag indicating if there is a probation period"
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

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title"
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

  dimension: job_level_number {
    type: string
    sql: ${TABLE}.job_level_number ;;
    description: ""
  }

  dimension: job_level_description {
    type: string
    sql: ${TABLE}.job_level_description ;;
    description: ""
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}.seniority_level ;;
    description: "Employment seniority level"
  }

  dimension_group: role_change_date {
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
    sql: ${TABLE}.role_change_date ;;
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

  dimension: eeo_category {
    type: string
    sql: ${TABLE}.eeo_category ;;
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

  dimension: count_direct_reports {
    type: number
    sql: ${TABLE}.count_direct_reports ;;
    description: "The number of direct reports the worker has."
  }

  dimension: manager_worker_id {
    type: number
    sql: ${TABLE}.manager_worker_id ;;
    description: "The worker ID of the worker's manager."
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

  dimension: manager_route_inclusive {
    type: string
    sql: ${TABLE}.manager_route_inclusive ;;
    description: "The hierarchy structure of the managers, including the own worker as the first entry"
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

  dimension: division {
    type: string
    sql: ${TABLE}.division ;;
    description: "Org structure which will be used to map General Manager Business Units. This will be used to map workers who fall outside of direct orgs/reporting lines but support GM-led initiatives"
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

  dimension: parent_department {
    type: string
    sql: ${TABLE}.parent_department ;;
    description: "Name of the Parent Deparment"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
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

  dimension: hc_planning_group {
    type: string
    sql: ${TABLE}.hc_planning_group ;;
    description: "How the teams are grouped in Deel for roles division"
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

  dimension: sot_finance_department {
    type: string
    sql: ${TABLE}.sot_finance_department ;;
    description: "Source of truth finance department. This column comes from Deel Org Hierarchy Structure - HRIS Implementation and will be used for checking if the finance departments in Deel are correct"
  }

  dimension: is_correct_finance_department {
    type: yesno
    sql: ${TABLE}.is_correct_finance_department ;;
    description: "Boolean for PEOPLE Ops control. It will indicate if the finance_deparment and sot_finance_department columns are aligned"
  }

  dimension: team {
    type: string
    sql: ${TABLE}.team ;;
    description: "Description of the Team coming from the custom fields."
  }

  dimension: base_pay_currency {
    type: string
    sql: ${TABLE}.base_pay_currency ;;
    description: "Compensation Currency."
  }

  dimension: base_pay_scale {
    type: string
    sql: ${TABLE}.base_pay_scale ;;
    description: "Frequency (Hourly / Daily / Monthly / Etc.) in which worker gets paid."
  }

  dimension: base_pay_rate {
    type: number
    sql: ${TABLE}.base_pay_rate ;;
    description: "Raw compensation amount, not necessarily scaled to annual."
  }

  dimension: base_annual_compensation {
    type: number
    sql: ${TABLE}.base_annual_compensation ;;
    description: "Estimated Annual Compensation.
    Null for EOR Employees."
    value_format: "0.00"
  }

  dimension: estimated_usd_base_annual_compensation {
    type: number
    sql: ${TABLE}.estimated_usd_base_annual_compensation ;;
    description: "An estimated conversion of the workers annual base pay in their local currency to USD. The conversion is done getting the latest available conversion rate"
  }

  dimension: compensation_mid_value {
    type: number
    sql: ${TABLE}.compensation_mid_value ;;
    description: ""
  }

  dimension: flc_multiplier {
    type: number
    sql: ${TABLE}.flc_multiplier ;;
    description: "Fully Loaded Cost (FLC) multiplier rate. Used within FLC calculations for Full-Time Employee worker types only. Includes estimated employer payroll cost and additional benefits costs, where applicable. Example: Country with 22% estimated employer payroll cost and 15% benefits plan costs would have an FLC of 1.37 = 100% + (22% + 15%)"
  }

  dimension: ote_usd {
    type: number
    sql: ${TABLE}.ote_usd ;;
    description: ""
    value_format: "0.00"
  }

  dimension: annual_benefits_plan_cost {
    type: number
    sql: ${TABLE}.annual_benefits_plan_cost ;;
    description: "The annual benefits plan, in USD, that each worker on a given country costs to Deel. This value is a fixed value, not related to the workers salary or OTE."
    value_format: "0.00"
  }

  dimension: annual_worker_cost_usd_estimated {
    type: number
    sql: ${TABLE}.annual_worker_cost_usd_estimated ;;
    description: "The worker cost is calculated through the OTE (in USD) * flc multiplier (depending on the contract type and country) + annual_benefits_plan_cost_usd (depending on the contract type and country)"
    value_format: "0.00"
  }

  dimension: monthly_worker_cost_usd_estimated {
    type: number
    sql: ${TABLE}.monthly_worker_cost_usd_estimated ;;
    description: "The annual worker cost usd estimated divided by 12 months"
    value_format: "0.00"
  }

  dimension: current_equity_target {
    type: string
    sql: ${TABLE}.current_equity_target ;;
    description: "The current target value of equity for the worker."
  }

  dimension_group: bonus_effective {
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
    sql: ${TABLE}.bonus_effective_date ;;
    description: "The effective date of bonus variable compensation"
  }

  dimension: bonus_currency {
    type: string
    sql: ${TABLE}.bonus_currency ;;
    description: "The currency of the bonus"
  }

  dimension: bonus_type {
    type: string
    sql: ${TABLE}.bonus_type ;;
    description: "The bonus type"
  }

  dimension: bonus_frequency {
    type: string
    sql: ${TABLE}.bonus_frequency ;;
    description: "The frequency that the bonus is paid"
  }

  dimension: target_bonus_amount {
    type: number
    sql: ${TABLE}.target_bonus_amount ;;
    description: ""
  }

  dimension: target_annual_bonus {
    type: number
    sql: ${TABLE}.target_annual_bonus ;;
    description: ""
  }

  dimension: target_bonus_annual_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_bonus_annual_amount_estimated_usd ;;
    description: "An estimated conversion of the workers bonus in their local currency to USD. The conversion is done getting the latest available conversion rate"
    value_format: "0.00"
  }

  dimension: target_annual_bonus_pct_base_pay {
    type: number
    sql: ${TABLE}.target_annual_bonus_pct_base_pay ;;
    description: "The percentage that the bonus corresponds to the base pay salary"
  }

  dimension: target_annual_bonus_pct_total_compensation {
    type: number
    sql: ${TABLE}.target_annual_bonus_pct_total_compensation ;;
    description: "The percentage that the bonus corresponds to the total compensation (base pay + bonus amount)"
  }

  dimension_group: commission_effective {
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
    sql: ${TABLE}.commission_effective_date ;;
    description: "The effective date of commission variable compensation"
  }

  dimension: commission_currency {
    type: string
    sql: ${TABLE}.commission_currency ;;
    description: "The currency of the commission"
  }

  dimension: commission_type {
    type: string
    sql: ${TABLE}.commission_type ;;
    description: "The commission type"
  }

  dimension: commission_frequency {
    type: string
    sql: ${TABLE}.commission_frequency ;;
    description: "The frequency that the commission is paid"
  }

  dimension: on_target_commission {
    type: number
    sql: ${TABLE}.on_target_commission ;;
    description: "The amount paid for the commission"
  }

  dimension: target_commission_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_commission_amount_estimated_usd ;;
    description: "An estimated conversion of the workers commission in their local currency to USD. The conversion is done getting the latest available conversion rate"
    value_format: "0.00"
  }

  dimension: commission_split_percentage {
    type: number
    sql: ${TABLE}.commission_split_percentage ;;
    description: ""
  }

  dimension: equity_level {
    type: string
    sql: ${TABLE}.equity_level ;;
    description: ""
  }

  dimension: is_salesforce_user {
    type: yesno
    sql: ${TABLE}.is_salesforce_user ;;
    description: "Boolean indicating if the worker is a Salesforce user"
  }

  dimension: sfdc_team {
    type: string
    sql: ${TABLE}.sfdc_team ;;
    description: "The Salesforce Team of the worker"
  }

  dimension: sfdc_products {
    type: string
    sql: ${TABLE}.sfdc_products ;;
    description: "The Salesforce Products of the worker"
  }

  dimension: sfdc_sales_lead {
    type: string
    sql: ${TABLE}.sfdc_sales_lead ;;
    description: "The Salesforce Sales Lead of the worker"
  }

  dimension: salesforce_region {
    type: string
    sql: ${TABLE}.salesforce_region ;;
    description: "The sales region the user is supporting"
  }

  dimension: salesforce_sub_region {
    type: string
    sql: ${TABLE}.salesforce_sub_region ;;
    description: "Sales subregion the user is supporting"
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
    description: "The worker sales subregion
    "
  }

  dimension: user_sales_segment {
    type: string
    sql: ${TABLE}.user_sales_segment ;;
    description: "Segment the user is supporting, mapped to SMB / MM / ENT. In case of multiple segments specified no_business_unit_attributed will be used"
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.timezone ;;
    description: "The timezone of the worker."
  }

  dimension: ats_request_number {
    type: string
    sql: ${TABLE}.ats_request_number ;;
    description: "The request number of the ATS"
  }

  dimension: referred_by {
    type: string
    sql: ${TABLE}.referred_by ;;
    description: "The person that referred the worker"
  }

  dimension: is_rehire {
    type: yesno
    sql: ${TABLE}.is_rehire ;;
    description: "Boolean indicating if the worker is a rehire"
  }

  dimension: source_ats {
    type: string
    sql: ${TABLE}.source_ats ;;
    description: "The source ATS"
  }

  dimension: is_sponsored_by_deel {
    type: yesno
    sql: ${TABLE}.is_sponsored_by_deel ;;
    description: ""
  }

  dimension: is_hybrid {
    type: yesno
    sql: ${TABLE}.is_hybrid ;;
    description: "Boolean indicating if the worker is a hybrid"
  }

  dimension: tax_doc_name {
    type: string
    sql: ${TABLE}.tax_doc_name ;;
    description: "The name of the document used for tax purposes"
  }

  dimension: tax_doc_number {
    type: string
    sql: ${TABLE}.tax_doc_number ;;
    description: "The number of the document in the tax doc name field"
  }

  dimension: ssn {
    type: string
    sql: ${TABLE}.ssn ;;
    description: "The Social Security Number of the person linked to the hris profile"
  }

  dimension_group: loaded_at {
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
    sql: ${TABLE}.loaded_at ;;
    description: "Timestamp of the time the table was built"
  }

    dimension: week_day_worker_start {
    type: string
    sql: case dayname(${worker_start_date})
      when 'Mon' then 'Monday'
      when 'Tue' then 'Tuesday'
      when 'Wed' then 'Wednesday'
      when 'Thu' then 'Thursday'
      when 'Fri' then 'Friday'
      when 'Sat' then 'Saturday'
      when 'Sun' then 'Sunday' end;;
  }


  dimension: job_level_group {
    type: string
    sql: ${TABLE}.job_level_group ;;
    description: "The group based on the job level. E.g.: (Executive, People Manager, Support)"
  }

  dimension: has_open_investigation {
    type: yesno
    sql: ${TABLE}.has_open_investigation ;;
    description: "Indicates if the worker has an open investigation regarding Policy Violation or Workplace conflict"
  }

  dimension: is_currently_on_pip {
    type: yesno
    sql: ${TABLE}.is_currently_on_pip ;;
    description: "Indicates if the worker is currently on PIP (Performance Improvement Plan)"
  }

  dimension: had_pip_in_last_6_months {
    type: yesno
    sql: ${TABLE}.had_pip_in_last_6_months ;;
    description: "Indicates if the worker was on PIP in the last 6 months"
  }

  dimension: has_received_1_or_2 {
    type: yesno
    sql: ${TABLE}.has_received_1_or_2 ;;
    description: "Indicates if the worker has received scores 1 or 2 in the last 2 PMCs"
  }

  dimension: is_eligible_mobility {
    type: yesno
    sql: ${TABLE}.is_eligible_mobility ;;
    description: "Indicates if the worker is eligible for mobility"
  }

#}

}
