view: legalpad_product_questionnaire_progress {
  sql_table_name: "DBT_PRODUCT_LEGALPAD"."LEGALPAD_PRODUCT_QUESTIONNAIRE_PROGRESS"
    ;;

  dimension: case_id {
    type: number
    sql: ${TABLE}."CASE_ID" ;;
  }

  dimension: num_fields {
    type: number
    sql: ${TABLE}."NUM_FIELDS" ;;
  }

  dimension: num_filled {
    type: number
    sql: ${TABLE}."NUM_FILLED" ;;
  }

  dimension: percent_filled {
    type: number
    sql: ${TABLE}."PERCENT_FILLED" ;;
  }

  dimension: section_id {
    type: number
    sql: ${TABLE}."SECTION_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
