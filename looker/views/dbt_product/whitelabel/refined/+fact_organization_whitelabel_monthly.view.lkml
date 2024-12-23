include:  "/looker/views/dbt_product/whitelabel/base/fact_organization_whitelabel_monthly.view.lkml"
view: +fact_organization_whitelabel_monthly {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-12-16
## Updated date: 2024-12-16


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
dimension: is_active_in_current_month {
  type: yesno
  sql: ${last_active_month} >= ${reporting_month};;
  description: "if current reporting month is white label active for the organization"
}

dimension: has_disabled_whitelabel {
  type: yesno
  sql: ${TABLE}.whitelabel_disabled_at is not null;;
  description: "yes if organization has disabled whitelabel"
}

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct number oforganizations"
  }

  measure: count_active_whitelabel_organizations {
    type: count_distinct
    filters: [is_active_in_current_month: "yes"]
    sql: ${organization_id} ;;
    description: "Count distinct number of active white label organizations"
  }

  measure: count_disabled_whitelabel_organizations {
    type: count_distinct
    filters: [has_disabled_whitelabel: "yes"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations that had disabled white label historically"
  }



#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
