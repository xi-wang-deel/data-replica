view: travel_insurances {
  sql_table_name:
   -- if dev -- dev_analytics.extras.travel_insurances
   -- if prod -- analytics.extras.travel_insurances
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:09/23/24;;
## Updated date:09/23/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: travel_insurance_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.travel_insurance_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public unique identifier"
    group_label: "IDs"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to hris_profiles table"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the contract for which the insurance was added."
    group_label: "IDs"
  }

  dimension: pricing_plan {
    type: string
    sql: ${TABLE}.pricing_plan ;;
    description: "Insurance pricing plan"
    group_label: "Insurance info"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Insurance status"
    group_label: "Insurance info"
  }

  dimension_group: next_invoicing {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.next_invoicing_date ;;
    description: "Date when the next invoicing should happen}"
    group_label: "Insurance dates"
  }

  dimension_group: activated_at {
    type: time
    timeframes: [
      time,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Date when the insurance was activated"
    group_label: "Insurance dates"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date when the insurance record was created"
    group_label: "Insurance dates"
  }

  dimension_group: cancelled_at {
    type: time
    timeframes: [
      time,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cancelled_at ;;
    description: "Date of cancellation of the insurance"
    group_label: "Insurance dates"
  }

#}

}
