view: legalpad_product_unique_question_set {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product_legalpad.legalpad_product_unique_question_set
    -- if prod -- analytics.dbt_product_legalpad.legalpad_product_unique_question_set
    ;;

  dimension: field_name {
    type: string
    sql: ${TABLE}."FIELD_NAME" ;;
  }

  dimension: field_placeholder {
    type: string
    sql: ${TABLE}."FIELD_PLACEHOLDER" ;;
  }

  dimension: field_type {
    type: string
    sql: ${TABLE}."FIELD_TYPE" ;;
  }

  dimension: form_id {
    type: number
    sql: ${TABLE}."FORM_ID" ;;
  }

  dimension: group_name {
    type: string
    sql: ${TABLE}."GROUP_NAME" ;;
  }

  dimension: parent_id {
    type: number
    sql: ${TABLE}."PARENT_ID" ;;
  }

  dimension: question_id {
    type: number
    sql: ${TABLE}."QUESTION_ID" ;;
  }

  dimension: section_id {
    type: number
    sql: ${TABLE}."SECTION_ID" ;;
  }

  dimension: unique_id {
    type: string
    sql: ${TABLE}."UNIQUE_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [group_name, field_name]
  }
}
