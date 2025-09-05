include: "../base/fact_deel_engage_user_activity_daily.view.lkml"

view: +fact_deel_engage_user_activity_daily {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:21/08/25;;
## Updated date:21/08/25;;
## Description:'';;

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
    fields: [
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

  measure: active_user_orgs_dates_engage {
    label: "# Active User Organizations x Dates"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "The number of unique orgs of active users on a given day. If used across multiple dates the same user can be counted multiple times"
  }

  measure: active_user_dates_engage {
    label: "# Active Users x Dates"
    type: count_distinct
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "The number of unique active users on a given day. If used across multiple dates the same user can be counted multiple times"
  }

  measure: sum_number_of_actions {
    label: "Total User Actions"
    type: sum
    sql: ${TABLE}.count_number_actions ;;
    description: "The sum of actions on a given day"
  }

  measure: sum_number_of_actions {
    label: "Total User Actions"
    type: sum
    sql: ${TABLE}.count_number_actions ;;
    description: "The sum of actions on a given day"
  }

}
