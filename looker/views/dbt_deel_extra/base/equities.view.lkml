view: equities {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.equities
    -- if prod -- analytics.dbt_deel_extra.equities
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'The main view file for equity feature';;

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

  dimension: equity_id {
    type: number
    primary_key: yes
    group_label: "Unique key"
    sql: ${TABLE}.equity_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.public_id ;;
    description: "Sytem public ID"
  }

  dimension: hris_profile_id {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to the Hris Profile entity"
  }

  dimension: organization_id {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: equity_type_id {
    type: number
    group_label: "Equity type"
    sql: ${TABLE}.equity_type_id ;;
    description: "Reference to the Equity Type entity"
  }

  dimension: equity_grant_type_id {
    type: number
    group_label: "Equity grant type"
    sql: ${TABLE}.equity_grant_type_id ;;
    description: "Reference to the Equity Grant Type entity"
  }

  dimension: grant_name {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.grant_name ;;
    description: "The displayable name of Equity Grant"
  }

  dimension: source {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.source ;;
    description: "Source of the equity grant. Third party or Deel."
  }

  dimension: grant_status {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.grant_status ;;
    description: "Status of the Equity grant"
  }

  dimension: additional_grant_requirements_and_restrictions {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.additional_grant_requirements_and_restrictions ;;
    description: "Additional requirements and restrictions for the Equity grant"
  }

  dimension: other_information {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.other_information ;;
    description: "Other information"
  }

  dimension: value_currency {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.value_currency ;;
    description: "The unique 3-letter currency code for value, foreign key to the currency table"
  }

  dimension: exercise_price_currency {
    type: string
    group_label: "Equity"
    sql: ${TABLE}.exercise_price_currency ;;
    description: "The unique 3-letter currency code for exercise price, foreign key to the currency table"
  }

  dimension: equity_type_name {
    type: string
    group_label: "Equity type"
    sql: ${TABLE}.equity_type_name ;;
    description: "The displayable name of Equity type"
  }

  dimension: equity_type_order_number {
    type: number
    group_label: "Equity type"
    sql: ${TABLE}.equity_type_order_number ;;
    description: "Order of the Equity type"
  }

  dimension: equity_grant_type_name {
    type: string
    group_label: "Equity grant type"
    sql: ${TABLE}.equity_grant_type_name ;;
    description: "The displayable name of Grant type"
  }

  dimension: equity_grant_type_number {
    type: number
    group_label: "Equity grant type"
    sql: ${TABLE}.equity_grant_type_number ;;
    description: ""
  }

  dimension: value {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.value ;;
    description: "Total value of the granted Equity"
  }

  dimension: quantity {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.quantity ;;
    description: "Quantity of the granted Equity"
  }

  dimension: exercise_price {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.exercise_price ;;
    description: "Price for exercising the vested Equity"
  }

  dimension: vesting_length {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.vesting_length ;;
    description: "The number of month of the Equity grant vesting period"
  }

  dimension: tranches {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.tranches ;;
    description: "The number of month tranches the Equity grant is divided in"
  }

  dimension: cliff_period {
    type: number
    group_label: "Equity"
    sql: ${TABLE}.cliff_period ;;
    description: "The period in month that the employee has to wait before the first tranche is vested"
  }

  dimension: grant_date {
    type: date
    group_label: "Equity"
    sql: ${TABLE}.grant_date ;;
    description: "Date of the Equity grant"
  }

  dimension: option_expiration {
    type: date
    group_label: "Equity"
    sql: ${TABLE}.option_expiration ;;
    description: "Date when the Equity grant expires"
  }

  dimension: vesting_start_date {
    type: date
    group_label: "Equity"
    sql: ${TABLE}.vesting_start_date ;;
    description: "The date when the Equity grant starts to being vested"
  }

  dimension_group: created_at {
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
    group_label: "Equity"
    description: "Date when the Equity type was created"
  }

  dimension_group: updated_at {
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
    group_label: "Equity"
    description: "Date when the Equity type was deleted"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    group_label: "Equity"
    description: "Date when the Equity type was updated"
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
