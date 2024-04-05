view: fact_org_integration_lifecycle_events {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_integrations.fact_org_integration_lifecycle_events
   -- if prod -- analytics.dbt_deel_integrations.fact_org_integration_lifecycle_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/27/24;;
## Updated date:03/27/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{
#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: activity_month {
    type: date_month
    sql: ${TABLE}.activity_month ;;
    description: "The month of activity."

  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Flag whether the organization was active."
  }

  dimension: lifecycle_status {
    type: string
    sql: ${TABLE}.lifecycle_status ;;
    description: "Lifecycle Status includes new, retention, churn, reactivation and inactive.
    New refers to Organizations newly onboarded or adopting an integration for the first time;
    Retention refers to Organizations active in the previous month and still active in the current month;
    Churn refers to Organizations active in the previous month but inactive in the current month. They can churn multiple times;
    Reactivation refers to Organizations previously churned but have started using again;
    Inactive refers to Organizations that have churned and are no longer active, including cases where integrations such as accounting or hris have been inactive for several months without being deleted."
  }

  dimension: first_active_month {
    type: date_month
    sql: ${TABLE}.first_active_month ;;
    description: "The first month of activity."
  }

  dimension: last_active_month {
    type: date_month
    sql: ${TABLE}.last_active_month ;;
    description: "The last month of activity."
  }

  dimension: activity_details {
    type: string
    sql: ${TABLE}.activity_details ;;
    description: "Activity details on integrations, such as integration id, name, category, and activity status, in array."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
  }

#}

}
