include: "../base/fact_deel_hr_analytics_dashboards.view.lkml"

view: +fact_deel_hr_analytics_dashboards {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:10/06/25;;
## Updated date:10/06/25;;
## Description:'Refined View for Analytics 2.0 Dashboards.';;

#}


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [profile_id,organization_id]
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

  measure: count_dashboards {
    type: count_distinct
    sql: ${dashboard_id} ;;
    drill_fields: [detail*]
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of the organizations."
  }

  measure: count_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of the profiles that created at least 1 dashboard."
  }

  measure: sum_dashboard_views {
    type: sum
    sql: ${total_views} ;;
    drill_fields: [detail*]
    description: "Total number of times the dashboard was viewed in the last 365 days."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
