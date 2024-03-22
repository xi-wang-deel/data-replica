view: dim_integration_survey_answer_items {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_integration_survey_answer_items
    -- if prod -- analytics.dbt_product.dim_integration_survey_answer_items
    ;;

  dimension: answer_id {
    type: number
    sql: ${TABLE}."ANSWER_ID" ;;
  }

  dimension: answer_item_id {
    type: number
    sql: ${TABLE}."ANSWER_ITEM_ID" ;;
  }

  dimension: category_value {
    type: string
    sql: ${TABLE}."CATEGORY_VALUE" ;;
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

  dimension: selected_option_free_text {
    type: string
    sql: ${TABLE}."SELECTED_OPTION_FREE_TEXT" ;;
  }

  dimension: selected_option_value {
    type: string
    sql: ${TABLE}."SELECTED_OPTION_VALUE" ;;
  }


##### MEASURES #####



  measure: count {
    type: count
    drill_fields: []
  }
}
