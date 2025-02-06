view: peo_variable_compensation {
  sql_table_name:
   -- if dev -- dev_analytics.peo.peo_variable_compensation
   -- if prod -- analytics.peo.peo_variable_compensation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:05/02/25;;
## Updated date:05/02/25;;
## Description:'PEO Variable Compensation provides details of variable compensations associated with PEO contracts, including compensation amounts, incentive plans, and timelines.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: peo_variable_compensation_id {
    type: number
    sql: ${TABLE}.peo_variable_compensation_id ;;
    description: "Primary key of the PEO variable compensation table."
  }

  dimension: peo_contract_id {
    type: number
    sql: ${TABLE}.peo_contract_id ;;
    description: "Foreign key PEO Contract id to which this row will be related."
  }

  dimension: variable_compensation_public_id {
    type: number
    sql: ${TABLE}.variable_compensation_public_id ;;
    description: "Record public unique id."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key Organization id to which this row belongs."
  }

  dimension: variable_compensation_title {
    type: string
    sql: ${TABLE}.variable_compensation_title ;;
    description: "Title of the variable compensation."
  }

  dimension: incentive_plan_details {
    type: string
    sql: ${TABLE}.incentive_plan_details ;;
    description: "Details of the incentive plan."
  }

  dimension: rate_type {
    type: string
    sql: ${TABLE}.rate_type ;;
    description: "Type of the rate."
  }

  dimension: timeline {
    type: string
    sql: ${TABLE}.timeline ;;
    description: "Timeline of the variable compensation."
  }

  dimension: compensation_amount {
    type: number
    sql: ${TABLE}.compensation_amount ;;
    description: "Amount of the variable compensation."
  }

  dimension: has_incentive_plan {
    type: yesno
    sql: ${TABLE}.has_incentive_plan ;;
    description: "Flag indicating if there is an incentive plan."
  }

  dimension_group: effective_date {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.effective_date ;;
    description: "Effective date of the variable compensation."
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
    description: "Date of the record creation."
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
    description: "Date of the record last update."
  }

  dimension_group: fivetran_synced {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.fivetran_synced ;;
    description: "Timestamp when the record was last synced by Fivetran."
  }

#}

}
