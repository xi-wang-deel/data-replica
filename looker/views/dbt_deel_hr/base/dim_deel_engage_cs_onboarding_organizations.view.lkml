view: dim_deel_engage_cs_onboarding_organizations {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_engage.dim_deel_engage_cs_onboarding_organizations
   -- if prod -- analytics.dbt_deel_engage.dim_deel_engage_cs_onboarding_organizations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:07/31/24;;
## Updated date:07/31/24;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

  set: details {
    fields: [
      organization_id,
      organization_created_step_date,
      sf_onboarding_date,
      project_created_in_gs_date,
      kick_off_call_date,
      engage_enabled_date,
      onboarding_completed_date,
      module_closed_date
    ]
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    primary_key: yes
    description: "unique key"
  }

  dimension: organization_created_step_date {
    type: date
    sql: ${TABLE}.organization_created_step_date ;;
    description: "salesforce Onboarding"
  }

  dimension: sf_onboarding_date {
    type: date
    sql: ${TABLE}.sf_onboarding_date ;;
    description: "project created in Gainsight"
  }

  dimension: project_created_in_gs_date {
    type: date
    sql: ${TABLE}.project_created_in_gs_date ;;
    description: "account created - time when the org was created"
  }

  dimension: kick_off_call_date {
    type: date
    sql: ${TABLE}.kick_off_call_date ;;
    description: "kick off call"
  }

  dimension: engage_enabled_date {
    type: date
    sql: ${TABLE}.engage_enabled_date ;;
    description: "engage enabled"
  }

  dimension: module_closed_date {
    type: date
    sql: ${TABLE}.module_closed_date ;;
    description: "ending with each module"
  }

  dimension: onboarding_completed_date {
    type: date
    sql: ${TABLE}.onboarding_completed_date ;;
    description: "onboarding completed"
  }

  dimension: days_to_sf_onboarding {
    type: number
    sql: ${TABLE}.days_to_sf_onboarding ;;
    description: "The number of days between the organization creation date and the Salesforce onboarding project creation date"
  }

  dimension: days_to_project_created_in_gs {
    type: number
    sql: ${TABLE}.days_to_project_created_in_gs ;;
    description: "The number of days between the Salesforce onboarding project creation date and the project creation date in Gainsight"
  }

  dimension: days_to_kick_off_call {
    type: number
    sql: ${TABLE}.days_to_kick_off_call ;;
    description: "The number of days between the Gainsight project creation date and the kickoff call date"
  }

  dimension: days_to_engage_enabled {
    type: number
    sql: ${TABLE}.days_to_engage_enabled ;;
    description: "The number of days between the kickoff call date and the earliest date any Engage feature was enabled"
  }

  dimension: days_to_module_closed {
    type: number
    sql: ${TABLE}.days_to_module_closed ;;
    description: "The number of days between the Engage features enabled date and the module closed date"
  }

  dimension: days_to_onboarding_completed {
    type: number
    sql: ${TABLE}.days_to_onboarding_completed ;;
    description: "The number of days between the module closed date and the onboarding completed date"
  }

  dimension: days_spent_in_onboarding {
    type: number
    sql: ${TABLE}.days_spent_in_onboarding ;;
    description: "The number of days between the organization created date and the onboarding complete date"
  }

##################
#--- MEASURES ---#
##################

  measure: count {
    description: "Count of organizations"
    type: count
    drill_fields: [details*]
  }

#}

}
