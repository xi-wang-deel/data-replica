view: fact_contractors {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTORS"
    ;;

  dimension: unique_key {
    primary_key: yes
    type: number
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: contractor_profile_created {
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
    sql: ${TABLE}."CONTRACTOR_PROFILE_CREATED_AT" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension_group: date {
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

  dimension: is_active_contractor {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE_CONTRACTOR" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  measure: count_all_contractors {
    label: "Count All Contractors"
    description: "Distinct count of all contractors that are present on the platform (i.e. have started the sign up process and are not archived)"
    type: count_distinct
    sql:  ${contractor_profile_id} ;;
    drill_fields: [contractor_profile_id, contractor_profile_created_raw, is_active_contractor]
  }

  measure: count_active_contractors {
    label: "Count Active Contractors"
    description: "Distinct count of all contractors that have at least 1 active contract on a given day"
    type: count_distinct
    sql:  ${contractor_profile_id} ;;
    filters: [is_active_contractor: "TRUE"]
    drill_fields: [contractor_profile_id, contractor_profile_created_raw, is_active_contractor]
  }
}
