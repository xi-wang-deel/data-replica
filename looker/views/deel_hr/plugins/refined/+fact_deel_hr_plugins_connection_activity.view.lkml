include: "../base/fact_deel_hr_plugins_connection_activity.view.lkml"

view: +fact_deel_hr_plugins_connection_activity {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:12/06/25;;
## Updated date:12/06/25;;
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
    description: "Count of Organizations"
  }

  measure: count_organizations_with_legacy_plugins_enabled {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [billing_plugins_enabled:"yes",plugin_type: "legacy_plugin"]
    description: "Count of Organizations with Legacy Plugins enabled"
  }

  measure: count_organizations_with_platform_plugins_enabled {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [billing_plugins_enabled:"yes",plugin_type: "platform_plugin"]
    description: "Count of Organizations with Platform Plugins enabled"
  }

  measure: count_active_plugin_apps {
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_app_active:"yes"]
    description: "Count of active Plugin Apps"
  }
#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
