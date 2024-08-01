include: "/looker/views/dbt_deel_hr/base/dim_deel_engage_cs_onboarding_organizations.view.lkml"
view: +dim_deel_engage_cs_onboarding_organizations {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:31/07/24;;
## Updated date:31/07/24;;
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

measure: avg_days_to_onboarding_completed {
  type: average
  sql: ${TABLE}.days_to_onboarding_completed ;;
  drill_fields: [detail*]
  description: "The average number of days between the module closed date and the onboarding completed date"
}

measure: avg_days_to_module_closed {
  type: average
  sql: ${TABLE}.days_to_module_closed ;;
  drill_fields: [detail*]
  description: "The average number of days between the Engage features enabled date and the module closed date"
}

measure: avg_days_spent_in_onboarding {
  type: number
  sql: ${TABLE}.days_spent_in_onboarding ;;
  drill_fields: [detail*]
  description: "The average number of days between the organization created date and the onboarding complete date"
}

measure: avg_days_to_engage_enabled {
  type: number
  sql: ${TABLE}.days_to_engage_enabled ;;
  drill_fields: [detail*]
  description: "The average number of days between the kickoff call date and the earliest date any Engage feature was enabled"
}

measure: avg_days_to_project_created_in_gs {
  type: number
  sql: ${TABLE}.days_to_project_created_in_gs ;;
  drill_fields: [detail*]
  description: "The average number of days between the Salesforce onboarding project creation date and the project creation date in Gainsight"
}

measure: avg_days_to_sf_onboarding {
  type: number
  sql: ${TABLE}.days_to_sf_onboarding ;;
  drill_fields: [detail*]
  description: "The average number of days between the organization creation date and the Salesforce onboarding project creation date"
}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
  }
