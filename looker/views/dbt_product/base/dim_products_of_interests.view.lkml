view: dim_products_of_interests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_products_of_interests
    -- if prod -- analytics.dbt_product.dim_products_of_interests
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/09/24;;
## Updated date:02/09/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "the organization_id which corresponds to the organization that was interested in a product"
  }

  dimension: product_of_interest_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.product_of_interest_id ;;
    description: "unique key for the product"
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    description: "the name of the product the customer was interested in at sign up"
  }

  dimension_group: product_of_interest_created_at {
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
    sql: ${TABLE}.product_of_interest_created_at ;;
    description: "the time the interest in the product was expressed"
  }

  dimension_group: first_time_product_activated {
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
    sql: ${TABLE}.first_time_product_activated ;;
    description: "the first time the product was activated for the given organization"
  }

  dimension: minutes_to_product_activation {
    type: number
    sql: ${TABLE}.minutes_to_product_activation ;;
    description: "time to activate product, in minutes"
  }

  dimension: is_product_activated {
    type: yesno
    sql: ${TABLE}.is_product_activated ;;
    description: "a boolean that indiciates if the client is currently using said product that they were interested in"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
