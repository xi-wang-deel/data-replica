view: prospects_product_recommendations{
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.prospects_product_recs
  -- if prod -- analytics.dbt_machine_learning.prospects_product_recs
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:;;
## Updated date:;;
## Description:' '.;;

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

  dimension: company_size {
    type: string
    sql: ${TABLE}.company_size ;;
    description: "Size of the company:
    - Lower SMB: 1-50
    - Upper SMB: 51-200
    - Ent: 2000+
    - MM: 201-2000
    "
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 digits country code"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country name"
  }

  dimension: explanation {
    type: string
    sql: ${TABLE}.explanation ;;
    description: "Why this product has been recommended?"
  }

  dimension: popularity_score {
    type: number
    sql: ${TABLE}.popularity_score ;;
    description: "Score based on popularity of certain product/feature."
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Product/feature name taken from fact_organization_product_features_usage_daily"
  }

  dimension_group: saved {
    type: time
    timeframes: [time, date]
    sql: ${TABLE}.saved_at ;;
    description: "Timestamp when recommendation was generated."
  }

#}

##################
#---MEASURES  ---#
##################


  measure: count {
    type: count
  }
}
