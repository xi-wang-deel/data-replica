include: "/looker/views/dbt_product/base/fact_connectivity_org_monthly_activity.view.lkml"
view: +fact_connectivity_org_monthly_activity {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-17
## Updated date: 2024-03-17
## Description:


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      activity_month_raw,
      organization_id,
      product_name,
      product_category,
      product_segment,
      number_of_products_used,
      has_active_api_usage,
      has_active_deel_integration,
      has_active_partner_integration
    ]
  }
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
  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count unique organizations."
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
