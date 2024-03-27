include: "/looker/views/dbt_product/integrations/base/fact_org_integration_lifecycle_events.view.lkml"
view: +fact_org_integration_lifecycle_events {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-27
## Updated date: 2024-03-27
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
  set: detail {
    fields: [activity_month,
      organization_id,
      is_active,
      lifecycle_status,
      first_active_month,
      last_active_month,
      activity_details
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
  measure: count_organization {
    type: count_distinct
    description: "count unique organizations"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
