view: dim_equities {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_equities
   -- if prod -- analytics.extras.dim_equities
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

  dimension: equity_grant_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.equity_grant_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: equity_grant_profile_id {
    type: number
    sql: ${TABLE}.equity_grant_profile_id ;;
    description: "Reference to the Equity Grant Profile entity"
    group_label: "IDs"
  }

  dimension: reference_id {
    type: number
    sql: ${TABLE}.reference_id ;;
    description: "Reference id"
    group_label: "IDs"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to the Hris Profile entity"
    group_label: "IDs"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
    group_label: "IDs"
  }

  dimension: equity_type_id {
    type: number
    sql: ${TABLE}.equity_type_id ;;
    description: "The ID of the Equity type"
    group_label: "IDs"
  }

  dimension: equity_grant_type_id {
    type: number
    sql: ${TABLE}.equity_grant_type_id ;;
    description: "The ID of the Equity grant type"
    group_label: "IDs"
  }

  dimension: grant_status {
    type: string
    sql: ${TABLE}.grant_status ;;
    description: "Status of the Equity grant"
    group_label: "Equity Grant info"
  }

  dimension: tax_jurisdiction_country_when_granted {
    type: string
    sql: ${TABLE}.tax_jurisdiction_country_when_granted ;;
    description: "Country code Alpha-2 of tax jurisdiction of the Equity when was granted"
    group_label: "Equity Grant info"
  }

  dimension: current_tax_jurisdiction_country {
    type: string
    sql: ${TABLE}.current_tax_jurisdiction_country ;;
    description: "Country code Alpha-2 of current tax jurisdiction of the Equity"
    group_label: "Equity Grant info"
  }

  dimension: eor_relationship {
    type: string
    sql: ${TABLE}.eor_relationship ;;
    description: "EOR relationship of the Equity"
    group_label: "Equity Grant info"
  }

  dimension: grant_name {
    type: string
    sql: ${TABLE}.grant_name ;;
    description: "The displayable name of Equity Grant"
    group_label: "Equity Grant info"
  }


  dimension: cliff_period {
    type: string
    sql: ${TABLE}.cliff_period ;;
    description: "Status of the Equity grant"
    group_label: "Equity Grant info"
  }

  dimension: exercise_price_currency {
    type: string
    sql: ${TABLE}.exercise_price_currency ;;
    description: "The currency of the exercise price for the granted Equity"
    group_label: "Equity Grant info"
  }


  dimension: tranches {
    type: string
    sql: ${TABLE}.tranches ;;
    description: "The number of month tranches the Equity grant is divided in"
    group_label: "Equity Grant info"
  }


  dimension: additional_grant_requirements_and_restrictions {
    type: string
    sql: ${TABLE}.additional_grant_requirements_and_restrictions ;;
    description: "Additional requirements and restrictions for the Equity grant"
    group_label: "Equity Grant info"
  }


  dimension: other_information {
    type: string
    sql: ${TABLE}.other_information ;;
    description: "Other information"
    group_label: "Equity Grant info"
  }

  dimension: grant_currency {
    type: string
    sql: ${TABLE}.grant_currency ;;
    description: "The unique 3-letter currency code for the grant, foreign key to the currency table"
    group_label: "Equity Grant info"
  }


  dimension: created_by {
    type: string
    sql: ${TABLE}.created_by ;;
    description: "Creator of the Equity grant. Client or deel admin"
    group_label: "Equity Grant info"
  }


  dimension: value {
    type: string
    sql: ${TABLE}.value ;;
    description: "Total value of the granted Equity"
    group_label: "Equity Grant info"
  }


  dimension: vesting_length {
    type: string
    sql: ${TABLE}.vesting_length ;;
    description: "The number of month of the Equity grant vesting period"
    group_label: "Equity Grant info"
  }


  dimension: equity_grant_type {
    type: string
    sql: ${TABLE}.equity_grant_type ;;
    description: "The type of the Equity grant"
    group_label: "Equity Grant info"
  }

  dimension: verification_status {
    type: string
    sql: ${TABLE}.verification_status ;;
    description: "The verification status of the Equity"
    group_label: "Equity Grant info"
  }

  dimension: quantity {
    type: string
    sql: ${TABLE}.quantity ;;
    description: "Quantity of the granted Equity"
    group_label: "Equity Grant info"
  }

  dimension: exercise_price {
    type: string
    sql: ${TABLE}.exercise_price ;;
    description: "Price for exercising the vested Equity"
    group_label: "Equity Grant info"
  }

  dimension: fmv_when_granted {
    type: string
    sql: ${TABLE}.fmv_when_granted ;;
    description: "Fair market value of the Equity when granted"
    group_label: "Equity Grant info"
  }

  dimension: is_archived {
    type: string
    sql: ${TABLE}.is_archived ;;
    description: "Flag to indicate if the Equity grant is archived"
    group_label: "Equity Grant info"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Source of the equity grant. Third party or Deel."
    group_label: "Equity Grant info"
  }

  dimension: primary_contract_id {
    type: number
    sql: ${TABLE}.primary_contract_id ;;
    description: "Id of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile."
    group_label: "Profile primary contract info"
  }

  dimension: primary_contract_type {
    type: string
    sql: ${TABLE}.primary_contract_type ;;
    description: "The contract type of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile."
    group_label: "Profile primary contract info"
  }

  dimension: is_equity_grant_given_before_contract_activation {
    type: yesno
    sql: ${TABLE}.is_equity_grant_given_before_contract_activation ;;
    description: "True if the equity grant was created before any contract got activated for that hris profile."
    group_label: "Equity Grant info"
  }

  dimension: has_hris_profile_no_active_contract {
    type: yesno
    sql: ${TABLE}.has_hris_profile_no_active_contract ;;
    description: "True if the hris profile that belongs the equity has no active contract at the moment."
    group_label: "Profile primary contract info"
  }

  dimension: grant_date {
    type: date
    sql: ${TABLE}.grant_date ;;
    description: "Date of the Equity grant"
    group_label: "Equity Grant info"
  }

  dimension: first_vesting_event_date {
    type: date
    sql: ${TABLE}.first_vesting_event_date ;;
    description: "Quantity of the granted Equity"
    group_label: "Equity Grant info"
  }

  dimension: vesting_start_date {
    type: date
    sql: ${TABLE}.vesting_start_date ;;
    description: "The date when the Equity grant starts to being vested"
    group_label: "Equity Grant info"
  }

  dimension: option_expiration_date {
    type: date
    sql: ${TABLE}.option_expiration_date ;;
    description: "Date when the Equity grant expires"
    group_label: "Equity Grant info"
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
    description: "Date when the Equity type was created"
    group_label: "Equity Grant info"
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
    description: "Date when the Equity type was deleted"
    group_label: "Equity Grant info"
  }

  dimension_group: archived_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.archived_at ;;
    description: "Date when the Equity was archived"
    group_label: "Equity Grant info"
  }

  dimension_group: primary_contract_activated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.primary_contract_activated_at ;;
    description: "Activation date of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile."
    group_label: "Profile primary contract info"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_equity_grants {
    type: count_distinct
    label: "Count Equiy Grants"
    sql: ${equity_grant_id} ;;
    description: "Count distinct equity grants"
  }

  measure: count_admin_approved_equity_grants {
    type: count_distinct
    label: "Count Admin Approved Equity Grants"
    sql: ${equity_grant_id} ;;
    filters: [created_by: "EQUITY_TEAM"]
    description: "Count distinct equity grants that were created by Deel Admin"
  }

  measure: count_organizations {
    type: count_distinct
    label: "Count distinct organizations"
    sql: ${organization_id} ;;
    description: "Count distinct organizations"
  }

  measure: count_hris_profiles {
    type: count_distinct
    label: "Count distinct hris profiles"
    sql: ${hris_profile_id} ;;
    description: "Count distinct hris profiles"
  }

#}
}
