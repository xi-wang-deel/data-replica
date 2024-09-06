view: dim_equities {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_extra.dim_equities
   -- if prod -- analytics.dbt_deel_extra.dim_equities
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
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "Sytem public ID"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to the Hris Profile entity"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: equity_type_id {
    type: number
    sql: ${TABLE}.equity_type_id ;;
    description: "Reference to the Equity Type entity"
  }

  dimension: equity_grant_type_id {
    type: number
    sql: ${TABLE}.equity_grant_type_id ;;
    description: "Reference to the Equity Grant Type entity"
  }

  dimension: grant_name {
    type: string
    sql: ${TABLE}.grant_name ;;
    description: "The displayable name of Equity Grant"
  }

  dimension: grant_status {
    type: string
    sql: ${TABLE}.grant_status ;;
    description: "Status of the Equity grant"
  }

  dimension: additional_grant_requirements_and_restrictions {
    type: string
    sql: ${TABLE}.additional_grant_requirements_and_restrictions ;;
    description: "Additional requirements and restrictions for the Equity grant"
  }

  dimension: other_information {
    type: string
    sql: ${TABLE}.other_information ;;
    description: "Other information"
  }

  dimension: value_currency {
    type: string
    sql: ${TABLE}.value_currency ;;
    description: "The unique 3-letter currency code for value, foreign key to the currency table"
  }

  dimension: exercise_price_currency {
    type: string
    sql: ${TABLE}.exercise_price_currency ;;
    description: "The unique 3-letter currency code for exercise price, foreign key to the currency table"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Source of the equity grant. Third party or Deel."
  }

  dimension: primary_contract_id {
    type: number
    sql: ${TABLE}.primary_contract_id ;;
    description: "Id of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile."
  }

  dimension: primary_contract_type {
    type: string
    sql: ${TABLE}.primary_contract_type ;;
    description: "The contract type of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile."
  }

  dimension: value {
    type: number
    sql: ${TABLE}.value ;;
    description: "Total value of the granted Equity"
  }

  dimension: quantity {
    type: string
    sql: ${TABLE}.quantity ;;
    description: "Quantity of the granted Equity"
  }

  dimension: exercise_price {
    type: number
    sql: ${TABLE}.exercise_price ;;
    description: "Price for exercising the vested Equity"
  }

  dimension: vesting_length {
    type: number
    sql: ${TABLE}.vesting_length ;;
    description: "The number of month of the Equity grant vesting period"
  }

  dimension: tranches {
    type: number
    sql: ${TABLE}.tranches ;;
    description: "The number of month tranches the Equity grant is divided in"
  }

  dimension: cliff_period {
    type: number
    sql: ${TABLE}.cliff_period ;;
    description: "The period in month that the employee has to wait before the first tranche is vested"
  }

  dimension: is_equity_grant_given_before_contract_activation {
    type: yesno
    sql: ${TABLE}.is_equity_grant_given_before_contract_activation ;;
    description: "True if the equity grant was created before any contract got activated for that hris profile."
  }

  dimension: has_hris_profile_no_active_contract {
    type: yesno
    sql: ${TABLE}.has_hris_profile_no_active_contract ;;
    description: "True if the hris profile that belongs the equity has no active contract at the moment."
  }

  dimension: grant_date {
    type: date
    sql: ${TABLE}.grant_date ;;
    description: "Date of the Equity grant"
  }

  dimension: option_expiration {
    type: date
    sql: ${TABLE}.option_expiration ;;
    description: "Date when the Equity grant expires"
  }

  dimension: vesting_start_date {
    type: date
    sql: ${TABLE}.vesting_start_date ;;
    description: "The date when the Equity grant starts to being vested"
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
  }

#}

}
