view: travel_insurance_activity {
  sql_table_name:
   -- if dev -- dev_analytics.extras.travel_insurance_activity
   -- if prod -- analytics.extras.travel_insurance_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:08/27/23;;
## Updated date:01/10/25;;
## Description:'This view shows Travel insurance granularity information.';;

#}

##################
#------SETS------#
##################

  set: details {
    fields: [
      travel_insurance_id,
      status,
      contract_type_attached,
      pricing_plan,
      activated_at_raw,
      cancelled_at_raw,
      created_at_raw,
      contract_id,
      organization_id
    ]
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: calendar_date {
    label: "Calendar date"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
    description: "Any day from 2018 until current date"
    group_label: "Dates"
    }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Whether the date is the last day of the given month or the current date"
    group_label: "Dates"
  }

  dimension: travel_insurance_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.travel_insurance_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the contract for which the insurance was added."
    group_label: "IDs"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Insurance status"
    group_label: "Insurance Info"
  }

  dimension: pricing_plan {
    type: string
    sql: ${TABLE}.pricing_plan ;;
    description: "Insurance pricing plan"
    group_label: "Insurance Info"
  }

  dimension: contract_type_attached {
    type: string
    sql: ${TABLE}.contract_type_attached ;;
    description: "Shows which contract type that the travel insurance is attached to. (eor or shield)"
    group_label: "Contract Info"
  }

  dimension_group: activated_at {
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
    sql: ${TABLE}.activated_at ;;
    description: "Date when the insurance was activated"
    group_label: "Dates"
  }

  dimension_group: cancelled_at {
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
    sql: ${TABLE}.cancelled_at ;;
    description: "Date when the insurance was cancelled"
    group_label: "Dates"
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
    description: "Date when the insurance record was created"
    group_label: "Dates"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization tied to the contract id"
    group_label: "IDs"
  }

##################
#---MEASURES---#
##################

  measure: count_distinct {
    label: "Count Distinct Active Travel Insurance IDs"
    type: count_distinct
    sql: ${travel_insurance_id} ;;
    drill_fields: [details*]
    description: "Count Distinct Active Travel Insurance IDs"
  }

  measure: count_distinct_eors {
    label: "Count Distinct Active Travel Insurance IDs that are attached to an EOR contract"
    type: count_distinct
    sql: ${travel_insurance_id} ;;
    drill_fields: [details*]
    filters: [contract_type_attached: "eor_with_travel_insurance"]
    description: "Count Distinct Active Travel Insurance IDs that are attached to an EOR contract"
  }

  measure: count_distinct_shields {
    label: "Count Distinct Active Travel Insurance IDs that are attached to a Shielded contract"
    type: count_distinct
    sql: ${travel_insurance_id} ;;
    drill_fields: [details*]
    filters: [contract_type_attached: "shield_with_travel_insurance"]
    description: "Count Distinct Active Travel Insurance IDs that are attached to a Shielded contract"
  }

  measure: count_distinct_contracts {
    label: "Count Distinct Contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [details*]
    description: "Count Distinct Active Travel Insurance IDs that are attached to a contract"
  }
 }
