include: "/looker/views/dbt_product/base/dim_products_of_interests.view.lkml"
view: +dim_products_of_interests {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      product_of_interest_created_at_raw,
      first_time_product_activated_raw,
      product_name,
      is_product_activated
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################



  measure: products_of_interest {
    type: count
    drill_fields: [detail*]
  }

  measure: avg_minutes_to_onboard_products {
    type: average
    value_format: "0"
    sql: ifnull(${minutes_to_product_activation},0);;
    drill_fields: [detail*]
    description: "how long does it take on average to activate the product after showing interest"
  }

  measure: avg_hours_to_onboard_products {
    type: average
    value_format: "0"
    sql: ifnull(${minutes_to_product_activation}/60,0);;
    drill_fields: [detail*]
    description: "how long does it take on average to activate the product after showing interest"
  }

  measure: median_minutes_to_onboard_products {
    type: median
    value_format: "0"
    sql: ifnull(${minutes_to_product_activation},0);;
    drill_fields: [detail*]
    description: "how long does it take on median to activate the product after showing interest"
  }

  measure: median_hours_to_onboard_products {
    type: median
    value_format: "0"
    sql: ifnull(${minutes_to_product_activation}/60,0);;
    drill_fields: [detail*]
    description: "how long does it take on median to activate the product after showing interest"
  }

  measure: number_organizations {
    type: count_distinct
    value_format: "0"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: activated_products {
    type: count
    value_format: "0"
    drill_fields: [detail*]
    description: "number of products that were adopted by the company"
    filters: [is_product_activated: "true"]
  }

  measure: non_activated_products {
    type: count
    value_format: "0"
    drill_fields: [detail*]
    description: "number of products that were not adopted by the company"
    filters: [is_product_activated: "false"]
  }

  measure: pctg_activated_products {
    type: number
    value_format_name: percent_1
    sql: div0(${activated_products}, ${products_of_interest});;
    drill_fields: [detail*]
    description: "out of all the products that were marked as interest, how many ended up being adopted"
  }


}
