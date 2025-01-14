include: "/looker/views/analytics/machine_learning/base/organization_product_recommendations.view.lkml"

  view: +organization_product_recommendations {



##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Maciej Szturo' ;;
## Created date: 2024-12-16;;
## Description: 'Refined model organization_product_recommendations.';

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

  measure: count_orgs_adopted {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    filters: [adoption_status: "adopted"]
    description: "Count organizations with a product item adopted."
  }

  measure: count_orgs_eligible {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count organizations eligible to adopt a product item."
  }

  measure: percentage_orgs_adopted {
    type: number
    label: "% Orgs Adopted"
    sql: ${count_orgs_adopted} / nullif(${count_orgs_eligible}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with selected product item adopted. Formula: count_orgs_adopted / count_orgs_eligible."
  }

  measure: avg_recommendation_score {
    type: average
    sql: ${recommendation_score} ;;
    filters: [adoption_status: "no_adoption, early_adoption"]
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Average Recommendation Score calculated out of orgs with early_adoption or no_adoption."
  }

    measure: rank_list {
      type: list
      list_field: product
      description: "Measure that displays a product name in a pivot view. Allows to easily identify TOP X recommended features."
    }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
  }
