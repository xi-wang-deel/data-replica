view: dim_organization_profiles {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_organization_profiles
    -- if prod -- analytics.dbt_postgres_rds.dim_organization_profiles
    ;;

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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_profile_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_PROFILE_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: job_seniority_id {
    type: number
    sql: ${TABLE}."JOB_SENIORITY_ID" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: sequence_number_of_manager_per_org {
    type: number
    sql: ${TABLE}."SEQUENCE_NUMBER_OF_MANAGER_PER_ORG" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_organization_profiles {
    type: count_distinct
    sql: ${organization_profile_id} ;;
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: count_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
  }

  measure: managers_per_organization {
    type: number
    value_format: "0.0"
    sql: ${count_organization_profiles} / nullif(${count_organizations},0);;
  }
}
