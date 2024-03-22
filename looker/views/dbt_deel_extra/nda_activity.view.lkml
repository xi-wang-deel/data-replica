view: nda_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.nda_activity
    -- if prod -- analytics.dbt_deel_extra.nda_activity
    ;;

  set: details {
    fields: [
      nda_id,
      activated_at_raw,
      created_at_raw,
      contract_id,
      organization_id
    ]
  }

  dimension_group: activated_at {
    group_label: "Activated At"
    label: ""
    description: "Time when the NDA was activated"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_id {
    description: "ID of the contract linked to the NDA"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created_at {
    group_label: "Created At"
    label: ""
    description: "Time when the NDA was created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: date {
    group_label: "Date"
    label: ""
    description: "Day to day timeline since 2018"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension: is_month_last_day_or_now {
    description: "Flag to filter on last day of the month + current date"
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: nda_id {
    description: "ID of the NDA"
    type: number
    sql: ${TABLE}."NDA_ID" ;;
  }

  dimension: organization_id {
    description: "ID of the organization"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: unique_key {
    primary_key: yes
    description: "Primary key"
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count_distinct {
    label: "Count Distinct Active NDA IDs"
    type: count_distinct
    sql: ${nda_id} ;;
    drill_fields: [details*]
  }

  measure: count_distinct_contracts {
    label: "Count Distinct Contracts"
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [details*]
  }
}
