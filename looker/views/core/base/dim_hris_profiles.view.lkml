access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: dim_hris_profiles {
  sql_table_name:
   -- if dev -- dev_analytics.core.dim_hris_profiles
   -- if prod -- analytics.core.dim_hris_profiles
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:09/05/24;;
## Updated date:09/05/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: hris_profile_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.hris_profile_id ;;
    description: "Primary key for each record"
    group_label: "IDs"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
    group_label: "IDs"
  }

  dimension: hris_profile_oid {
    type: string
    sql: ${TABLE}.hris_profile_oid ;;
    description: "User HRIS Profile OID"
    group_label: "IDs"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "User id to profile table"
    group_label: "IDs"
  }

  dimension: address_id {
    type: number
    sql: ${TABLE}.address_id ;;
    description: "User Address ID"
    group_label: "IDs"
  }

  dimension: external_id {
    type: number
    sql: ${TABLE}.external_id ;;
    description: "Id used by clients external to deel"
    group_label: "IDs"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "User slack id"
    required_access_grants: [can_access_pii_data]
    group_label: "IDs"
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: "First name of user"
    required_access_grants: [can_access_pii_data]
    group_label: "HRIS Profile info"
  }

  dimension: middle_name {
    type: string
    sql: ${TABLE}.middle_name ;;
    description: "Middle name of user"
    required_access_grants: [can_access_pii_data]
    group_label: "HRIS Profile info"
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name of user"
    required_access_grants: [can_access_pii_data]
    group_label: "HRIS Profile info"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of user"
    group_label: "HRIS Profile info"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "User state"
    group_label: "HRIS Profile info"
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "User email"
    required_access_grants: [can_access_pii_data]
    group_label: "HRIS Profile info"
  }


  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
    required_access_grants: [can_access_pii_data]
    group_label: "HRIS Profile info"
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}.nationality ;;
    description: "User nationality"
    group_label: "HRIS Profile info"
  }

  dimension: app_experience {
    type: string
    sql: ${TABLE}.app_experience ;;
    description: "App UX the worker sees. Only contains a value if it's different from the standard one."
    group_label: "HRIS Profile info"
  }

  dimension: eor_equity_enabled_as_type {
    type: string
    sql: ${TABLE}.eor_equity_enabled_as_type ;;
    description: "Type of grant that the profile is enabled to Equity service. (Deel or direct grant)"
    group_label: "EOR Equity info"
  }

  dimension: missclassification_status {
    type: string
    sql: ${TABLE}.missclassification_status ;;
    description: "The status of the assessment"
    group_label: "Misclassification info"
  }

  dimension: misclassification_assessment_result {
    type: string
    sql: ${TABLE}.misclassification_assessment_result ;;
    description: "The result of the misclassification assessment, the type of worker suggested"
    group_label: "Misclassification info"
  }

  dimension: equity_onboarding_source {
    type: string
    sql: ${TABLE}.equity_onboarding_source ;;
    description: "(ADMIN_ONBOARDING, SELF_ONBOARDING, CONTRACT_CREATION_ONBOARDING)"
    group_label: "EOR Equity info"
  }

  dimension: is_hris_profile_active {
    type: yesno
    sql: ${TABLE}.is_hris_profile_active ;;
    description: "Boolean retuns true if hris profile has at least 1 active contract attach to it"
    group_label: "HRIS Profile booleans"
  }

  dimension: has_active_eor_contract {
    type: yesno
    sql: ${TABLE}.has_active_eor_contract ;;
    description: "True if the hris profile has at least 1 active eor contract"
    group_label: "HRIS Profile booleans"
  }

  dimension: has_multiple_active_eor_contracts {
    type: yesno
    sql: ${TABLE}.has_multiple_active_eor_contracts ;;
    description: "True if the hris profile has more than 1 active eor contract"
    group_label: "HRIS Profile booleans"
  }

  dimension: has_approved_master_equity_grant {
    type: yesno
    sql: ${TABLE}.has_approved_master_equity_grant ;;
    description: "True if the worker has master equity grants manually approved by deel team. This is different than having a standard added equity grant as those do not need Deel approval to be added."
    group_label: "HRIS Profile booleans"
  }

  dimension: has_active_non_eor_contracts {
    type: yesno
    sql: ${TABLE}.has_active_non_eor_contracts ;;
    description: "True if the hris profile has active contracts other than eor"
    group_label: "HRIS Profile booleans"
  }

  dimension: has_active_contracts_from_multiple_countries {
    type: yesno
    sql: ${TABLE}.has_active_contracts_from_multiple_countries ;;
    description: "True if the hris profile has active contracts from multiple countries"
    group_label: "HRIS Profile booleans"
  }

  dimension: is_app_experience_lightweight {
    type: yesno
    sql: ${TABLE}.is_app_experience_lightweight ;;
    description: "True if the hris profile has lightweight UX in the App"
    group_label: "HRIS Profile booleans"
  }

  dimension: has_ic_health_insurance {
    type: yesno
    sql: ${TABLE}.has_ic_health_insurance ;;
    description: "True if the worker has ic health insurance feature"
    group_label: "HRIS Profile booleans"
  }

  dimension: is_hris_profile_equity_eligible {
    type: yesno
    sql: ${TABLE}.is_hris_profile_equity_eligible ;;
    description: "True if the hris profile is equity eligible.
Profiles are not eligible if any of the below is met:
- only has active shield contract
- has active eor contract but the hris profile is not enabled for eor equity service"
    group_label: "Equity info"
  }

  dimension: is_hris_profile_eor_equity_enabled {
    type: yesno
    sql: ${TABLE}.is_hris_profile_eor_equity_enabled ;;
    description: "True if the hris profile is enabled for eor equity service"
    group_label: "EOR Equity info"
  }

  dimension: class_assesment_eligible {
    type: yesno
    sql: ${TABLE}.class_assesment_eligible ;;
    description: "Boolean returns true if hris profile has at least 1 active IC contract attach to it doesn't have shield or premium"
    group_label: "Misclassification info"
  }

  dimension: has_misclassification_assessment {
    type: yesno
    sql: ${TABLE}.has_misclassification_assessment ;;
    description: "Boolean returns true if hris profile has a misclassification_assessment"
    group_label: "Misclassification info"
  }

  dimension: has_active_manager {
    type: yesno
    sql: ${TABLE}.has_active_manager ;;
    description: "True if the worker has any parent hris_profile_id with active contracts (active_direct_reports > 0)"
    group_label: "HRIS Profile info"
  }

  dimension: date_of_birth {
    type: date
    sql: ${TABLE}.date_of_birth ;;
    description: "Users Date of birth"
    required_access_grants: [can_access_pii_data]
    group_label: "HRIS Profile info"
  }

  dimension: start_date {
    type: date
    sql: ${TABLE}.start_date ;;
    description: "Date of employee start"
    group_label: "HRIS Profile info"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when record was created"
    group_label: "HRIS Profile info"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when record was last updated"
    group_label: "HRIS Profile info"
  }

  dimension_group: equity_enabled_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.equity_enabled_at ;;
    description: "Date when the profile was enabled to Equity service"
    group_label: "EOR Equity info"
  }

  dimension_group: equity_disabled_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.equity_disabled_at ;;
    description: "Date when the profile was disabled to Equity service"
    group_label: "EOR Equity info"
  }

#}

  dimension: direct_reports_count {
    type: number
    sql: ${TABLE}.direct_reports_count ;;
    description: "Count of the worker's child hris_profile_ids, regardless of their contract status. This should match the Admin worker profile page."
    group_label: "HRIS Profile info"
  }

  dimension: direct_reports_with_active_contracts_count {
    type: number
    sql: ${TABLE}.direct_reports_with_active_contracts_count ;;
    description: "Count of the worker's child hris_profile_ids with active contracts"
    group_label: "HRIS Profile info"
  }

  dimension: has_active_direct_reports {
    type: yesno
    sql: ${TABLE}.has_active_direct_reports ;;
    description: "Boolean returns true if hris profile has at least 1 child hris_profile_id with active contracts (Active Direct Reports > 0)"
    group_label: "HRIS Profile info"
  }

  dimension: is_department_filled {
    type: yesno
    sql: ${TABLE}.is_department_filled ;;
    description: "True if the worker has any department field filled."
    group_label: "HRIS Profile info"
  }

  measure: count {
    hidden: no
    type: count_distinct
    sql: ${hris_profile_id}  ;;
  }

}
