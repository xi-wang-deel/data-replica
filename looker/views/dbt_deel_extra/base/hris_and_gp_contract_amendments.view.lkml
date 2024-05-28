view: hris_and_gp_contract_amendments {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_contracts.hris_and_gp_contract_amendments
   -- if prod -- analytics.dbt_contracts.hris_and_gp_contract_amendments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:05/28/24;;
## Updated date:05/28/24;;
## Description:'View for storing amendments of hris and gp contracts.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: amendment_id {
    group_label: "Amendments"
    type: string
    sql: ${TABLE}.amendment_id ;;
    primary_key: yes
    description: "PK of the table"
  }

  dimension: contract_oid {
    type: string
    group_label: "Contract info"
    sql: ${TABLE}.contract_oid ;;
    description: "reference to the contract table"
  }

  dimension: signed_by_client_profile_id {
    type: number
    group_label: "Amendments"
    sql: ${TABLE}.signed_by_client_profile_id ;;
    description: "id of the client that signed the amendment"
  }

  dimension: signed_by_worker_profile_id {
    type: number
    group_label: "Amendments"
    sql: ${TABLE}.signed_by_worker_profile_id ;;
    description: "id of the worker that signed the amendment"
  }

  dimension: organization_id {
    type: number
    group_label: "Contract info"
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: amendment_status {
    type: string
    group_label: "Amendments"
    sql: ${TABLE}.amendment_status ;;
    description: "status of the amendment"
  }

  dimension: change_reason {
    type: string
    group_label: "Amendments"
    sql: ${TABLE}.change_reason ;;
    description: "reason for the amendment"
  }

  dimension: file_key {
    type: string
    group_label: "Amendments"
    sql: ${TABLE}.file_key ;;
    description: "key where the exhibit of work is stored"
  }

  dimension: client_signature {
    type: string
    group_label: "Amendments"
    sql: ${TABLE}.client_signature ;;
    description: "client signature"
  }

  dimension: worker_signature {
    type: string
    group_label: "Amendments"
    sql: ${TABLE}.worker_signature ;;
    description: "worker signature"
  }

  dimension: contract_type_main {
    type: string
    group_label: "Contract info"
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: legal_company_name_clean {
    type: string
    group_label: "Contract info"
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean legal name of an organization"
  }

  dimension: is_contract_active {
    type: yesno
    group_label: "Contract info"
    sql: ${TABLE}.is_contract_active ;;
    description: "Boolean showing whether the contract is currently active or not"
  }

  dimension: is_effective_date_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_effective_date_changed ;;
    description: ""
  }

  dimension: is_division_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_division_changed ;;
    description: ""
  }

  dimension: is_variable_compensations_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_variable_compensations_changed ;;
    description: ""
  }

  dimension: is_rate_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_rate_changed ;;
    description: ""
  }

  dimension: is_per_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_per_changed ;;
    description: ""
  }

  dimension: is_agreement_start_date_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_agreement_start_date_changed ;;
    description: ""
  }

  dimension: is_agreement_creation_date_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_agreement_creation_date_changed ;;
    description: ""
  }

  dimension: is_start_date_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_start_date_changed ;;
    description: ""
  }

  dimension: is_employment_agreement_end_date_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_employment_agreement_end_date_changed ;;
    description: ""
  }

  dimension: is_street_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_street_changed ;;
    description: ""
  }

  dimension: is_city_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_city_changed ;;
    description: ""
  }

  dimension: is_state_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_state_changed ;;
    description: ""
  }

  dimension: is_zip_code_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_zip_code_changed ;;
    description: ""
  }

  dimension: is_country_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_country_changed ;;
    description: ""
  }

  dimension: is_work_email_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_work_email_changed ;;
    description: ""
  }

  dimension: is_employment_terms_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_employment_terms_changed ;;
    description: ""
  }

  dimension: is_seniority_level_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_seniority_level_changed ;;
    description: ""
  }

  dimension: is_birthday_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_birthday_changed ;;
    description: ""
  }

  dimension: is_legal_first_name_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_legal_first_name_changed ;;
    description: ""
  }

  dimension: is_legal_last_name_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_legal_last_name_changed ;;
    description: ""
  }

  dimension: is_personal_email_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_personal_email_changed ;;
    description: ""
  }

  dimension: is_phone_number_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_phone_number_changed ;;
    description: ""
  }

  dimension: is_preferred_name_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_preferred_name_changed ;;
    description: ""
  }

  dimension: is_employees_nationality_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_employees_nationality_changed ;;
    description: ""
  }

  dimension: is_work_location_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_work_location_changed ;;
    description: ""
  }

  dimension: is_department_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_department_changed ;;
    description: ""
  }

  dimension: is_direct_report_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_direct_report_changed ;;
    description: ""
  }

  dimension: is_direct_manager_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_direct_manager_changed ;;
    description: ""
  }

  dimension: is_employment_type_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_employment_type_changed ;;
    description: ""
  }

  dimension: is_part_time_percentage_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_part_time_percentage_changed ;;
    description: ""
  }

  dimension: is_job_title_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_job_title_changed ;;
    description: ""
  }

  dimension: is_blood_type_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_blood_type_changed ;;
    description: ""
  }

  dimension: is_modification_reason_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_modification_reason_changed ;;
    description: ""
  }

  dimension: is_custom_modification_reason_changed {
    type: yesno
    group_label: "Amended fields"
    sql: ${TABLE}.is_custom_modification_reason_changed ;;
    description: ""
  }

  dimension_group: worker_signed_at {
    type: time
    group_label: "Amendments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_signed_at ;;
    description: "date when the worker signed"
  }

  dimension_group: client_signed_at {
    type: time
    group_label: "Amendments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_signed_at ;;
    description: "date when the client signed"
  }

  dimension_group: effective_date {
    type: time
    group_label: "Amendments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_date ;;
    description: "date the amendment becomes active"
  }

  dimension_group: created_at {
    type: time
    group_label: "Amendments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "amendment creation date"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Amendments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "amendment updated date"
  }

  dimension_group: deleted_at {
    type: time
    group_label: "Amendments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deleted_at ;;
    description: "amendment deleted date"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_distinct_amendments {
    description: "Distinct count of amendments"
    type: count_distinct
    sql: ${amendment_id} ;;
    drill_fields: [detail*]
  }

  measure: count_distinct_organizations {
    description: "Distinct count of organizations"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }

#}

}
