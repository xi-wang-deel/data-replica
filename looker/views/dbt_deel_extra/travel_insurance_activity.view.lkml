view: travel_insurance_activity {
   sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.travel_insurance_activity
    -- if prod -- analytics.dbt_deel_extra.travel_insurance_activity
    ;;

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

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: travel_insurance_id {
    type: number
    sql: ${TABLE}."TRAVEL_INSURANCE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: activated_at {
    group_label: "Activated At"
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

  dimension_group: cancelled_at {
    group_label: "Cancelled At"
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
    sql: CAST(${TABLE}."CANCELLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: pricing_plan {
    type: string
    sql: ${TABLE}."PRICING PLAN" ;;
  }

  dimension: contract_type_attached {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_ATTACHED" ;;
  }

  dimension_group: created_at {
    group_label: "Created At"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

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
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  measure: count_distinct {
    label: "Count Distinct Active Travel Insurance IDs"
    type: count_distinct
    sql: ${travel_insurance_id} ;;
    drill_fields: [details*]
  }

  measure: count_distinct_eors {
    label: "Count Distinct Active Travel Insurance IDs that are attached to an EOR contract"
    type: count_distinct
    sql: ${travel_insurance_id} ;;
    drill_fields: [details*]
    filters: [contract_type_attached: "eor_with_travel_insurance"]
  }

  measure: count_distinct_shields {
    label: "Count Distinct Active Travel Insurance IDs that are attached to a Shielded contract"
    type: count_distinct
    sql: ${travel_insurance_id} ;;
    drill_fields: [details*]
    filters: [contract_type_attached: "shield_with_travel_insurance"]
  }

  measure: count_distinct_contracts {
    label: "Count Distinct Contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [details*]
  }
 }
