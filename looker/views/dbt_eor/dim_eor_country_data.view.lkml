view: dim_eor_country_data {
  sql_table_name: "DBT_EOR"."DIM_EOR_COUNTRY_DATA"
    ;;

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: country_data_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."COUNTRY_DATA_ID" ;;
  }

  dimension: country_owner_email {
    type: string
    sql: ${TABLE}."COUNTRY_OWNER_EMAIL" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: hiring_guide_country_name {
    type: string
    sql: ${TABLE}."HIRING_GUIDE_COUNTRY_NAME" ;;
  }

  dimension: insurance_fee {
    type: number
    sql: ${TABLE}."INSURANCE_FEE" ;;
  }

  dimension: max_day_work_hours {
    type: number
    sql: ${TABLE}."MAX_DAY_WORK_HOURS" ;;
  }

  dimension: max_holidays_yearly_rollover {
    type: number
    sql: ${TABLE}."MAX_HOLIDAYS_YEARLY_ROLLOVER" ;;
  }

  dimension: max_probation {
    type: number
    sql: ${TABLE}."MAX_PROBATION" ;;
  }

  dimension: max_salary {
    type: number
    sql: ${TABLE}."MAX_SALARY" ;;
  }

  dimension: max_sick_days {
    type: number
    sql: ${TABLE}."MAX_SICK_DAYS" ;;
  }

  dimension: max_week_work_days {
    type: number
    sql: ${TABLE}."MAX_WEEK_WORK_DAYS" ;;
  }

  dimension: min_holiday {
    type: number
    sql: ${TABLE}."MIN_HOLIDAY" ;;
  }

  dimension: min_probation {
    type: number
    sql: ${TABLE}."MIN_PROBATION" ;;
  }

  dimension: min_salary {
    type: number
    sql: ${TABLE}."MIN_SALARY" ;;
  }

  dimension: min_sick_days {
    type: number
    sql: ${TABLE}."MIN_SICK_DAYS" ;;
  }

  dimension: onboarding_time_frame {
    type: number
    sql: ${TABLE}."ONBOARDING_TIME_FRAME" ;;
  }

  dimension: standard_day_work_hours {
    type: number
    sql: ${TABLE}."STANDARD_DAY_WORK_HOURS" ;;
  }

  dimension: standard_week_work_days {
    type: number
    sql: ${TABLE}."STANDARD_WEEK_WORK_DAYS" ;;
  }

  dimension: start_date_buffer {
    type: number
    sql: ${TABLE}."START_DATE_BUFFER" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
}
