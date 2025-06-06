view: sales_product_recommendations {
  sql_table_name:
  -- if dev -- dev_analytics.data_science.sales_product_recs
  -- if prod -- analytics.data_science.sales_product_recs
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Maciej Szturo ;;
## Created date: 2025-06-05 ;;
## Updated date: 2025-06-05;;
## Description: Model aims to recommend primary deel product to our clients.;;

#}


##################
#------SETS------#
##################

#{



#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_id {
    type: string
    primary_key: yes
    sql: concat(${TABLE}.organization_id, ${TABLE}.product, ${TABLE}.saved_at) ;;
    description: "Primary key in this table. Unique ID made of organization_id, product, saved_at_time."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Product name aligned with Product Data Hub."
  }

  dimension: explanation {
    type: string
    sql: ${TABLE}.explanation ;;
    description: "Brief note explaining why clients might want a product."
  }

  dimension: ownership {
    type: string
    sql: ${TABLE}.ownership ;;
    description: "CSM/Sales depending on who recommends a feature. Data comes from dim_product_features."
  }

  dimension: adoption_status {
    type: string
    sql: ${TABLE}.adoption_status ;;
    description: "CSM/Sales depending on who recommends a feature. Data comes from fact_organization_product_features_usage_daily."
  }

  dimension: recommendation_score {
    type: number
    sql: ${TABLE}.recommendation_score ;;
    value_format_name: percent_1
    description: "Score between 0% and 100%, that takes into account both popularity_score and the recency_boost_factor."
  }

  dimension: recommendation_rank {
    type: number
    sql: ${TABLE}.recommendation_rank ;;
    value_format_name: decimal_0
    description: "Rank between 1 and X where X is number of recommendations."
  }

  dimension: popularity_score {
    type: number
    sql: ${TABLE}.popularity_score ;;
    value_format_name: percent_1
    description: "Score between 0 and 1, indicating how popular given product is among other similar organizations."
  }

  dimension: days_since_available {
    type: number
    sql: ${TABLE}.days_since_available ;;
    value_format_name: decimal_0
    description: "Max first adoption date of a given product or feature."
  }

  dimension: is_purchased {
    type: yesno
    sql: ${TABLE}.is_purchased ;;
    description: "Flag (T/F) indication whether product is purchased or not."
  }

  dimension: recency_boost_factor {
    type: number
    sql: ${TABLE}.recency_boost_factor ;;
    value_format_name: decimal_4
    description: "A score between 0 and 0.7 based on days_since_available that increases the recommendation score. More recently added products get a higher boost."
  }

  dimension_group: saved {
    type: time
    timeframes: [time, date]
    sql: ${TABLE}.saved_at ;;
    description: "Timestamp when recommendation record was saved to the table."
  }

  #}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
  }
}
