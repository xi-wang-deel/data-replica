view: airflow_runs_daily {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.airflow_runs_daily
    -- if prod -- analytics.data_internal.airflow_runs_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:01/14/24;;
## Updated date:01/14/24;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      date_date,
      dag_id,
      run_key
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }


  dimension_group: date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: ""
  }

  dimension: dag_id {
    type: string
    sql: ${TABLE}.dag_id ;;
    description: ""
  }

  dimension: run_key {
    type: string
    sql: ${TABLE}.run_key ;;
    description: ""
  }

  dimension: run_time_mins {
    type: number
    sql: ${TABLE}.run_time_mins ;;
    description: ""
  }

  dimension: runs_success {
    type: number
    sql: ${TABLE}.runs_success ;;
    description: ""
  }

  dimension: runs_failed {
    type: number
    sql: ${TABLE}.runs_failed ;;
    description: ""
  }

  dimension: runs {
    type: number
    sql: ${TABLE}.runs ;;
    description: ""
  }

  dimension: errors {
    type: number
    sql: ${TABLE}.errors ;;
    description: ""
  }

  dimension: model_errors {
    type: number
    sql: ${TABLE}.model_errors ;;
    description: ""
  }

  dimension: test_errors {
    type: number
    sql: ${TABLE}.test_errors ;;
    description: ""
  }

  dimension: test_warnings {
    type: number
    sql: ${TABLE}.test_warnings ;;
    description: ""
  }

  dimension: test_failures {
    type: number
    sql: ${TABLE}.test_failures ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
