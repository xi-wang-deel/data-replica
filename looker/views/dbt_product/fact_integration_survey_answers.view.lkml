view: fact_integration_survey_answers {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_integration_survey_answers
    -- if prod -- analytics.dbt_product.fact_integration_survey_answers
    ;;

  dimension: answer_id {
    type: number
    sql: ${TABLE}."ANSWER_ID" ;;
  }

  dimension: answered_by_id {
    type: number
    sql: ${TABLE}."ANSWERED_BY_ID" ;;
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

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: skipped {
    type: yesno
    sql: ${TABLE}."SKIPPED" ;;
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



  measure: total_surveys {
    type: count
    # commented out because getting error with type count
    # sql: ${answer_id} ;;
    drill_fields: []
  }

  measure: skipped_surveys {
    type: count_distinct
    sql: case when ${skipped} = 'true' then ${answer_id} end ;;
  }

  measure: completed_surveys {
    type: count_distinct
    sql: case when ${skipped} = 'false' then ${answer_id} end ;;
  }

  measure: skip_ratio {
    type: number
    value_format_name: percent_1
    sql: ${skipped_surveys} / ${total_surveys} ;;
  }

  measure: completion_ratio {
    type: number
    value_format_name: percent_1
    sql: ${completed_surveys} / ${total_surveys} ;;
  }
}
