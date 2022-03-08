view: fact_salary_insights {
  sql_table_name: (select * from "DBT_PRODUCT"."FACT_SALARY_INSIGHTS" where confidence != 'low')
      ;;

    dimension: confidence {
      type: string
      sql: ${TABLE}."CONFIDENCE" ;;
    }

    dimension: country {
      type: string
      map_layer_name: countries
      sql: ${TABLE}."COUNTRY" ;;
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
      sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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

    dimension: histogram {
      type: string
      sql: ${TABLE}."HISTOGRAM" ;;
    }

    dimension: job_title {
      type: string
      sql: ${TABLE}."JOB_TITLE" ;;
    }

    dimension: job_title_fuzzy {
      type: string
      sql: ${TABLE}."JOB_TITLE_FUZZY" ;;
    }

    dimension: median {
      type: number
      value_format: "$#,##0.00"
      sql: ${TABLE}."MEDIAN" ;;
    }

    dimension: salary_insight_id {
      type: number
      sql: ${TABLE}."SALARY_INSIGHT_ID" ;;
    }

    dimension: seniority_id {
      type: number
      sql: ${TABLE}."SENIORITY_ID" ;;
    }

    dimension: seniority_level {
      type: number
      sql: ${TABLE}."SENIORITY_LEVEL" ;;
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

    #########################
    #---CUSTOM DIMENSIONS---#
    #########################

    dimension: country_jobtitle_seniority {
      type: string
      sql: concat(${country}, ${job_title}, ${seniority_level}) ;;
      primary_key: yes
    }

    ############
    #---SETS---#
    ############

    set: detail {
      fields: [
        country,
        job_title,
        seniority_level,
        median
      ]
    }

    ################
    #---MEASURES---#
    ################

    measure: count {
      type: count
      drill_fields: [detail*]
    }
  }
