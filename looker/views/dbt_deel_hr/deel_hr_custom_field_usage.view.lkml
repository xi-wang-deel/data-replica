view: deel_hr_custom_field_usage {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_custom_field_usage
    -- if prod -- analytics.dbt_deel_hr.deel_hr_custom_field_usage
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension: custom_field_id {
    type: number
    sql: ${TABLE}."CUSTOM_FIELD_ID" ;;
  }

  dimension: deel_hr_custom_usage_id {
    type: string
    sql: ${TABLE}."DEEL_HR_CUSTOM_USAGE_ID" ;;
  }

  dimension: field_name {
    type: string
    sql: ${TABLE}."FIELD_NAME" ;;
  }

  dimension: field_type {
    type: string
    sql: ${TABLE}."FIELD_TYPE" ;;
  }

  dimension: field_value {
    type: string
    sql: ${TABLE}."FIELD_VALUE" ;;
  }

  dimension: field_placement {
    type: string
    sql: ${TABLE}."FIELD_PLACEMENT" ;;
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }

  dimension: is_country_specific_field {
    type: yesno
    sql: ${TABLE}."IS_COUNTRY_SPECIFIC_FIELD" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT";;
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}."WORKER_TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: [field_name]
  }
}
