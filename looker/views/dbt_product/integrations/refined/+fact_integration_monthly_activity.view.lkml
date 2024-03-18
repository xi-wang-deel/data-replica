include: "/looker/views/dbt_product/integrations/base/fact_integration_monthly_activity.view.lkml"
view: +fact_integration_monthly_activity {

##################
#---VIEW ADMIN---#
##################

## Owner:'MARCO_MONG' ;;
## Created date:03/14/24;;
## Updated date:03/14/24;;
## Description:'';;


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      integration_id,
      organization_id,
      integration_name,
      integration_category,
      integration_built_by,
      is_active,
      activity_month_date,
      first_active_month_date,
      last_active_month_date
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_deel_built_integration {
    type: yesno
    sql: ${TABLE}.integration_built_by = 'deel' ;;
    description: "Flag whether the integration is built by deel."
  }

  dimension: is_partner_built_integration {
    type: yesno
    sql: ${TABLE}.integration_built_by = 'partner' ;;
    description: "Flag whether the integration is built by partner."
  }

  dimension: is_integration_deleted {
    type: yesno
    sql: iff(${TABLE}.deleted_month is null, true, false) ;;
    description: "Flag the integration ends up deleted"
  }

  dimension: has_active_contract {
    type: yesno
    sql: ${fact_organization_activity.h_total_contracts_active} > 0 ;;
    description: "yes if organization has active contracts for the month"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    drill_fields: [detail*]
    description: "Count unique integrations."
  }

  measure: count_active_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_active: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations."
  }

  measure: count_active_deel_built_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations that is deel built."
  }

  measure: count_active_partner_built_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations that is partner built."
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count unique organizations."
  }

  measure: count_organizations_with_active_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations with active integrations."
  }

  measure: count_organizations_with_active_deel_built_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built integrations."
  }

  measure: count_organizations_with_active_partner_built_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built integrations."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
