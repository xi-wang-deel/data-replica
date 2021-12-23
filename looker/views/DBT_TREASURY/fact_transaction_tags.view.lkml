view: fact_transaction_tags {
  sql_table_name: "DBT_TREASURY"."FACT_TRANSACTION_TAGS"
    ;;

  dimension: financial_transaction_tag_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."FINANCIAL_TRANSACTION_TAG_ID" ;;
  }

  dimension: financial_transaction_id {
    type: number
    hidden: yes
    sql: ${TABLE}."FINANCIAL_TRANSACTION_ID" ;;
  }

  dimension: tag_comment {
    type: string
    sql: ${TABLE}."TAG_COMMENT" ;;
  }

  dimension: tag_name {
    type: string
    sql: ${TABLE}."TAG_NAME" ;;
  }

  measure: count {
    type: count
    drill_fields: [tag_name]
  }
}
