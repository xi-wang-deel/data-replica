view: fact_product_recommendations_adoption {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_product_recommendations_adoption
   -- if prod -- analytics.core.fact_product_recommendations_adoption
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'This model shows the product recommendation cycles and adoption status to track the success of recommendations made through various channels.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "This is a unique md5 hash on cycle_number, organization_id, product, recommendation_channel"
    primary_key: yes
  }

  dimension: cycle_number {
    type: number
    sql: ${TABLE}.cycle_number ;;
    description: "Cycle number of the recommendation. Consecutive no adoption recommendation cycles are merged with the cycle following with adoption."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization id"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Product feature that is recommended"
  }

  dimension: recommendation_channel {
    type: string
    sql: ${TABLE}.recommendation_channel ;;
    description: "Recommendation channel used for this feature. Recommendation engine or Marketing Banner"
  }

  dimension_group: first_recommendation {
    type: time
    timeframes: [date, week, month]
    sql: ${TABLE}.first_recommendation_date ;;
    description: "Date when the recommendation cycle started"
  }

  dimension: last_recommendation_date {
    type: date
    sql: ${TABLE}.last_recommendation_date ;;
    description: "Date when the recommendation cycle ended. Today's date is entered if the cycle still continues."
  }

  dimension: recommendation_count {
    type: number
    sql: ${TABLE}.recommendation_count ;;
    description: "Total days this product is recommended during the given cycle."
  }

  dimension: impression_count {
    type: number
    sql: ${TABLE}.impression_count ;;
    description: "Total count of impressions the given marketing banner got for the given recommendation cycle."
  }

  dimension: click_count {
    type: number
    sql: ${TABLE}.click_count ;;
    description: "Total count of clicks the given marketing banner got for the given recommendation cycle."
  }

  dimension: avg_recommendation_rank {
    type: number
    sql: ${TABLE}.avg_recommendation_rank ;;
    description: "Average recommendation rank of the product per cycle"
  }

  dimension: adoption_date {
    type: date
    sql: ${TABLE}.adoption_date ;;
    description: "Date of the adoption assoicated with the given recommendation cycle"
  }

  dimension: was_successfull {
    type: yesno
    sql: ${TABLE}.was_successfull ;;
    description: "True if the recommendation cycle followed by an adoption."
  }

  dimension: total_revenue_in_usd {
    type: number
    sql: ${TABLE}.total_revenue_in_usd ;;
    value_format_name: usd
    description: "Total revenue in USD that is collected for this feature per each organization. The sum is calculated for the period between the date of adoption to current date for the 1st successfull adoption cycle."
  }

#}

}
