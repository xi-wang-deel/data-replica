view: fact_signup_and_onboarding_organizations {
  sql_table_name: "DBT_PRODUCT"."FACT_SIGNUP_AND_ONBOARDING_ORGANIZATIONS"
    ;;

  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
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
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}."MINUTES_IN_ONBOARDING" ;;
  }

  dimension_group: signup_completed_datetime {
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
    sql: CAST(${TABLE}."SIGNUP_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: onboarding_completed_datetime {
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
    sql: CAST(${TABLE}."ONBOARDING_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }



##### MEASURES #####



  measure: count {
    type: count
    drill_fields: []
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

}
