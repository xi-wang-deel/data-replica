include: "/looker/views/deel_hr/compensation_management/base/fact_compensation_org_metrics.view.lkml"
view: +fact_compensation_org_metrics {

##################
#---VIEW ADMIN---#
##################

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:06/20/25;;
## Updated date:06/20/25;;
## Description: Org level metrics for compensation management feature.;;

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

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of distinct organizations"
  }

  measure: count_organizations_with_custom_currencies {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_using_custom_currencies : "Yes"]
    description: "Count of distinct organizations"
  }

  measure: sum_users {
    type: sum
    sql: ${total_users} ;;
    description: "Sum of total organization users"
  }

  measure: sum_admin_users {
    type: sum
    sql: ${total_admin_users} ;;
    description: "Sum of total organization admin users"
  }

  measure: sum_comp_cycles_created {
    type: sum
    sql: ${total_comp_cycles_created} ;;
    description: "Sum of total created compensation cycles"
  }

  measure: sum_comp_cycles_closed {
    type: sum
    sql: ${total_comp_cycles_closed} ;;
    description: "Sum of total closed compensation cycles"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
