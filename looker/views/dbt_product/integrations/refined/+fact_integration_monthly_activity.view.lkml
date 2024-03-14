include: "/looker/views/dbt_product/integrations/base/fact_integration_monthly_activity.view.lkml"
view: +fact_integration_monthly_activity {

##################
#---VIEW ADMIN---#
##################

## Owner:'MARCO_MONG' ;;
## Created date:03/14/24;;
## Updated date:03/14/24;;
## Description:'';;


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
      integration_id,
      organization_id,
      integration_name,
      integration_category,
      integration_built_by,
      is_active,
      activity_month,
      first_active_month,
      last_active_month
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
  measure: count_unique_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    drill_fields: [detail*]
  }

  measure: count_unique_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
