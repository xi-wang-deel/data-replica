view: hofy_activity {
  sql_table_name: "DBT_DEEL_EXTRA"."HOFY_ACTIVITY"
    ;;

  set: details {
    fields: [
      hofy_equipment_id,
      delivered_at_raw,
      collection_requested_at_raw,
      created_at_raw,
      contract_id,
      organization_id
    ]
  }

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: hofy_equipment_id {
    type: number
    sql: ${TABLE}."HOFY_EQUIPMENT_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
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

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created_at {
    group_label: "Created At"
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension_group: monthly_invoicing_start {
    group_label: "Monthly Invoicing Start Date"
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


  measure: count_distinct_hofy {
    label: "Count Distinct Active Hofy IDs"
    type: count_distinct
    sql: ${hofy_equipment_id} ;;
    drill_fields: [details*]
  }

  measure: count_distinct_contracts {
    label: "Count Distinct Contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [details*]
  }
}
