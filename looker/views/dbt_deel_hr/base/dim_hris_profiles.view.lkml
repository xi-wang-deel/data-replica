view: dim_hris_profiles {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_core.dim_hris_profiles
   -- if prod -- analytics.dbt_core.dim_hris_profiles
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
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: hris_profile_oid {
    type: string
    sql: ${TABLE}.hris_profile_oid ;;
    description: ""
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "User id to profile table"
  }

  dimension: address_id {
    type: number
    sql: ${TABLE}.address_id ;;
    description: ""
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "User slack id"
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

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of user"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "User state"
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "User email"
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}.nationality ;;
    description: "User nationality"
  }

  dimension: eor_equity_enabled_as_type {
    type: string
    sql: ${TABLE}.eor_equity_enabled_as_type ;;
    description: "Type of grant that the profile is enabled to Equity service. (Deel or direct grant)"
  }

  dimension: missclassification_status {
    type: string
    sql: ${TABLE}.missclassification_status ;;
    description: "The status of the assessment"
  }

  dimension: misclassification_assessment_result {
    type: string
    sql: ${TABLE}.misclassification_assessment_result ;;
    description: "The result of the misclassification assessment, the type of worker suggested"
  }

  dimension: is_hris_profile_active {
    type: yesno
    sql: ${TABLE}.is_hris_profile_active ;;
    description: "Boolean retuns true if hris profile has at least 1 active contract attach to it"
  }

  dimension: has_active_eor_contract {
    type: yesno
    sql: ${TABLE}.has_active_eor_contract ;;
    description: "True if the hris profile has at least 1 active eor contract"
  }

  dimension: has_multiple_active_eor_contracts {
    type: yesno
    sql: ${TABLE}.has_multiple_active_eor_contracts ;;
    description: "True if the hris profile has more than 1 active eor contract"
  }

  dimension: has_active_non_eor_contracts {
    type: yesno
    sql: ${TABLE}.has_active_non_eor_contracts ;;
    description: "True if the hris profile has active contracts other than eor"
  }

  dimension: has_active_contracts_from_multiple_countries {
    type: yesno
    sql: ${TABLE}.has_active_contracts_from_multiple_countries ;;
    description: "True if the hris profile has active contracts from multiple countries"
  }

  dimension: is_hris_profile_equity_eligible {
    type: yesno
    sql: ${TABLE}.is_hris_profile_equity_eligible ;;
    description: "True if the hris profile is equity eligible.
Profiles are not eligible if any of the below is met:
- only has active shield contract
- has active eor contract but the hris profile is not enabled for eor equity service"
  }

  dimension: is_hris_profile_eor_equity_enabled {
    type: yesno
    sql: ${TABLE}.is_hris_profile_eor_equity_enabled ;;
    description: "True if the hris profile is enabled for eor equity service"
  }

  dimension: is_hris_profile_misclass_assesment_eligible {
    type: yesno
    sql: ${TABLE}.is_hris_profile_misclass_assesment_eligible ;;
    description: "Boolean returns true if hris profile has at least 1 active IC contract attach to it doesn't have shield or premium "
  }

  dimension: has_misclassification_assessment {
    type: yesno
    sql: ${TABLE}.has_misclassification_assessment ;;
    description: "Boolean returns true if hris profile has a misclassification_assessment"
  }

  dimension: date_of_birth {
    type: date
    sql: ${TABLE}.date_of_birth ;;
    description: ""
  }

  dimension: start_date {
    type: date
    sql: ${TABLE}.start_date ;;
    description: "Date of employee start"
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
  }

#}

}
