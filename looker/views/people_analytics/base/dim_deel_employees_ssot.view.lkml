view: dim_deel_employees_ssot {
  sql_table_name:
   -- if dev -- sand_elijahe_analytics.dbt_employees.dim_deel_employees_hris
   -- if prod -- people_analytics.dbt_employees.dim_deel_employees_hris
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:05/20/24;;
## Updated date:05/20/24;;
## Description:None;;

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
    description: ""
  }

  dimension: hris_employment_id {
    type: string
    sql: ${TABLE}.hris_employment_id ;;
    description: ""
  }

  dimension: client_legal_entity_id {
    type: string
    sql: ${TABLE}.client_legal_entity_id ;;
    description: ""
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: ""
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: ""
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: ""
  }

  dimension: worker_id {
    type: string
    sql: ${TABLE}.worker_id ;;
    description: ""
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: ""
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: ""
  }

  dimension: middle_name {
    type: string
    sql: ${TABLE}.middle_name ;;
    description: ""
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: ""
  }

  dimension: legal_first_name {
    type: string
    sql: ${TABLE}.legal_first_name ;;
    description: ""
  }

  dimension: legal_middle_name {
    type: string
    sql: ${TABLE}.legal_middle_name ;;
    description: ""
  }

  dimension: legal_last_name {
    type: string
    sql: ${TABLE}.legal_last_name ;;
    description: ""
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: ""
  }

  dimension: invite_email {
    type: string
    sql: ${TABLE}.invite_email ;;
    description: ""
  }

  dimension: personal_email {
    type: string
    sql: ${TABLE}.personal_email ;;
    description: ""
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}.phone_number ;;
    description: ""
  }

  dimension: date_of_birth {
    type: date
    sql: ${TABLE}.date_of_birth ;;
    description: ""
  }

  dimension: birthday {
    type: string
    sql: ${TABLE}.birthday ;;
    description: ""
  }

  dimension: ssn {
    type: string
    sql: ${TABLE}.ssn ;;
    description: ""
  }

  dimension: passport_number {
    type: string
    sql: ${TABLE}.passport_number ;;
    description: ""
  }

  dimension: full_address {
    type: string
    sql: ${TABLE}.full_address ;;
    description: ""
  }

  dimension: street {
    type: string
    sql: ${TABLE}.street ;;
    description: ""
  }

  dimension: state_province {
    type: string
    sql: ${TABLE}.state_province ;;
    description: ""
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: ""
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: ""
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: ""
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: ""
  }

  dimension: year_end_compensation_increase_pct {
    type: string
    sql: ${TABLE}.year_end_compensation_increase_pct ;;
    description: ""
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: ""
  }

  dimension: base_compensation {
    type: string
    sql: ${TABLE}.base_compensation ;;
    description: ""
  }

  dimension: target_annual_bonus {
    type: number
    sql: ${TABLE}.target_annual_bonus ;;
    description: ""
  }

  dimension: target_annual_bonus_pct {
    type: string
    sql: ${TABLE}.target_annual_bonus_pct ;;
    description: ""
  }

  dimension: on_target_commision {
    type: number
    sql: ${TABLE}.on_target_commision ;;
    description: ""
  }

  dimension: commission_pct_split {
    type: string
    sql: ${TABLE}.commission_pct_split ;;
    description: ""
  }

  dimension: ote_compensation {
    type: string
    sql: ${TABLE}.ote_compensation ;;
    description: ""
  }

  dimension: offer_accepted_date {
    type: string
    sql: ${TABLE}.offer_accepted_date ;;
    description: ""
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
    description: ""
  }

  dimension: original_start_date {
    type: string
    sql: ${TABLE}.original_start_date ;;
    description: ""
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
    description: ""
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: ""
  }

  dimension: is_contract_active_now {
    type: yesno
    sql: ${TABLE}.is_contract_active_now ;;
    description: ""
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: ""
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: ""
  }

  dimension: overtime_exemption {
    type: string
    sql: ${TABLE}.overtime_exemption ;;
    description: ""
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: ""
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: ""
  }

  dimension: people_list_group {
    type: string
    sql: ${TABLE}.people_list_group ;;
    description: ""
  }

  dimension: manager_first_name {
    type: string
    sql: ${TABLE}.manager_first_name ;;
    description: ""
  }

  dimension: manager_last_name {
    type: string
    sql: ${TABLE}.manager_last_name ;;
    description: ""
  }

  dimension: is_manager {
    type: string
    sql: ${TABLE}.is_manager ;;
    description: ""
  }

  dimension: manager_hris_profile_id {
    type: string
    sql: ${TABLE}.manager_hris_profile_id ;;
    description: ""
  }

  dimension: manager_work_email {
    type: string
    sql: ${TABLE}.manager_work_email ;;
    description: ""
  }

  dimension: teams {
    type: string
    sql: ${TABLE}.teams ;;
    description: ""
  }

  dimension: sales_region {
    type: string
    sql: ${TABLE}.sales_region ;;
    description: ""
  }

  dimension: sales_segment {
    type: string
    sql: ${TABLE}.sales_segment ;;
    description: ""
  }

  dimension: sales_product_line {
    type: string
    sql: ${TABLE}.sales_product_line ;;
    description: ""
  }

  dimension: sales_team {
    type: string
    sql: ${TABLE}.sales_team ;;
    description: ""
  }

  dimension: seniority_level {
    type: string
    sql: ${TABLE}.seniority_level ;;
    description: ""
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: ""
  }

  dimension: location {
    type: string
    sql: ${TABLE}.location ;;
    description: ""
  }

  dimension: duties {
    type: string
    sql: ${TABLE}.duties ;;
    description: ""
  }

  dimension: weekly_hours {
    type: string
    sql: ${TABLE}.weekly_hours ;;
    description: ""
  }

  dimension: referred_by {
    type: string
    sql: ${TABLE}.referred_by ;;
    description: ""
  }

  dimension: ats_req_number {
    type: string
    sql: ${TABLE}.ats_req_number ;;
    description: ""
  }

  dimension: source_ats {
    type: string
    sql: ${TABLE}.source_ats ;;
    description: ""
  }

  dimension: is_termination_addressable {
    type: yesno
    sql: ${TABLE}.is_termination_addressable ;;
    description: ""
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}.termination_reason ;;
    description: ""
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
    description: ""
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: ""
  }

  dimension: ethnicity {
    type: string
    sql: ${TABLE}.ethnicity ;;
    description: ""
  }

  dimension: gender {
    type: string
    sql: ${TABLE}.gender ;;
    description: ""
  }

  dimension: eeo_reporting_classification {
    type: string
    sql: ${TABLE}.eeo_reporting_classification ;;
    description: ""
  }

  dimension: language {
    type: string
    sql: ${TABLE}.language ;;
    description: ""
  }

  dimension: options_holder_type {
    type: string
    sql: ${TABLE}.options_holder_type ;;
    description: ""
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.timezone ;;
    description: ""
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: ""
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: ""
  }

  dimension: tshirt_size {
    type: string
    sql: ${TABLE}.tshirt_size ;;
    description: ""
  }

  dimension: number_direct_reports {
    type: number
    sql: ${TABLE}.count_direct_reports ;;
    description: ""
  }

  dimension: min_pto_date_last_4_weeks {
    type: date
    sql: ${TABLE}.min_pto_date_last_4_weeks ;;
    description: ""
  }

  dimension: max_pto_date_last_4_weeks {
    type: date
    sql: ${TABLE}.max_pto_date_last_4_weeks ;;
    description: ""
  }

  dimension: is_on_pto_now {
    type: yesno
    sql: ${TABLE}.is_on_pto_now ;;
    description: ""
  }

  dimension: was_on_pto_in_past_4_weeks {
    type: yesno
    sql: ${TABLE}.was_on_pto_in_past_4_weeks ;;
    description: ""
  }

  dimension: has_pto_in_next_4_weeks {
    type: yesno
    sql: ${TABLE}.has_pto_in_next_4_weeks ;;
    description: ""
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
