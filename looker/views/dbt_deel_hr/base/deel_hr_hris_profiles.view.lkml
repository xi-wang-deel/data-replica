view: deel_hr_hris_profiles {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_hris_profiles
    -- if prod -- analytics.dbt_deel_hr.deel_hr_hris_profiles
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description:'View for main hris profiles table';;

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

# Hidden fields contain PII. Ask to a data lead before surfacing any of the hidden fields to users

#{

  dimension: hris_profile_id {
    type: number
    primary_key: yes
    group_label: "Profile information"
    sql: ${TABLE}.hris_profile_id ;;
    description: "Primary key for each record"
  }

  dimension: organization_id {
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: oid {
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.oid ;;
    description: "Oid for each profile"
  }

  dimension: user_id {
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.user_id ;;
    description: "User id to profile table"
  }

  dimension: address_id {
    hidden: yes
    type: number
    group_label: "Profile information"
    sql: ${TABLE}.address_id ;;
    description: ""
  }

  dimension: slack_user_id {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.slack_user_id ;;
    description: "User slack id"
  }

  dimension: first_name {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.first_name ;;
    description: "First name of user"
  }

  dimension: middle_name {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.middle_name ;;
    description: "Middle name of user"
  }

  dimension: last_name {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.last_name ;;
    description: "Last name of user"
  }

  dimension: country {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.country ;;
    description: "Country of user"
  }

  dimension: state {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.state ;;
    description: "User state"
  }

  dimension: email {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.email ;;
    description: "User email"
  }

  dimension: work_email {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }

  dimension: nationality {
    hidden: yes
    type: string
    group_label: "Profile information"
    sql: ${TABLE}.nationality ;;
    description: "User nationality"
  }

  dimension: has_manual_equity {
    type: yesno
    group_label: "Profile equity information"
    sql: ${TABLE}.has_manual_equity ;;
    description: "Shows whether the source of the equity is manual."
  }

  dimension: has_equity_from_carta {
    type: yesno
    group_label: "Profile equity information"
    sql: ${TABLE}.has_equity_from_carta ;;
    description: "Shows whether the source of the equity is Carta"
  }


  dimension: is_hris_profile_active {
    type: yesno
    group_label: "Profile contract information"
    sql: ${TABLE}.is_hris_profile_active ;;
    description: "Boolean retuns true if hris profile has at least 1 active contract attach to it"
  }

  dimension: is_hris_profile_equity_eligible {
    type: yesno
    group_label: "Profile equity information"
    sql: ${TABLE}.is_hris_profile_equity_eligible ;;
    description: "Boolean returns true if hris profile has at least 1 active contract attach to it (any type)
    that is not only a shield contract or not only an eor contract that is not equity enabled profile"
  }

  dimension: is_equity_enabled_eor_profile {
    type: yesno
    group_label: "Profile equity information"
    sql: ${TABLE}.is_equity_enabled_eor_profile ;;
    description: "Boolean retuns true if hris profile is an eor equity enabled hris profile"
  }

  dimension: misclassification_status {
    type: string
    group_label: "Profile misclassification status"
    sql: ${TABLE}.missclassification_status ;;
    description: "Status of misclassification"
  }

  dimension: misclassification_assessment_result {
    type: string
    group_label: "Profile misclassification status"
    sql: ${TABLE}.misclassification_assessment_result ;;
    description: "Assesment result of misclassification"
  }

  dimension: is_hris_profile_misclass_assesment_eligible {
    type: yesno
    group_label: "Profile misclassification status"
    sql: ${TABLE}.is_hris_profile_misclass_assesment_eligible ;;
    description: "Boolean retuns true if hris profile has at least 1 active IC contract attach to it doesn't have shield or premium"
  }

  dimension: has_misclassification_assessment {
    type: yesno
    group_label: "Profile misclassification status"
    sql: ${TABLE}.has_misclassification_assessment ;;
    description: "Boolean returns true if hris profile has a misclassification_assessment"
  }

  dimension: date_of_birth {
    hidden: yes
    type: date
    group_label: "Profile information"
    sql: ${TABLE}.date_of_birth ;;
    description: ""
  }

  dimension: start_date {
    type: date
    group_label: "Profile information"
    sql: ${TABLE}.start_date ;;
    description: "Date of employee start"
  }

  dimension_group: eor_equity_enabled {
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
    sql: ${TABLE}.eor_equity_enabled_at ;;
    group_label: "Profile equity information"
    description: "Timestamp when the profile became equity enabled."
  }

  dimension_group: eor_equity_disabled {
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
    sql: ${TABLE}.eor_equity_disabled_at ;;
    group_label: "Profile equity information"
    description: "Date when the profile was enabled to Equity service"
  }

  dimension_group: eor_equity_created {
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
    sql: ${TABLE}.eor_equity_created_at ;;
    group_label: "Profile equity information"
    description: "Date when the flag was created"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    group_label: "Profile information"
    description: "Timestamp when record was created"
  }

  dimension_group: updated {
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
    sql: ${TABLE}.updated_at ;;
    group_label: "Profile information"
    description: "Timestamp when record was last updated"
  }

  dimension: eor_equity_enabled_as_type {
    type: string
    sql: ${TABLE}.eor_equity_enabled_as_type ;;
    group_label: "Profile equity information"
    description: "Type of grant that the profile is enabled to Equity service"
  }

  dimension: is_eor_equity_enabled {
    type: yesno
    sql: ${TABLE}.is_eor_equity_enabled ;;
    group_label: "Profile equity information"
    description: "Flag that indicates if the profile is enabled to Equity service"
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
