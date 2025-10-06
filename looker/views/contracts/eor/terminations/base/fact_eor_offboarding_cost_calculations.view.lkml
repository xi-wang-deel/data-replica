view: fact_eor_offboarding_cost_calculations {
  sql_table_name:
   -- if dev -- dev_analytics.eor.fact_eor_offboarding_cost_calculations
   -- if prod -- analytics.eor.fact_eor_offboarding_cost_calculations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVI_GISMERO ;;
## Created date:04/01/25;;
## Updated date:04/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: offboarding_cost_id {
    group_label: "Offboarding IDs"
    label: "Offboarding Cost ID"
    type: string
    sql: ${TABLE}.offboarding_cost_id ;;
    description: "Id of the offboarding cost"
  }

  dimension: offboarding_costs_calculation_id {
    group_label: "Offboarding IDs"
    label: "Offboarding Costs Calculation ID"
    type: string
    sql: ${TABLE}.offboarding_costs_calculation_id ;;
    description: "Id of the offboarding costs calculation"
  }

  dimension: offboarding_costs_calculations_contract_id {
    group_label: "Offboarding IDs"
    label: "Offboarding Costs Calculations Contract ID"
    type: string
    sql: ${TABLE}.offboarding_costs_calculations_contract_id ;;
    description: "Id of the offboarding costs calculation contract"
  }

  dimension: used_formula_id {
    group_label: "Offboarding IDs"
    label: "Used Formula ID"
    type: string
    sql: ${TABLE}.used_formula_id ;;
    description: "Used formula id from deel engine"
  }

  dimension: eor_contract_id {
    hidden: yes
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "Reference to the EOR contract"
  }

  dimension: requester_profile_id {
    group_label: "Offboarding IDs"
    label: "Requester Profile ID"
    type: number
    sql: ${TABLE}.requester_profile_id ;;
    description: "Reference to the requester profile"
  }

  dimension: name {
    group_label: "Offboarding"
    label: "Offboarding Cost Name"
    type: string
    sql: ${TABLE}.name ;;
    description: "Name of the offboarding cost"
  }

  dimension: description {
    group_label: "Offboarding"
    label: "Offboarding Cost Description"
    type: string
    sql: ${TABLE}.description ;;
    description: "Description of the offboarding cost"
  }

  dimension: termination_type {
    group_label: "Offboarding"
    label: "Type of Termination"
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "Type of termination"
  }

  dimension: amount {
    group_label: "Offboarding"
    label: "Offboarding Cost in Contract Currency"
    type: number
    sql: ${TABLE}.amount ;;
    description: "Amount of the offboarding cost in the contract currency"
  }

  dimension: amount_usd {
    group_label: "Offboarding"
    label: "Offboarding Cost in USD"
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Amount of the offboarding cost in USD"
  }

  dimension: unused_days_to_be_paid {
    group_label: "Offboarding"
    label: "Unused PTO days"
    type: number
    sql: ${TABLE}.unused_days_to_be_paid ;;
    description: "Unused PTO days to be used for calculations"
  }

  dimension: total_calculation_amount {
    group_label: "Offboarding"
    label: "Total Offboarding Costs in Contract Currency"
    type: number
    sql: ${TABLE}.total_calculation_amount ;;
    description: "Total offboarding costs in the contract currency"
  }

  dimension: total_calculation_amount_usd {
    group_label: "Offboarding"
    label: "Total Offboarding Costs in USD"
    type: number
    sql: ${TABLE}.total_calculation_amount_usd ;;
    description: "Total offboarding costs in USD"
  }

  dimension: end_date {
    group_label: "Offboarding"
    label: "End Date"
    type: date
    sql: ${TABLE}.end_date ;;
    description: "End date to be used for calculations"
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
    description: "Time of creation of the offboarding cost"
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
    description: "Time of last update of the offboarding cost"
  }

#}

}
