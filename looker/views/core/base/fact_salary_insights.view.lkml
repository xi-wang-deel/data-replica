view: fact_salary_insights {
  sql_table_name:
  -- if dev -- dev_analytics.core.fact_ds_salary_insights
  -- if prod -- analytics.core.fact_ds_salary_insights
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MORIS_MOYSIS' ;;
## Updated date:06/20/25;;
## Description:'View of Salary Insights Data';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: confidence {
    type: string
    sql: ${TABLE}."CONFIDENCE" ;;
  }

  dimension: confidence_value {
    type: number
    value_format: "$#,##0.00"
    sql: ${TABLE}."CONFIDENCE_VALUE" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: d1 {
    type: number
    value_format: "$#,##0.00"
    sql: ${TABLE}."D1" ;;
  }

  dimension: d9 {
    type: number
    value_format: "$#,##0.00"
    sql: ${TABLE}."D9" ;;
  }

  dimension: original_salary_count {
    type: number
    value_format: "$#,##0.00"
    sql: ${TABLE}."ORIGINAL_SALARY_COUNT" ;;
  }

  dimension: cpmbined_salary_count {
    type: number
    value_format: "$#,##0.00"
    sql: ${TABLE}."COMBINED_SALARY_COUNT" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: job_cluster {
    type: string
    sql: ${TABLE}."JOB_CLUSTER" ;;
  }

  dimension: median {
    type: number
    value_format: "$#,##0.00"
    sql: ${TABLE}."MEDIAN" ;;
  }

  dimension: salary_insight_key {
    type: number
    sql: ${TABLE}."SALARY_INSIGHT_KEY" ;;
    primary_key: yes
  }


  dimension: seniority_level {
    type: number
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: inference {
    type: string
    sql: ${TABLE}."INFERENCE" ;;
  }


  dimension_group: saved_date {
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
    sql: (${TABLE}."SAVED_DATE") ;;
  }

  dimension_group: calculated_date {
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
    sql: (${TABLE}."CALCULATED_DATE") ;;
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      country,
      job_title,
      seniority_level,
      median
    ]
  }
#}

################
#---MEASURES---#
################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }
#}

}
