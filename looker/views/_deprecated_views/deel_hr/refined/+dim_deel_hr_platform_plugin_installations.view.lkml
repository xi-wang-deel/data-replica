include: "/looker/views/_deprecated_views/deel_hr/base/dim_deel_hr_platform_plugin_installations.view.lkml"

view: +dim_deel_hr_platform_plugin_installations {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:05/21/25;;
## Updated date:05/21/25;;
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
  # measure: count_installed_plugins {
  #   type: count_distinct
  #   sql: ${unique_key} ;;
  #   filters: [is_installed: "Yes"]
  #   description: "Total number of installed platform plugins"
  # }

  # measure: count_organizations_with_installed_platform_plugins {
  #   type: count_distinct
  #   sql: ${organization_id} ;;
  #   filters: [is_installed: "Yes"]
  #   description: "Total number of orgs with at least 1 platform Slack plugin installed"
  # }

  # measure: count_organizations_with_active_deel_platform_plugins {
  #   type: count_distinct
  #   sql: ${organization_id} ;;
  #   filters: [app_status: "ACTIVE"]
  #   description: "Total number of orgs with platform plugin App with active status"
  # }

  # measure: count_organizations_with_enabled_platform_plugins {
  #   type: count_distinct
  #   sql: ${organization_id} ;;
  #   filters: [is_enabled: "Yes"]
  #   description: "Total number of orgs with platform plugin Deel App enabled in Admin"
  # }
#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
