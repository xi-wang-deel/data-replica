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
    description: "total revenue associated with GP"
    sql: ${revenue_usd} ;;
    group_label: "Revenue Metrics"
    value_format_name: currency_value_format
  }

  measure: total_gp_integration_revenue {
    type: sum
    description: "total GP revenue from an organization that activated a GP integration"
    filters: [has_gp_integration_activated: "yes"]
    sql: ${revenue_usd} ;;
    group_label: "Revenue Metrics"
    value_format_name: currency_value_format
  }

  measure: perc_gp_integration_revenue {
    type: number
    description: "% of total GP related revenue from the organizations that activated a GP integration"
    sql: iff(${total_gp_integration_revenue}>0,${total_gp_integration_revenue}/${total_gp_revenue},NULL) ;;
    group_label: "Revenue Metrics"
    value_format_name: percent_1
  }

  measure: total_gp_gmv {
    type: sum
    description: "total gp related gmv of the month for the organization"
    sql: ${gmv_usd} ;;
    group_label: "GMV Metrics"
    value_format_name: currency_value_format
  }

  measure: total_gp_integration_gmv {
    type: sum
    description: "total gp related gmv from an organization that activated a GP integration"
    filters: [has_gp_integration_activated: "yes"]
    sql: ${gmv_usd} ;;
    group_label: "GMV Metrics"
    value_format_name: currency_value_format
  }

  measure: perc_gp_integration_gmv {
    type: number
    description: "% of total GP GMV from the organizations that activated a GP integration"
    sql: iff(${total_gp_gmv}>0, ${total_gp_integration_gmv}/${total_gp_gmv},NULL) ;;
    group_label: "GMV Metrics"
    value_format_name: percent_1
  }

  measure: count_organization {
    type: count_distinct
    description: "distinct number of organizations"
    sql: ${organization_id} ;;
  }

  measure: gp_integration_gmv_per_org {
    type: number
    description: "GP GMV per organization from the organizations that activated a GP integration"
    sql: iff(${count_organization}>0,${total_gp_integration_gmv}/${count_organization},NULL) ;;
    group_label: "GMV Metrics"
    value_format_name: currency_value_format
  }

  measure: gp_integration_revenue_per_org {
    type: number
    description: "GP revenue per organization from the organizations that activated a GP integration"
    sql: iff(${count_organization}>0,${total_gp_integration_revenue}/${count_organization},NULL) ;;
    group_label: "Revenue Metrics"
    value_format_name: currency_value_format
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
