view: mobile_app_ratings {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_mobility.mobile_app_ratings
   -- if prod -- analytics.dbt_mobility.mobile_app_ratings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/03/24;;
## Updated date:09/03/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique ID for the record"
  }

  dimension: review_id {
    type: number
    sql: ${TABLE}.review_id ;;
    description: "Unique Id for the review in each store"
  }

  dimension: rating {
    type: number
    sql: ${TABLE}.rating ;;
    description: "Rating from 1 to 5"
  }

  dimension: review {
    type: string
    sql: ${TABLE}.review ;;
    description: "String review"
  }

  dimension: store {
    type: string
    sql: ${TABLE}.store ;;
    description: "What store the review was done in"
  }

  dimension_group: last_modified_at {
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
    sql: ${TABLE}.last_modified_at ;;
    description: "Timestamp for the record last modified date"
  }

#}

}
