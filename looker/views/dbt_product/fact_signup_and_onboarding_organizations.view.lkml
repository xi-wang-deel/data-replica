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

 measure: total_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: []
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

  measure: onboarded_in_30_days {
    label: "Onboarded in 30 days"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${organization_id} end ;;
  }

  measure: onboarded_in_30_days_avg_days {
    label: "Onboarded in 30 days - AVG Onboarding Days"
    type: average
    value_format: "0.0"
    sql:  (case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${minutes_in_onboarding} end)/1440 ;;
  }

  measure: onboarded_in_30_days_out_total_signed_up {
    label: "Onboarded in 30 days over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / ${total_organizations};;
  }

  measure: count_onboarding_completions {
    label: "Count Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null then ${organization_id} end ;;
  }

  measure: total_onboarded_out_of_total_signed_up {
    label: "Total Onboarded over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / ${total_organizations};;
  }

}
