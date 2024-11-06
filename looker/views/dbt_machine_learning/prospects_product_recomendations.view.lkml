view: prospects_product_recommendations{
  sql_table_name: "DBT_MACHINE_LEARNING"."PROSPECTS_PRODUCT_RECS" ;;

  dimension: company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
    description: "Size of the company:
                    - Lower SMB: 1-50
                    - Upper SMB: 51-200
                    - Ent: 2000+
                    - MM: 201-2000
                  "
  }
  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
    description: "2 digits country code"
  }
  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
    description: "Country name"
  }
  dimension: explanation {
    type: string
    sql: ${TABLE}."EXPLANATION" ;;
    description: "Why this poroduct has been recommended?"
  }
  dimension: popularity_score {
    type: number
    sql: ${TABLE}."POPULARITY_SCORE" ;;
    description: "Score based on popularity of certain product/feature."
  }
  dimension: product {
    type: string
    sql: ${TABLE}."PRODUCT" ;;
    description: "Product/feature name taken from fact_organization_product_features_usage_daily"
  }
  dimension_group: saved {
    type: time
    timeframes: [time, date]
    sql: ${TABLE}."SAVED_AT" ;;
    description: "Timestamp when recommendation was generated."
  }
  measure: count {
    type: count
  }
}
