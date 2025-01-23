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

  dimension: equity_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.equity_id ;;
    description: "PK of the table"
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

  dimension: grant_status {
    type: string
    sql: ${TABLE}.grant_status ;;
    description: "Status of the Equity grant"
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

  dimension_group: deleted_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deleted_at ;;
    description: "Date when the Equity type was updated"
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

}
