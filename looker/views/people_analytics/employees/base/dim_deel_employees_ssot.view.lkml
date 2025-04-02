view: dim_deel_employees_ssot {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_employees.dim_deel_employees_hris
   -- if prod -- people_analytics.dbt_employees.dim_deel_employees_hris
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:07/09/24;;
## Updated date:12/16/24;;
## Description:'';;

#}
##################
#------SETS------#
##################

#{

# ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      preferred_first_name,
      preferred_last_name,
      preferred_name,
      department

    ]
  }

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: deel_workers_hris_id {
    type: string
    sql: ${TABLE}.deel_workers_hris_id ;;
    description: "The unique key for the table. It is built from the worker ID, contract oid, employment terms ID and work statement ID"
  }

  dimension: hris_profile_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.hris_profile_id ;;
    description: "The profile id of a worker on Deel HRIS."
  }

  dimension: hris_employment_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.hris_employment_id ;;
    description: "Reference to the hris employment"
  }

  dimension: client_legal_entity_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Reference to the client legal entity"
  }

  dimension: team_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.team_id ;;
    description: "Reference to Team"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Reference to the contract"
  }

  dimension: contract_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.contract_id ;;
    description: "The id of the contract"
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: ""
  }

  dimension: is_primary {
    type: yesno
    sql: ${TABLE}.is_primary ;;
    description: ""
  }

  dimension: worker_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: sfdc_user_id {
    type: string
    sql: ${TABLE}.sfdc_user_id ;;
    description: "The Salesforce user ID of that worker"
  }

  dimension: is_salesforce_user {
    type: yesno
    sql: ${TABLE}.is_salesforce_user ;;
    description: "Boolean indicating if the worker is a Salesforce user"
  }

  dimension: preferred_first_name {
    type: string
    sql: ${TABLE}.preferred_first_name ;;
    description: "The worker preferred first name"
  }

  dimension: preferred_last_name {
    type: string
    sql: ${TABLE}.preferred_last_name ;;
    description: "The worker preferred last name"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }

  dimension: legal_first_name {
    type: string
    sql: ${TABLE}.legal_first_name ;;
    description: "The worker legal first name"
  }

  dimension: legal_middle_name {
    type: string
    sql: ${TABLE}.legal_middle_name ;;
    description: "The worker legal middle name"
  }

  dimension: legal_last_name {
    type: string
    sql: ${TABLE}.legal_last_name ;;
    description: "The worker legal last name"
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }

  dimension: invite_email {
    type: string
    sql: ${TABLE}.invite_email ;;
    description: "The email for invite"
  }

  dimension: personal_email {
    type: string
    sql: ${TABLE}.personal_email ;;
    description: "The worker personal email"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: ""
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}.phone_number ;;
    description: "phone number"
  }

  dimension: date_of_birth {
    type: date
    sql: ${TABLE}.date_of_birth ;;
    description: "DOB of the person linked to the hris profile"
  }

  dimension: birthday {
    type: string
    sql: ${TABLE}.birthday ;;
    description: "Birthday of the person linked to the hris profile"
  }

  dimension: ssn {
    type: string
    sql: ${TABLE}.ssn ;;
    description: "The Social Security Number of the person linked to the hris profile"
  }

  dimension: passport_number {
    type: string
    sql: ${TABLE}.passport_number ;;
    description: "The passport number of the person linked to the hris profile"
  }

  dimension: full_address {
    type: string
    sql: ${TABLE}.full_address ;;
    description: "The full address (street, city, state_province, zip, country) of the worker"
  }

  dimension: zip_code {
    type: string
    sql: ${TABLE}.zip_code ;;
    description: ""
  }

  dimension: street {
    type: string
    sql: ${TABLE}.street ;;
    description: "Street address"
  }

  dimension: state_province {
    type: string
    sql: ${TABLE}.state_province ;;
    description: "Address state/province"
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "Address city"
  }

  dimension: residence_country_code {
    type: string
    sql: ${TABLE}.residence_country_code ;;
    description: "Employment country code"
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}.residence_country ;;
    description: "Employment country"
  }

  dimension: contract_country_code {
    type: string
    sql: ${TABLE}.contract_country_code ;;
    description: "The contract country code"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "The contract country"
  }

  dimension: region_tier {
    type: string
    sql: ${TABLE}.region_tier ;;
    description: "Tier of the region"
  }

  dimension: year_end_compensation_increase_pct {
    type: string
    sql: ${TABLE}.year_end_compensation_increase_pct ;;
    description: ""
  }

  dimension: base_pay_currency {
    type: string
    sql: ${TABLE}.base_pay_currency ;;
    description: "The currency of the base pay"
  }

  dimension: base_pay_scale {
    type: string
    sql: ${TABLE}.base_pay_scale ;;
    description: "If the base pay is paid in a monthly, annually or any other scale."
  }

  dimension: base_pay_rate {
    type: number
    sql: ${TABLE}.base_pay_rate ;;
    description: "The amount paid corresponding to the indicated scale"
  }

  dimension: base_annual_compensation {
    type: number
    sql: ${TABLE}.base_annual_compensation ;;
    description: "The base pay amount standardized as an annual payment"
  }

  dimension: estimated_usd_base_annual_compensation {
    type: number
    sql: ${TABLE}.estimated_usd_base_annual_compensation ;;
    description: ""
  }

  dimension_group: bonus_effective_date {
    type: time
    timeframes: [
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
    description: "The paid amount for the bonus"
  }

  dimension: target_annual_bonus {
    type: number
    sql: ${TABLE}.target_annual_bonus ;;
    description: "The normalized annual amount for a variable compensation"
  }

  dimension: target_bonus_annual_amount_estimated_usd {
    type: number
    sql: ${TABLE}.target_bonus_annual_amount_estimated_usd ;;
    description: ""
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

  dimension_group: commission_effective_date {
    type: time
    timeframes: [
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
    description: ""
  }

  dimension: offer_accepted_date {
    type: string
    sql: ${TABLE}.offer_accepted_date ;;
    description: "The date when the offer was accepted"
  }

  dimension_group: start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.start_date ;;
    description: "Start date of the person linked to the hris profile"
  }

  dimension_group: contract_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_start_date ;;
    description: ""
  }

    dimension_group: original_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.original_start_date ;;
    description: "The start date when the worker started for the first time"
  }

  dimension_group: completion_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completion_date ;;
    description: "Date when the employment finishes"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The simplified status of a worker. It comprises only the following statuses: Active, terminated and onboarding"
  }

  dimension: detailed_status {
    type: string
    sql: ${TABLE}.detailed_status ;;
    description: "The detailed status of a worker. Some examples are: offboarding, pending_invite, onboarding_at_risk"
  }

  dimension: is_worker_active_today_contract {
    type: yesno
    sql: ${TABLE}.is_worker_active_today_contract ;;
    description: "Boolean to indicate if the workers contract is active, that is, it began in the past and has not yet been terminated"
  }

  dimension: is_contract_active_now {
    type: yesno
    sql: ${TABLE}.is_contract_active_now ;;
    description: "Boolean showing whether the contract is currently active or not"
    }

  dimension: tenure_days {
    type: number
    sql: ${TABLE}.tenure_days ;;
    description: "How many completed days the worker is in Deel. If the worker was terminated, it indicates how many days the worker was in Deel from the start date until the termination date"
  }

  dimension: contract_tenure_days {
    type: number
    sql: ${TABLE}.contract_tenure_days ;;
    description: "How many completed days the worker is in the contract. If the worker was terminated, it indicates how many days the worker was in the contract from the start date until the termination date"
  }

  dimension: tenure_months {
    type: number
    sql: ${TABLE}.tenure_months ;;
    description: "How many completed months the worker is in Deel. If the worker was terminated, it indicates how many months the worker was in Deel from the start date until the termination date"
  }

  dimension: tenure_years {
    type: number
    sql: ${TABLE}.tenure_years ;;
    description: "How many completed years the worker is in Deel. If the worker was terminated, it indicates how many years the worker was in Deel from the start date until the termination date"
  }

  dimension: tenure_tier {
    type: string
    sql: ${TABLE}.tenure_tier ;;
    description: "Tiers from tenure days. It has the following values: 0-5 months, 6-11 months, 1-2 years and 2+ years."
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

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the contract, whether a contractor or full time employee (fte)"
  }

  dimension: overtime_exemption {
    type: string
    sql: ${TABLE}.overtime_exemption ;;
    description: ""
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

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "In what Finance Department the worker belongs to"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: ""
  }

  dimension: department_route {
    type: string
    sql: ${TABLE}.department_route ;;
    description: "The hierarchy structure of the departments. Each entry in the department route is called tier, that can go to 1 to 6 tiers."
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

  dimension: department_tier_6 {
    type: string
    sql: ${TABLE}.department_tier_6 ;;
    description: "The sixth department in the department route hierarchy"
  }

  dimension: department_tier_7 {
    type: string
    sql: ${TABLE}.department_tier_7 ;;
    description: "The seventh department in the department route hierarchy"
  }

  dimension: department_tier_8 {
    type: string
    sql: ${TABLE}.department_tier_8 ;;
    description: "The eighth department in the department route hierarchy"
  }

  dimension: department_tier_9 {
    type: string
    sql: ${TABLE}.department_tier_9 ;;
    description: "The ninth department in the department route hierarchy"
  }

  dimension: business_control {
    type: string
    sql: ${TABLE}.business_control ;;
    description: "Auxiliary temporary field to transitioning from one department to two departments"
  }

  dimension: hr_business_partner {
    type: string
    sql: ${TABLE}.hr_business_partner ;;
    description: "The HR Business Partner (HRBP) assigned to the worker"
  }

  dimension: hrbp_email {
    type: string
    sql: ${TABLE}.hrbp_email ;;
    description: ""
  }

  dimension: dept_head {
    type: string
    sql: ${TABLE}.dept_head ;;
    description: ""
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "The worker team"
  }

  dimension: people_list_group {
    type: string
    sql: ${TABLE}.people_list_group ;;
    description: "Relates to the Group field on the people list module in Deel HR"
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

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "Boolean showing if the worker is a manager"
  }

  dimension: count_direct_reports {
    type: number
    sql: ${TABLE}.count_direct_reports ;;
    description: "The number of direct reports a manager has"
  }

  dimension: manager_hris_profile_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.manager_hris_profile_id ;;
    description: "The hris profile id of the worker manager"
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker manager"
  }

  dimension: manager_first_name {
    type: string
    sql: ${TABLE}.manager_first_name ;;
    description: "The first name of the worker manager"
  }

  dimension: manager_last_name {
    type: string
    sql: ${TABLE}.manager_last_name ;;
    description: "The last name of the worker manager"
  }

  dimension: manager_work_email {
    type: string
    sql: ${TABLE}.manager_work_email ;;
    description: "The work email of the worker manager"
  }

  dimension: manager_worker_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.manager_worker_id ;;
    description: "The worker id the worker manager"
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

  dimension: sales_region {
    type: string
    sql: ${TABLE}.sales_region ;;
    description: "The worker sales region"
  }

  dimension: sales_subregion {
    type: string
    sql: ${TABLE}.sales_subregion ;;
    description: ""
  }

  dimension: sales_segment {
    type: string
    sql: ${TABLE}.sales_segment ;;
    description: "The worker sales segment"
  }

  dimension: sales_product_line {
    type: string
    sql: ${TABLE}.sales_product_line ;;
    description: "The worker sales product line"
  }

  dimension: sales_team {
    type: string
    sql: ${TABLE}.sales_team ;;
    description: "The worker sales team"
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}.seniority_level ;;
    description: "Employment seniority level"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

  dimension: location {
    type: string
    sql: ${TABLE}.location ;;
    description: "The worker location"
  }

  dimension: duties {
    type: string
    sql: ${TABLE}.duties ;;
    description: "The worker duties"
  }

  dimension: weekly_hours {
    type: string
    sql: ${TABLE}.weekly_hours ;;
    description: "The worker weekly hours"
  }

  dimension: is_termination_addressable {
    type: yesno
    sql: ${TABLE}.is_termination_addressable ;;
    description: "True if the termination is addressable"
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}.termination_reason ;;
    description: "Technical name indicating termination reason"
  }

  dimension: custom_termination_reason {
    type: string
    sql: ${TABLE}.custom_termination_reason ;;
    description: "A field where the customer can write with they own words what was the reason for termination"
  }

  dimension_group: termination_end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.termination_end_date ;;
    description: "Actual end date associated with the termination object for the contract"
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "type of termination reason (BOTH, CLIENT, CONTRACTOR)"
  }

  dimension: hris_termination_additional_details {
    type: string
    sql: ${TABLE}.hris_termination_additional_details ;;
    description: ""
  }

  dimension: termination_impact {
    type: string
    sql: ${TABLE}.termination_impact ;;
    description: "Impact of termination, primary values are regrettable / non-regrettable"
  }

  dimension: hris_termination_executed_by {
    type: number
    sql: ${TABLE}.hris_termination_executed_by ;;
    description: ""
  }

  dimension: hris_termination_severance_amount {
    type: string
    sql: ${TABLE}.hris_termination_severance_amount ;;
    description: "The severance amount of the termination"
  }

  dimension: hris_eligible_for_rehire_reason {
    type: string
    sql: ${TABLE}.hris_eligible_for_rehire_reason ;;
    description: "The reason indicating why the worker is eligible for being rehired"
  }

  dimension: is_eligible_for_rehire {
    type: yesno
    sql: ${TABLE}.is_eligible_for_rehire ;;
    description: "Boolean indicating if the worker is eligible for being rehired"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}.nationality ;;
    description: "The nationality of the worker"
  }

  dimension: eeo_reporting_classification {
    type: string
    sql: ${TABLE}.eeo_reporting_classification ;;
    description: ""
  }

  dimension: options_holder_type {
    type: string
    sql: ${TABLE}.options_holder_type ;;
    description: "The type of the options holder"
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.timezone ;;
    description: "Selected timezone of user"
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region in the world where the worker is assigned"
  }

  dimension: tshirt_size {
    type: string
    sql: ${TABLE}.tshirt_size ;;
    description: "Worker size of tshirt"
  }

  dimension: ats_request_number {
    type: string
    sql: ${TABLE}.ats_request_number ;;
    description: "The request number of the ATS"
  }

  dimension: source_ats {
    type: string
    sql: ${TABLE}.source_ats ;;
    description: "The source ATS"
  }

  dimension: is_rehire {
    type: string
    sql: ${TABLE}.is_rehire ;;
    description: "Boolean indicating if the worker is a rehire"
  }

  dimension: referred_by {
    type: string
    sql: ${TABLE}.referred_by ;;
    description: "The person that referred the worker"
  }

  dimension: is_hybrid {
    type: string
    sql: ${TABLE}.is_hybrid ;;
    description: "Boolean indicating if the worker is a hybrid"
  }

  dimension: dietary_restrictions {
    type: string
    sql: ${TABLE}.dietary_restrictions ;;
    description: "Worker dietary restrictions"
  }

  dimension: language {
    type: string
    sql: ${TABLE}.language ;;
    description: "Worker main language"
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}.visa_type ;;
    description: ""
  }

  dimension_group: visa_expiration_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.visa_expiration_date ;;
    description: ""
  }

  dimension: is_on_visa {
    type: yesno
    sql: ${TABLE}.is_on_visa ;;
    description: ""
  }

  dimension: is_sponsored_by_deel {
    type: yesno
    sql: ${TABLE}.is_sponsored_by_deel ;;
    description: ""
  }

  dimension: min_pto_date_last_4_weeks {
    type: date
    sql: ${TABLE}.min_pto_date_last_4_weeks ;;
    description: "The minimum PTO date in the last 4 weeks"
  }

  dimension: max_pto_date_last_4_weeks {
    type: date
    sql: ${TABLE}.max_pto_date_last_4_weeks ;;
    description: "The maximum PTO date in the last 4 weeks"
  }

  dimension: is_on_pto_now {
    type: yesno
    sql: ${TABLE}.is_on_pto_now ;;
    description: "Boolean indicating if worker is on PTO now"
  }

  dimension: was_on_pto_in_past_4_weeks {
    type: yesno
    sql: ${TABLE}.was_on_pto_in_past_4_weeks ;;
    description: "Boolean indicating if worker was on PTO in the last 4 weeks"
  }

  dimension: has_pto_in_next_4_weeks {
    type: yesno
    sql: ${TABLE}.has_pto_in_next_4_weeks ;;
    description: "Boolean indicating if worker will have PTO in the next 4 weeks"
  }

  dimension: employment_terms_id {
    type: string
    sql: ${TABLE}.employment_terms_id ;;
    description: "Reference to employment.employment_terms data source"
  }

  dimension: work_statement_id {
    type: string
    sql: ${TABLE}.work_statement_id ;;
    description: "Reference to public.workStatements data source"
  }

  dimension: employment_team_id {
    type: number
    value_format_name: id
    sql: ${TABLE}.employment_team_id ;;
    description: ""
  }

  dimension: employment_term_status {
    type: string
    sql: ${TABLE}.employment_term_status ;;
    description: "The status of the employment contract. Active means the records refers to the most current employment term, even for an inactive contract"
  }

  dimension: employment_job_title {
    type: string
    sql: ${TABLE}.employment_job_title ;;
    description: ""
  }

  dimension: job_title_clean {
    type: string
    sql: ${TABLE}.job_title_clean ;;
    description: "Includes clean job title from the steps in salary insights pipeline. Null when job_title is null"
  }

  dimension: seniority_level_clean {
    type: string
    sql: ${TABLE}.seniority_level_clean ;;
    description: "Includes the final seniority level to be used, which is either the one from dim_contracts table or the one extracted from job_title. 
  In the cases where neither of this information is available, it is assumed to be '2' (mid seniority level)"
  }

  dimension: scope {
    type: string
    sql: ${TABLE}.scope ;;
    description: "Employment scope"
  }

  dimension: et_state {
    type: string
    sql: ${TABLE}.et_state ;;
    description: ""
  }

  dimension: et_country {
    type: string
    sql: ${TABLE}.et_country ;;
    description: ""
  }

  dimension: et_compensation_scale {
    type: string
    sql: ${TABLE}.et_compensation_scale ;;
    description: "Contract compensation scale"
  }

  dimension: et_compensation_currency {
    type: string
    sql: ${TABLE}.et_compensation_currency ;;
    description: "Currency chosen by the contract in the term of employment to receive the money"
  }

  dimension: et_compensation_rate {
    type: number
    sql: ${TABLE}.et_compensation_rate ;;
    description: "The compensation rate (gross value) in contract payment currency"
  }

  dimension: et_annualized_compensation_estimated {
    type: number
    sql: ${TABLE}.et_annualized_compensation_estimated ;;
    description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: et_compensation_rate_usd {
    type: number
    sql: ${TABLE}.et_compensation_rate_usd ;;
    description: "The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)"
  }

  dimension: et_annualized_compensation_estimated_usd {
    type: number
    sql: ${TABLE}.et_annualized_compensation_estimated_usd ;;
    description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: et_annualized_earnings {
    type: number
    sql: ${TABLE}.et_annualized_earnings ;;
    description: "It is the annualized amount, in local currency, for the contract's earnings based in the paid invoices 
for the last three months from the last paid invoice.        "
  }

  dimension: et_annualized_earnings_usd {
    type: number
    sql: ${TABLE}.et_annualized_earnings_usd ;;
    description: "It is the annualized amount, in USD, for the contract's earnings based in the paid invoices 
for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd)"
  }

  dimension: is_active_employment_term {
    type: yesno
    sql: ${TABLE}.is_active_employment_term ;;
    description: ""
  }

  dimension: is_missing_contract {
    type: yesno
    sql: ${TABLE}.is_missing_contract ;;
    description: "TRUE if the contract is missing in public.hris_employments data source (source of the active employment term records)"
  }

  dimension: expected_end_date {
    type: date
    sql: ${TABLE}.expected_end_date ;;
    description: "Date when the employment is expected to end"
  }

  dimension: actual_end_date {
    type: date
    sql: ${TABLE}.actual_end_date ;;
    description: "Date when the employment ends"
  }

  dimension: end_date {
    type: date
    sql: ${TABLE}.end_date ;;
    description: "Date when the employment ends. In case of missing the end date, the expected end date will be stored"
  }

  dimension: employment_term_effective_date {
    type: date
    sql: ${TABLE}.employment_term_effective_date ;;
    description: "The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts"
  }

  dimension: is_last_amendment {
    type: yesno
    sql: ${TABLE}.is_last_amendment ;;
    description: "Flag to indicate if the amendment is the last one for a given contract"
  }

  dimension: et_effective_from {
    type: date
    sql: ${TABLE}.et_effective_from ;;
    description: "The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts"
  }

  dimension: et_effective_to {
    type: date
    sql: ${TABLE}.et_effective_to ;;
    description: "The date in where the employment term/work statement/amendment stops being valid"
  }

  dimension: is_future_contract {
    type: yesno
    sql: ${TABLE}.is_future_contract ;;
    description: "Boolean to indicate if the contract start date is in a future date"
  }

  dimension: is_worker_active_today_amendment {
    type: yesno
    sql: ${TABLE}.is_worker_active_today_amendment ;;
    description: "Boolean to indicate if the workers amendment is active, that is, it began in the past and has not yet been terminated"
  }

  dimension: is_worker_active_today_row {
    type: yesno
    sql: ${TABLE}.is_worker_active_today_row ;;
    description: "Boolean to indicate what is the active row for an worker that is active today, that means flagging the row where both the contract and amendment is active for a given worker"
  }

  dimension: is_worker_active {
    type: yesno
    sql: ${TABLE}.is_worker_active ;;
    description: "Boolean indicating if the worker is active. Checks if they have already started and didn't terminate yet."
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: "Worker identification value for gender"
  }

  dimension: ethnicity {
    type: string
    sql: ${TABLE}.ethnicity ;;
    description: "Worker identification value for ethnicity"
  }

  dimension: pronouns {
    type: string
    sql: ${TABLE}.pronouns ;;
    description: ""
  }

  dimension: disability_status {
    type: string
    sql: ${TABLE}.disability_status ;;
    description: ""
  }

  dimension: neurodiversity {
    type: string
    sql: ${TABLE}.neurodiversity ;;
    description: ""
  }

  dimension: religious_beliefs {
    type: string
    sql: ${TABLE}.religious_beliefs ;;
    description: ""
  }

  dimension: veteran_status {
    type: string
    sql: ${TABLE}.veteran_status ;;
    description: ""
  }

  dimension: sexual_orientation {
    type: string
    sql: ${TABLE}.sexual_orientation ;;
    description: ""
  }

  dimension: is_last_record {
    type: yesno
    sql: ${TABLE}.is_last_record ;;
    description: "Boolean to indicate if that is the last record that we have for a given worker, whether they are still active or not. In case of a terminated worker, it indicates what was the contract that was terminated last, along with its amendment. There is only one last record for each worker ID. The exception is hybrid workers, that have two active contracts at the same time."
  }

  dimension: is_new_hire {
    type: yesno
    sql: ${TABLE}.is_new_hire ;;
    description: "Boolean to indicate if some worker is a new hire, that is, if the worker has a contract in the future and does not have any past contracts."
  }

  dimension: flc_multiplier {
    type: number
    sql: ${TABLE}.flc_multiplier ;;
    description: ""
  }

  dimension: monthly_benefits_plan_cost_usd {
    type: number
    sql: ${TABLE}.monthly_benefits_plan_cost_usd ;;
    description: ""
  }

  dimension: sot_finance_department {
    type: string
    sql: ${TABLE}.sot_finance_department ;;
    description: "Source of truth finance department. 
    This column comes from Deel Org Hierarchy Structure - HRIS Implementation and will be used for checking if the finance departments in Deel are correct"
  }

  dimension: is_correct_finance_department {
    type: yesno
    sql: ${TABLE}.is_correct_finance_department ;;
    description: "Boolean for PEOPLE Ops control. 
      It will indicate if the finance_deparment and sot_finance_department columns are aligned"
  }

  dimension: manager_route {
    type: string
    sql: ${TABLE}.manager_route ;;
    description: "The hierarchy structure of the managers. 
      It brings the name of every manager beginning from the direct manager all the way up to the CEO."
  }

  dimension: salesforce_region {
    type: string
    sql: ${TABLE}.salesforce_region ;;
    description: ""
  }

  dimension: salesforce_sub_region {
    type: string
    sql: ${TABLE}.salesforce_sub_region ;;
    description: ""
  }

  dimension: user_sales_segment {
    type: string
    sql: ${TABLE}.user_sales_segment ;;
    description: ""
  }

#}

}
