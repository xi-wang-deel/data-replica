view: fact_contract_rate_codes {
  label: "Fact Contract Rate Codes"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_contract_rate_codes
    -- if prod -- analytics.payroll.fact_contract_rate_codes
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Isabel Rojas ;;
## Created date: 09/29/25;;
## Updated date: 10/01/25;;
## Description: Fact table with contracts and rate codes data;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_rate_code_id {
    primary_key: yes
    group_label: "IDs"
    label: "Contract Rate Code ID"
    type: string
    sql: ${TABLE}.contract_rate_code_id ;;
    description: "Primary key"
  }

  dimension: contract_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Reference the contract ID that has the rate code assignment"
  }

  dimension: organization_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the organization ID"
  }

  dimension: legal_entity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Reference to the legal entity ID"
  }

  dimension: rate_code_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.rate_code_id ;;
    description: "Unique identifier of the rate code"
  }

  dimension: code {
    group_label: "Rate Codes Fields"
    type: string
    sql: ${TABLE}.code ;;
    description: "Unique code identifier for the rate"
  }

  dimension: rate_code_label {
    group_label: "Rate Codes Fields"
    type: string
    sql: ${TABLE}.rate_code_label ;;
    description: "Role/position label associated with the rate code"
  }

  dimension: rate {
    group_label: "Rate Codes Fields"
    type: number
    sql: ${TABLE}.rate ;;
    description: "Numeric rate value"
  }

  dimension: is_contract_rate_code_active {
    group_label: "Contract Rates Fields"
    type: yesno
    sql: ${TABLE}.is_contract_rate_code_active ;;
    description: "Indicates if the rate code is still active"
  }

  dimension: is_contract_rate_code_primary {
    group_label: "Contract Rates Fields"
    type: yesno
    sql: ${TABLE}.is_contract_rate_code_primary ;;
    description: "Indicates if the rate code is the main or primary rate applied to the contract"
  }

  dimension_group: contract_rate_created {
    group_label: "Contract Rates Fields"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      week_of_year,
      year,
      day_of_month
    ]
    sql: ${TABLE}.contract_rate_created_at ;;
    description: "Contract rate creation timestamp"
  }

  dimension_group: contract_rate_effective {
    group_label: "Contract Rates Fields"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      week_of_year,
      year,
      day_of_month
    ]
    sql: ${TABLE}.contract_rate_effective_date ;;
    description: "Timestamp when the assignment of rate code becomes effective for the contract"
  }

  dimension_group: rate_code_created {
    group_label: "Rate Codes Fields"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      week_of_year,
      year,
      day_of_month
    ]
    sql: ${TABLE}.rate_code_created_at ;;
    description: "Rate code creation timestamp"
  }

#}

}
