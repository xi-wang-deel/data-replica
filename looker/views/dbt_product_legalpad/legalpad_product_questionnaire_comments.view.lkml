view: legalpad_product_questionnaire_comments {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product_legalpad.legalpad_product_questionnaire_comments
    -- if prod -- analytics.dbt_product_legalpad.legalpad_product_questionnaire_comments
    ;;

  dimension: answer_id {
    type: number
    sql: ${TABLE}."ANSWER_ID" ;;
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_NAME" ;;
  }

  dimension: case_id {
    type: number
    sql: ${TABLE}."CASE_ID" ;;
  }

  dimension_group: comment_created {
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
    sql: CAST(${TABLE}."COMMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: comment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."COMMENT_ID" ;;
  }

  dimension: commenter_name {
    type: string
    sql: ${TABLE}."COMMENTER_NAME" ;;
  }

  dimension: field_name {
    type: string
    sql: ${TABLE}."FIELD_NAME" ;;
  }

  dimension: form_id {
    type: number
    sql: ${TABLE}."FORM_ID" ;;
  }

  dimension: is_customer_success_comment {
    type: yesno
    sql: ${TABLE}."IS_CUSTOMER_SUCCESS_COMMENT" ;;
  }

  dimension: message_body {
    type: string
    sql: ${TABLE}."MESSAGE_BODY" ;;
  }

  dimension: parent_id {
    type: number
    sql: ${TABLE}."PARENT_ID" ;;
  }

  dimension: section_id {
    type: number
    sql: ${TABLE}."SECTION_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [commenter_name, field_name, beneficiary_name]
  }
}
