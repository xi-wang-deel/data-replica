include: "/looker/views/dbt_product/base/rpt_product_recommendation_ab_test.view.lkml"
view: +rpt_product_recommendation_ab_test {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
              product,
              has_clicked,
              has_adopted,
              has_conversion,
              first_seen_date,
              first_clicked_date,
              product_adoption_date
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

dimension: control_or_test {
  type: string
  sql: case when ${organization_id} % 2 = 0 then 'Test' else 'Control' end;;
  description: "Whether the organization is part of the control or test groups in the AB Test"
}

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have seen a product recommendation"
  }

  measure: number_organizations_clicked {
    type: count_distinct
    sql: case when ${has_clicked} then ${organization_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have clicked on a product recommendation"
  }

  measure: number_organizations_adopted {
    type: count_distinct
    sql: case when ${has_adopted} then ${organization_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have adopted a product recommendation"
  }

  measure: number_organizations_converted {
    type: count_distinct
    sql: case when ${has_conversion} then ${organization_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have converted through the whole funnel, view, click, adoption, in that order"
  }

  measure: number_product_views {
    type: count_distinct
    sql: ${unique_key} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Products that orgs have seen"
  }

  measure: number_product_clicks {
    type: count_distinct
    sql: case when ${has_clicked} then ${unique_key} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Products on which orgs clicked"
  }

  measure: number_product_adoptions {
    type: count_distinct
    sql: case when ${has_adopted} then ${unique_key} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Products on which orgs adopted"
  }

  measure: number_product_conversions {
    type: count_distinct
    sql: case when ${has_conversion} then ${unique_key} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Products on which orgs adopted"
  }

  measure: total_views {
    type: sum
    sql: ${number_views} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of views"
  }

  measure: total_clicks {
    type: sum
    sql: ${number_clicks} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of clicks"
  }


}
