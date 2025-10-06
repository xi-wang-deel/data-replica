view: fact_hris_profile_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_hris_profile_monthly
   -- if prod -- analytics.core.fact_hris_profile_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:09/05/24;;
## Updated date:09/05/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
    group_label: "IDs"
  }

  dimension_group: activity_month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.month ;;
    description: "Date spine month"
    group_label: "Activity Dates"
  }

  dimension: hris_profile_id {
    type: number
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
    description: "Oid for each profile"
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
    description: "ID of an address"
    group_label: "IDs"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "User slack id"
    group_label: "IDs"
  }

  dimension: eor_equity_enabled_as_type {
    type: string
    sql: ${TABLE}.eor_equity_enabled_as_type ;;
    description: "If the equity was enabled as DEEL_GRANT or DIRECT_GRANT"
    group_label: "Equity info"
  }

  dimension: equity_onboarding_source {
    type: string
    sql: ${TABLE}.equity_onboarding_source ;;
    description: "Onboarding source of the equity grant profile."
    group_label: "Equity info"
  }

  dimension: total_number_of_equity_grants {
    type: number
    sql: ${TABLE}.total_number_of_equity_grants ;;
    description: "Total number of equity grants that the hris profile has on platform"
    group_label: "Equity info"
  }

  dimension: number_of_equity_grants_added_on_platform {
    type: number
    sql: ${TABLE}.number_of_equity_grants_added_on_platform ;;
    description: "Total number of equity grants that the hris profile has on platform added directly from deel"
    group_label: "Equity info"
  }

  dimension: number_of_equity_grants_from_third_party {
    type: number
    sql: ${TABLE}.number_of_equity_grants_from_third_party ;;
    description: "Total number of equity grants that the hris profile has on platform added by third party (Carta/Ledgy)"
    group_label: "Equity info"
  }

  dimension: is_hris_profile_equity_eligible_on_date {
    type: yesno
    sql: ${TABLE}.is_hris_profile_equity_eligible_on_date ;;
    description: "True if the hris profile is equity eligible on a given date.
Profiles are not eligible if any of the below is met:
- only has active shield contract
- has active eor contract but the hris profile is not enabled for eor equity service"
    group_label: "Activity Booleans"
  }

  dimension: is_hris_profile_eor_equity_enabled_on_date {
    type: yesno
    sql: ${TABLE}.is_hris_profile_eor_equity_enabled_on_date ;;
    description: "True if the hris profile is enabled for eor equity service on a given date"
    group_label: "Activity Booleans"
  }

  dimension: has_active_contract_on_date {
    type: yesno
    sql: ${TABLE}.has_active_contract_on_date ;;
    description: "True if there are any active contracts this profile has on the given date"
    group_label: "Activity Booleans"
  }

  dimension: has_active_eor_contract_on_date {
    type: yesno
    sql: ${TABLE}.has_active_eor_contract_on_date ;;
    description: "True if there are any active eor contracts this profile has on the given date"
    group_label: "Activity Booleans"
  }

  dimension: has_approved_master_equity_grant_on_date {
    type: yesno
    sql: ${TABLE}.has_approved_master_equity_grant_on_date ;;
    description: "True if the worker has master equity grants manually approved by deel team on a given date. This is different than having a standard added equity grant as those do not need Deel approval to be added."
    group_label: "Activity Booleans"
  }

  dimension: has_multiple_active_eor_contracts_on_date {
    type: yesno
    sql: ${TABLE}.has_multiple_active_eor_contracts_on_date ;;
    description: "True if there are more than 1 active eor contracts this profile has on the given date"
    group_label: "Activity Booleans"
  }

  dimension: has_active_non_eor_contracts_on_date {
    type: yesno
    sql: ${TABLE}.has_active_non_eor_contracts_on_date ;;
    description: "True if there are any active contracts other than eor this profile has on the given date"
    group_label: "Activity Booleans"
  }

  dimension_group: activated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Activation date of the hris profile. Taken as the creation date or the start date of the first contract if this date is earlier."
    group_label: "Activity Dates"
  }

  dimension_group: deactivated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deactivated_at ;;
    description: "Deactivation date of the hris profile.
This date is set if 6 months passed after the latest deactivation of the contract that belong to this profile."
    group_label: "Activity Dates"
  }

  dimension_group: latest_contract_deactivated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_contract_deactivated_at ;;
    description: "Latest deactivation date contract that the hris profile has. Null if there is still active contracts for that profile."
    group_label: "Activity Dates"
  }

#}

}
