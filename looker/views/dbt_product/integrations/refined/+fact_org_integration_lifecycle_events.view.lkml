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

  measure: count_active_organization {
    type: count_distinct
    filters: [is_active: "yes"]
    description: "count unique active organizations"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_organization_with_first_integration_activity {
    group_label: "lifecycle metrics"
    type: count_distinct
    filters: [lifecycle_status: "new"]
    description: "count unique organizations with first integration activities"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_organization_retained_integration_activity {
    group_label: "lifecycle metrics"
    type: count_distinct
    filters: [lifecycle_status: "retained"]
    description: "count unique organizations retained their integration activities"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_organization_reactivated_integration {
    group_label: "lifecycle metrics"
    type: count_distinct
    filters: [lifecycle_status: "reactivation"]
    description: "count unique organizations reactivated with integrations"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_organization_with_churn_integration {
    group_label: "lifecycle metrics"
    type: count_distinct
    filters: [lifecycle_status: "churn"]
    description: "count unique organizations with churn integration activities"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_organization_with_inactivity {
    group_label: "lifecycle metrics"
    type: count_distinct
    filters: [lifecycle_status: "inactivity"]
    description: "count unique organizations with inactive integrations"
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
