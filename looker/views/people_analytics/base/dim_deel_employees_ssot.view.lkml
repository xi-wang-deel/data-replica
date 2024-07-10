view: dim_deel_employees_ssot {
  sql_table_name: 
   -- if dev -- people_dev_analytics.dbt_employees.dim_deel_employees_hris
   -- if prod -- people_analytics.dbt_employees.dim_deel_employees_hris
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:07/09/24;;
## Updated date:07/09/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

# ----- Sets of fields for drilling ------
 set: detail {
   fields: [
  legal_first_name,
  legal_middle_name,
  first_name,
  legal_entity_name,
  preferred_name,
  legal_last_name,
  middle_name,
  last_name
  ]
 }

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: hris_profile_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.hris_profile_id ;;
    description: "The profile id of a worker on Deel HRIS."
  }

  dimension: hris_employment_id {
    type: string
    sql: ${TABLE}.hris_employment_id ;;
    description: "Reference to the hris employment"
  }

  dimension: client_legal_entity_id {
    type: string
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Reference to the client legal entity"
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: "Reference to Team"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "The id of the contract"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: ""
  }

  dimension: worker_id {
    type: string
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: "First name of user"
  }

  dimension: middle_name {
    type: string
    sql: ${TABLE}.middle_name ;;
    description: "Middle name of user"
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name of user"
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

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Employment country code"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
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

  dimension: year_end_compensation_increase_pct {
    type: string
    sql: ${TABLE}.year_end_compensation_increase_pct ;;
    description: ""
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Employment compensation currency"
  }

  dimension: base_compensation {
    type: string
    sql: ${TABLE}.base_compensation ;;
    description: "Normalized annual base compensation"
  }

  dimension: target_annual_bonus {
    type: number
    sql: ${TABLE}.target_annual_bonus ;;
    description: "The normalized annual amount for a variable compensation"
  }

  dimension: target_annual_bonus_pct {
    type: string
    sql: ${TABLE}.target_annual_bonus_pct ;;
    description: "The percentage which the target annual bonus represents compared with the base compensation"
  }

  dimension: on_target_commission {
    type: number
    sql: ${TABLE}.on_target_commission ;;
    description: ""
  }

  dimension: commission_pct_split {
    type: string
    sql: ${TABLE}.commission_pct_split ;;
    description: "The percentage which the target commission represents compared with the base compensation"
  }

  dimension: ote_compensation {
    type: string
    sql: ${TABLE}.ote_compensation ;;
    description: "The sum of the target commission amount, base compensation and target bonus amount"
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
      year
    ]
    sql: ${TABLE}.start_date ;;
    description: "Start date of the person linked to the hris profile"
  }

  dimension: original_start_date {
    type: string
    sql: ${TABLE}.original_start_date ;;
    description: "The start date when the worker started for the first time"
  }

 dimension_group: completion_date {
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
    sql: ${TABLE}.completion_date ;;
    description: "Date when the employment finishes"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Employment hiring status"
  }

  dimension: is_contract_active_now {
    type: yesno
    sql: ${TABLE}.is_contract_active_now ;;
    description: "Boolean showing whether the contract is currently active or not"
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

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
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
    type: string
    sql: ${TABLE}.manager_hris_profile_id ;;
    description: "The hris profile id of the worker manager"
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

  dimension: teams {
    type: string
    sql: ${TABLE}.teams ;;
    description: "The worker teams"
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

  dimension: referred_by {
    type: string
    sql: ${TABLE}.referred_by ;;
    description: "The person that referred the worker"
  }

  dimension: ats_req_number {
    type: string
    sql: ${TABLE}.ats_req_number ;;
    description: "The worker ATS requisition number"
  }

  dimension: source_ats {
    type: string
    sql: ${TABLE}.source_ats ;;
    description: "The source ATS"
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

  dimension_group: termination_end_date {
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
    sql: ${TABLE}.termination_end_date ;;
    description: "Actual end date associated with the termination object for the contract"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: ethnicity {
    type: string
    sql: ${TABLE}.ethnicity ;;
    description: "Worker identification value for ethnicity"
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: "Worker identification value for gender"
  }

  dimension: eeo_reporting_classification {
    type: string
    sql: ${TABLE}.eeo_reporting_classification ;;
    description: ""
  }

  dimension: language {
    type: string
    sql: ${TABLE}.language ;;
    description: "Worker main language"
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

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
