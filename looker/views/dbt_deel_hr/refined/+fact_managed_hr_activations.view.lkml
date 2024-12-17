include: "/looker/views/dbt_deel_hr/base/fact_managed_hr_activations.view.lkml"
view: +fact_managed_hr_activations {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-12-14
## Updated date: 2024-12-14
## Description: model combining country activation and product activation level data.
## One row per country activation per product activation.
## If a product activation does not have any country activations, it will still be included.


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_distinct_organizations {
    group_label: "Count"
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of unique organizations"
  }

  measure: count_distinct_countries {
    group_label: "Count"
    type: count_distinct
    sql: ${country_code} ;;
    description: "Count of unique country codes"
  }

  measure: count_distinct_country_activations {
    group_label: "Count"
    type: count_distinct
    sql: ${country_activation_id} ;;
    description: "Count of unique country activations. This is one per country per product so is the lowest level of granularity."
  }

  measure: count_distinct_product_activations {
    group_label: "Count"
    type: count_distinct
    sql: ${product_activation_id} ;;
    description: "Count of unique product activations. This is (currently) one per organization."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
