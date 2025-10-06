view: dim_product_features {
  sql_table_name:
   -- if dev -- dev_analytics.core.dim_product_features
   -- if prod -- analytics.core.dim_product_features
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:12/09/24;;
## Updated date:12/09/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: feature_uuid {
    type: string
    sql: ${TABLE}.feature_uuid ;;
    primary_key: yes
    description: "UUID of a feature."
  }

  dimension: feature_name {
    type: string
    sql: ${TABLE}.feature_name ;;
    description: "Feature name - the same as inProduct Data hub table fact_organization_product_features_usage_monthly.sql"
  }

  dimension: ownership {
    type: string
    sql: ${TABLE}.recommendation_ownership ;;
    description: "Team responsible for pitching this feature / product to clients (CSM / sales)."
  }

  dimension: adoption_threshold_definition {
    type: string
    sql: ${TABLE}.adoption_threshold_definition ;;
    description: "Definition of the feature adoption."
  }

  dimension: is_recommendable {
    type: yesno
    sql: ${TABLE}.is_recommendable ;;
    description: "Flag [T/F] indicating whether feature is recommendable in Product Recommender."
  }

  dimension: is_revenue_generating {
    type: yesno
    sql: ${TABLE}.is_revenue_generating ;;
    description: "Flag [T/F] indicating whether feature adoption generates revenue."
  }

#}

}
