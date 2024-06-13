include: "/looker/views/dbt_product/integrations/base/fact_gp_integration_metrics.view.lkml"
view: +fact_gp_integration_metrics {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-06-13
## Updated date: 2024-06-13
## Description: What is the purpose of this view?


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

  measure: total_gp_revenue {
    type: sum
    description: "total gp related revenue streams in an organizational level"
    sql: ${revenue_usd} ;;
    value_format_name: currency_value_format
  }

  measure: total_gp_integration_revenue {
    type: sum
    description: "total gp related revenue streams in an organizational level if org is using integrations to sync gp resource"
    filters: [has_gp_integration_activated: "yes"]
    sql: ${revenue_usd} ;;
    value_format_name: currency_value_format
  }

  measure: perc_gp_integration_revenue {
    type: number
    description: "% of total gp related revenue streams in an organizational level are faciliated by integrations"
    sql: ${revenue_usd}/${total_gp_integration_revenue} ;;
    value_format_name: percent_1
  }

  measure: total_gp_gmv {
    type: sum
    description: "total gp related gmv in an organizational level"
    sql: ${gmv_usd} ;;
    value_format_name: currency_value_format
  }

  measure: total_gp_integration_gmv {
    type: sum
    description: "total gp related gmv in an organizational level if org is using integrations to sync gp resource"
    filters: [has_gp_integration_activated: "yes"]
    sql: ${gmv_usd} ;;
    value_format_name: currency_value_format
  }

  measure: perc_gp_integration_revenue {
    type: number
    description: "% of total gp related gmv in an organizational level are faciliated by integrations"
    sql: ${revenue_usd}/${total_gp_integration_revenue} ;;
    value_format_name: percent_1
  }

  measure: count_organization {
    type: count_distinct
    description: "distinct number of organizations"
    sql: ${organization_id} ;;
  }

  measure: gp_integration_gmv_per_org {
    type: number
    description: "gp related gmv if org is using integrations to sync gp resource per organization"
    sql: ${total_gp_integration_gmv}/${count_organization} ;;
    value_format_name: percent_1
  }

  measure: gp_integration_revenue_per_org {
    type: number
    description: "gp related revenue streams if org is using integrations to sync gp resource per organization"
    sql: ${total_gp_integration_revenue}/${count_organization} ;;
    value_format_name: percent_1
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
