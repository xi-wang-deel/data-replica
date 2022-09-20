
view: fact_reconciliation_tags {
  sql_table_name: "DBT_TREASURY"."FACT_RECONCILIATION_TRANSACTION_TAGS"
    ;;

  dimension: reconciliation_transaction_tag_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."RECONCILIATION_TRANSACTION_TAG_ID" ;;
  }

    dimension: reconciliation_id {
    type: number
    sql: ${TABLE}."RECONCILIATION_ID" ;;
  }

  dimension: tag_name {
    type: number
    sql: ${TABLE}."TAG_NAME" ;;
  }

  dimension: tag_comment {
    type: string
    sql: ${TABLE}."TAG_COMMENT" ;;
  }


  ###### CUSTOM DIMENSIONS ##########




  ####### MEASURES ##########



  ##############
  #---SET DETAIL---#
  ##############






}
