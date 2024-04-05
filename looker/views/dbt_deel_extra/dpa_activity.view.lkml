view: dpa_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.dpa_agreement_activity
    -- if prod -- analytics.dbt_deel_extra.dpa_agreement_activity
    ;;

set: details {
  fields: [
    dpa_agreement_id,
    contract_id,
    organization_id,
    activated_at_raw,
    status,
    updated_at_raw
    ]
}
# bilal_test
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: updated_at {
    group_label: "Updated At"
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension: dpa_agreement_id {
    type: number
    sql: ${TABLE}."DPA_AGREEMENT_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count_distinct_dpa_agreement_id {
    type: count_distinct
    sql: ${dpa_agreement_id} ;;
    drill_fields: [details*]
  }

  measure: count_distinct_contract_id {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [details*]
  }

  measure: count_distinct_org_id {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [details*]
  }
}
