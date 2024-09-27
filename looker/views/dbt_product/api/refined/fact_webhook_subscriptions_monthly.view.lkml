include:  "/looker/views/dbt_product/api/base/fact_webhook_subscriptions_monthly.view.lkml"
view: +fact_webhook_subscriptions_monthly {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-04-26
## Updated date: 2024-09-27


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
  measure: count_active_webhook_subscriptions {
    type: count_distinct
    sql: ${webhook_id} ;;
    description: "Count distinct number of active webhook subscriptions"
  }

  measure: count_distinct_organization {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct number of organization with active webhook subscriptions"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
