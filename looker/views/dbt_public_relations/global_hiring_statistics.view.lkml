view: global_hiring_statistics {
  sql_table_name: "DBT_PUBLIC_RELATIONS"."GLOBAL_HIRING_STATISTICS"
    ;;

  dimension: age_bracket {
    type: string
    sql: ${TABLE}."AGE_BRACKET" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: hiring_country {
    type: string
    sql: ${TABLE}."HIRING_COUNTRY" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension_group: month {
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
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  ##################
  #---PARAMETERS---#
  ##################

  parameter: timeframe_start_date {
    type: date_time
    description: "Timeframe start date."
  }

  parameter: timeframe_end_date {
    type: date_time
    description: "Timeframe end date."
  }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: is_start_date {
    type: yesno
    sql: ${month_date} = date_trunc('month', {% parameter timeframe_start_date %}) ;;
  }

  dimension: is_end_date {
    type: yesno
    sql: ${month_date} = date_trunc('month',{% parameter timeframe_end_date %}) ;;
  }

  ################
  #–--MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_workers_salary {
    type: sum
    sql: iff(${TABLE}."TOTAL_WORKERS_SALARY" is null, 0, 1) ;;
  }

  measure: count_new_workers_salary {
    type: sum
    sql: iff(${TABLE}."TOTAL_NEW_WORKERS_SALARY" is null, 0, 1) ;;
  }

  measure: count_remote_workers_salary {
    type: sum
    sql: iff(${TABLE}."TOTAL_REMOTE_WORKERS_SALARY" is null, 0, 1) ;;
  }

  measure: count_new_remote_workers_salary {
    type: sum
    sql: iff(${TABLE}."TOTAL_NEW_REMOTE_WORKERS_SALARY" is null, 0, 1) ;;
  }

  measure: total_hiring_organizations {
    type: sum
    sql: ${TABLE}."TOTAL_HIRING_ORGANIZATIONS" ;;
  }

  measure: total_hiring_organizations_new_workers {
    type: sum
    sql: ${TABLE}."TOTAL_HIRING_ORGANIZATIONS_NEW_WORKERS" ;;
  }

  measure: total_hiring_organizations_remote_workers {
    type: sum
    sql: ${TABLE}."TOTAL_HIRING_ORGANIZATIONS_REMOTE_WORKERS" ;;
  }

  measure: total_hiring_organizations_new_remote_workers {
    type: sum
    sql: ${TABLE}."TOTAL_HIRING_ORGANIZATIONS_NEW_REMOTE_WORKERS" ;;
  }

  measure: total_new_remote_workers {
    type: sum
    sql: ${TABLE}."TOTAL_NEW_REMOTE_WORKERS" ;;
  }

  measure: total_new_remote_workers_salary {
    type: sum
    sql: ${TABLE}."TOTAL_NEW_REMOTE_WORKERS_SALARY" ;;
  }

  measure: total_new_workers {
    type: sum
    sql: ${TABLE}."TOTAL_NEW_WORKERS" ;;
  }

  measure: total_new_workers_salary {
    type: sum
    sql: ${TABLE}."TOTAL_NEW_WORKERS_SALARY" ;;
  }

  measure: total_remote_workers {
    type: sum
    sql: ${TABLE}."TOTAL_REMOTE_WORKERS" ;;
  }

  measure: total_remote_workers_salary {
    type: sum
    sql: ${TABLE}."TOTAL_REMOTE_WORKERS_SALARY" ;;
  }

  measure: total_workers {
    type: sum
    sql: ${TABLE}."TOTAL_WORKERS" ;;
  }

  measure: total_workers_salary {
    type: sum
    sql: ${TABLE}."TOTAL_WORKERS_SALARY" ;;
  }

}
