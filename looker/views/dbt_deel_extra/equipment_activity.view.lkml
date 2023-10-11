view: equipment_activity {
  sql_table_name: "DBT_DEEL_EXTRA"."EQUIPMENT_ACTIVITY"
    ;;

  set: hofy_details {
    fields: [
      hofy_equipment_id,
      delivered_at_raw,
      collection_requested_at_raw,
      hofy_equipment_contract_id,
      hofy_equipment_contract_type,
      hofy_organization_id
    ]
  }

  set: provided_equipment_details {
    fields: [
      provided_equipment_id,
      contractor_signed_at_raw,
      completed_at_raw,
      provided_equipment_contract_id,
      provided_equipment_contract_type,
      provided_equipment_organization_id,
      provided_equipment_type,
      is_provided_equipment_created_or_modified
    ]
  }

  set: any_equipment_details {
    fields: [
      any_equipment_id,
      activated_at_raw,
      deactivated_at_raw,
      any_equipment_contract_id,
      any_equipment_contract_type,
      any_equipment_organization_id
    ]
  }

  dimension_group: activated_at {
    group_label: "Activated At"
    label: ""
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
    sql: CAST(${TABLE}."ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: any_equipment_contract_id {
    type: number
    sql: ${TABLE}."ANY_EQUIPMENT_CONTRACT_ID" ;;
  }

  dimension: any_equipment_contract_type {
    type: string
    sql: ${TABLE}."ANY_EQUIPMENT_CONTRACT_TYPE" ;;
  }

  dimension: any_equipment_id {
    type: number
    sql: ${TABLE}."ANY_EQUIPMENT_ID" ;;
  }

  dimension: any_equipment_organization_id {
    type: number
    sql: ${TABLE}."ANY_EQUIPMENT_ORGANIZATION_ID" ;;
  }

  dimension_group: collection_requested_at {
    group_label: "Collection Requested At"
    label: ""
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
    sql: CAST(${TABLE}."COLLECTION_REQUESTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: completed_at {
    group_label: "Completed At"
    label: ""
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
    sql: CAST(${TABLE}."COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: contractor_signed_at {
    group_label: "Contractor Signed At"
    label: ""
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
    sql: CAST(${TABLE}."CONTRACTOR_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: date {
    group_label: "Date"
    label: ""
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
  }

  dimension_group: deactivated_at {
    group_label: "Deactivated At"
    label: ""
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
    sql: CAST(${TABLE}."DEACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: delivered_at {
    group_label: "Delivered At"
    label: ""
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
    sql: CAST(${TABLE}."DELIVERED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: hofy_equipment_contract_id {
    type: number
    sql: ${TABLE}."HOFY_EQUIPMENT_CONTRACT_ID" ;;
  }

  dimension: hofy_equipment_contract_type {
    type: string
    sql: ${TABLE}."HOFY_EQUIPMENT_CONTRACT_TYPE" ;;
  }

  dimension_group: hofy_equipment_created_at {
    group_label: "Hofy Equipment Created At"
    label: ""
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
    sql: CAST(${TABLE}."HOFY_EQUIPMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: hofy_equipment_id {
    type: number
    sql: ${TABLE}."HOFY_EQUIPMENT_ID" ;;
  }

  dimension: hofy_organization_id {
    type: number
    sql: ${TABLE}."HOFY_ORGANIZATION_ID" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension_group: monthly_invoicing_start {
    group_label: "Monthly Invoicing Start"
    label: ""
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
    sql: ${TABLE}."MONTHLY_INVOICING_START_DATE" ;;
  }

  dimension: provided_equipment_contract_id {
    type: number
    sql: ${TABLE}."PROVIDED_EQUIPMENT_CONTRACT_ID" ;;
  }

  dimension: provided_equipment_id {
    type: number
    sql: ${TABLE}."PROVIDED_EQUIPMENT_ID" ;;
  }

  dimension: provided_equipment_contract_type {
    type: string
    sql: ${TABLE}."PROVIDED_EQUIPMENT_CONTRACT_TYPE" ;;
  }

  dimension: is_provided_equipment_created_or_modified {
    type: yesno
    sql: ${TABLE}."IS_PROVIDED_EQUIPMENT_CREATED_OR_MODIFIED" ;;
  }

  dimension: provided_equipment_organization_id {
    type: number
    sql: ${TABLE}."PROVIDED_EQUIPMENT_ORGANIZATION_ID" ;;
  }

  dimension: provided_equipment_type {
    type: number
    sql: ${TABLE}."PROVIDED_EQUIPMENT_TYPE" ;;
  }

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count_distinct_hofy {
    label: "Count Distinct Active Hofy IDs"
    type: count_distinct
    sql: ${hofy_equipment_id} ;;
    drill_fields: [hofy_details*]
  }

  measure: count_distinct_hofy_contracts {
    label: "Count Distinct Active Hofy Contracts"
    type: count_distinct
    sql: ${hofy_equipment_contract_id} ;;
    drill_fields: [hofy_details*]
  }

  measure: count_distinct_provided_equipment {
    label: "Count Distinct Active Provided Equipment IDs"
    type: count_distinct
    sql: ${provided_equipment_id} ;;
    drill_fields: [provided_equipment_details*]
  }

  measure: count_distinct_provided_equipment_orgs {
    label: "Count Distinct Orgs that Uses Provided Equipment"
    type: count_distinct
    sql: ${provided_equipment_organization_id} ;;
    drill_fields: [provided_equipment_details*]
  }

  measure: count_distinct_provided_equipment_contracts {
    label: "Count Distinct Active Provided Equipment Contracts"
    type: count_distinct
    sql: ${provided_equipment_contract_id} ;;
    drill_fields: [provided_equipment_details*]
  }

  measure: count_distinct_any_equipment {
    label: "Count Distinct Active Any Equipment IDs"
    type: count_distinct
    sql: ${any_equipment_id} ;;
    drill_fields: [any_equipment_details*]
  }

  measure: count_distinct_any_equipment_contracts {
    label: "Count Distinct Active Any Equipment Contracts"
    type: count_distinct
    sql: ${any_equipment_contract_id} ;;
    drill_fields: [any_equipment_details*]
  }
}
