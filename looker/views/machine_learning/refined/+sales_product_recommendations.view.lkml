include: "/looker/views/machine_learning/base/sales_product_recommendations.view.lkml"

view: +sales_product_recommendations {



##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Maciej Szturo' ;;
## Created date: 2024-12-16;;
## Description: 'Refined model sales_product_recommendations.';

#}


########################
#------PARAMETERS------#
########################

#{

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      dim_organization.company_name,
      product,
      recommendation_score,
      adoption_status
    ]
  }

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{

#}

##################
#----MEASURES----#
##################

#{

  measure: count_orgs_purchased {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    filters: [adoption_status: "purchased"]
    description: "Count organizations with a product purchased."
  }

  measure: count_orgs_eligible {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count organizations eligible to purchase a product."
  }

  measure: percentage_orgs_purchased {
    type: number
    label: "% Orgs Adopted"
    sql: ${count_orgs_purchased} / nullif(${count_orgs_eligible}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with selected product item purchased. Formula: count_orgs_purchased / count_orgs_eligible."
  }

  measure: avg_recommendation_score {
    type: average
    sql: ${recommendation_score} ;;
    filters: [adoption_status: "not_purchased"]
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Average Recommendation Score calculated out of orgs with not_purchased."
  }

  measure: rank_list {
    type: list
    list_field: product
    description: "Measure that displays a product name in a pivot view. Allows to easily identify TOP X recommended products."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
