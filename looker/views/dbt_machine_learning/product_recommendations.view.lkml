view: product_recommendations {
  sql_table_name: "DBT_MACHINE_LEARNING"."PRODUCT_RECS" ;;

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Organization ID"
  }
  dimension: product {
    type: string
    sql: ${TABLE}."PRODUCT" ;;
    description: "Product name aligned with Product Data Hub."
  }
  dimension: explanation {
    type: string
    sql: ${TABLE}."EXPLANATION" ;;
    description: "Brief note explaining why clients might want a product."
  }
  dimension: unique_id {
    type: string
    primary_key: yes
    sql: concat(${TABLE}."ORGANIZATION_ID",${TABLE}."PRODUCT",${TABLE}."SAVED_AT") ;;
    description: "Primary key in this table. Unique ID made of organization_id, product, saved_at_time."
  }
  dimension: recstrength {
    type: number
    sql: ${TABLE}."RECSTRENGTH" ;;
    value_format_name: decimal_2
    description: "Score between 0 and 1 representing recommendation strength."
  }
  dimension_group: saved {
    type: time
    timeframes: [time]
    sql: ${TABLE}."SAVED_AT" ;;
    description: "Timestamp when recommendation record was saved to the table."
  }
  measure: count {
    type: count
  }
}
