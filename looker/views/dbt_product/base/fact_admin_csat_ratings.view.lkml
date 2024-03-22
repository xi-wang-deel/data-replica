view: fact_admin_csat_ratings {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_admin_csat_ratings
    -- if prod -- analytics.dbt_product.fact_admin_csat_ratings
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:11/28/23;;
## Updated date:11/28/23;;
## Description:'This table shows the CSAT reviews in Admin (not in the app)';;

#}

##################
#------SETS------#
##################

#{

  set: rating_details {
    fields: [admin_product_review_id, product, user_id, team_name, rating, action, category, message, created_at_date]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: admin_product_review_id {
    type: number
    sql: ${TABLE}.admin_product_review_id ;;
    description: "unique key"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "foreign key which connects to the users table"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "product name"
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "category of the product"
  }

  dimension: action {
    type: string
    sql: ${TABLE}.action ;;
    description: "action after which review was submitted"
  }

  dimension: message {
    type: string
    sql: ${TABLE}.message ;;
    description: "message which was submitted with the review"
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "team that owns the review"
  }

  dimension: rating {
    type: string
    sql: ${TABLE}.rating ;;
    description: "rating of the review"
  }

  dimension: message_category {
    type: string
    sql: ${TABLE}.message_category ;;
    description: "category of the product"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Date when the record was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Date when the record was updated"
  }

  dimension: data {
    type: string
    sql: ${TABLE}.data ;;
    description: "different json data valuable for the review"
  }

#}

##################
#----MEASURES----#
##################

#{

#}

}
