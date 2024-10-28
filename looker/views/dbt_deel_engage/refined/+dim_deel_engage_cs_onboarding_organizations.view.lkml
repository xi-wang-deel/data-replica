include: "/looker/views/dbt_deel_engage/base/dim_deel_engage_cs_onboarding_organizations.view.lkml"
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

dimension: ordered_onboarding_step {
  type: string
  sql: CASE WHEN ${TABLE}.onboarding_step = 'organization_created' THEN '1. organization_created'
            WHEN ${TABLE}.onboarding_step = 'sf_onboarded' THEN '2. sf_onboarded'
            WHEN ${TABLE}.onboarding_step = 'project_created_in_gs' THEN '3. project_created_in_gs'
            WHEN ${TABLE}.onboarding_step = 'engage_enabled' THEN '4. engage_enabled'
            WHEN ${TABLE}.onboarding_step = 'kick_off_call' THEN '5. kick_off_call'
            WHEN ${TABLE}.onboarding_step = 'module_closed' THEN '6. modules_closed'
            WHEN ${TABLE}.onboarding_step = 'success_handoff' THEN '7. success_handoff'
            WHEN ${TABLE}.onboarding_step = 'onboarding_completed' THEN '8. onboarding_completed' ELSE NULL END;;
  description: "Onboarding steps in correct funnel order"
}


#################
#--- MEASURES ---#
#################

measure: avg_days_spent_in_step {
  type: average
  value_format_name: decimal_1
  sql: ${TABLE}.days_spent_in_step ;;
  description: "The average number of days spent in an onboarding step"
}

measure: count_of_orgs_in_onboarding_funnel {
  type: count_distinct
  sql: ${TABLE}.organization_id ;;
  description: "The distinct number of organizations going through the onboarding funnel"
}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
  }
