include: "../base/fact_integration_monthly_activity.view.lkml"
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
      integration_managed_by,
      build_method,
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
    sql: ${TABLE}.deleted_month is not null ;;
    description: "Flag the integration ends up deleted"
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
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations that is deel built."
  }

  measure: count_active_partner_built_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations that is partner built."
  }

  measure: count_hris_integrations_syncing_both {
    type: count_distinct
    group_label: "HRIS Integrations"
    sql: ${integration_id} ;;
    filters: [is_hris_gp_synced: "yes", is_hris_non_gp_synced: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations that sync gp and non-gp resources."
  }

  measure: count_hris_integrations_gp_sync_only {
    type: count_distinct
    group_label: "HRIS Integrations"
    sql: ${integration_id} ;;
    filters: [is_hris_gp_synced: "yes", is_hris_non_gp_synced: "no"]
    drill_fields: [detail*]
    description: "Count unique active integrations with gp syncs only."
  }

  measure: count_hris_integrations_non_gp_sync_only {
    type: count_distinct
    group_label: "HRIS Integrations"
    sql: ${integration_id} ;;
    filters: [is_hris_gp_synced: "no", is_hris_non_gp_synced: "yes"]
    drill_fields: [detail*]
    description: "Count unique active integrations with non-gp syncs only."
  }


  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count unique organizations."
  }

  measure: sum_enabled_closed_won_arr {
    type:  sum
    label: "Total Enabled ARR (Salesforce)"
    sql: ${enabled_closed_won_arr} ;;
    drill_fields: [detail*]
    description: "Total forecast ARR from deals that would not have been possible if this integration had not been available"
  }

  measure: count_organizations_with_active_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations with active integrations."
  }

  measure: count_orgs_with_active_deel_built_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built integrations."
  }

  measure: count_orgs_with_active_partner_built_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built integrations."
  }

  # deel built integrations by category

  measure: count_orgs_with_active_deel_built_accounting_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes", integration_category: "accounting"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built accounting integrations."
  }

  measure: count_orgs_with_active_deel_built_ats_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes", integration_category: "ats"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built ats integrations."
  }

  measure: count_orgs_with_active_deel_built_equity_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes", integration_category: "equity"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built equity integrations."
  }

  measure: count_orgs_with_active_deel_built_expense_management_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes", integration_category: "expense management"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built expense management integrations."
  }

  measure: count_orgs_with_active_deel_built_hris_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes", integration_category: "hris"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built hris integrations."
  }

  measure: count_orgs_with_active_deel_built_sso_integrations {
    group_label: "Deel Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_deel_built_integration: "yes", integration_category: "sso"]
    drill_fields: [detail*]
    description: "Count unique organizations with active deel-built sso integrations."
  }

  # partner built integrations by category

  measure: count_orgs_with_active_partner_built_accounting_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes", integration_category: "accounting"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built accounting integrations."
  }

  measure: count_orgs_with_active_partner_built_ats_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes", integration_category: "ats"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built ats integrations."
  }

  measure: count_orgs_with_active_partner_built_equity_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes", integration_category: "equity"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built equity integrations."
  }

  measure: count_orgs_with_active_partner_built_expense_management_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes", integration_category: "expense management"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built expense management integrations."
  }

  measure: count_orgs_with_active_partner_built_hris_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes", integration_category: "hris"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built hris integrations."
  }

  measure: count_orgs_with_active_partner_built_sso_integrations {
    group_label: "Partner Built Integrations"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_active: "yes", is_partner_built_integration: "yes", integration_category: "sso"]
    drill_fields: [detail*]
    description: "Count unique organizations with active partner-built sso integrations."
  }

  # churn & reactivation orgs

  measure: count_organizations_with_churned_accounting_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_accounting_integration_churned: "yes"]
    drill_fields: [detail*]
    group_label: "Integration Churn and Reactivation"
    description: "Count unique organizations with churned accounting integration event; an accounting churn event is flagged after 3 months of inactivity."
  }

  measure: count_churned_accounting_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_accounting_integration_churned: "yes"]
    drill_fields: [detail*]
    group_label: "Integration Churn and Reactivation"
    description: "Count churned accounting integrations; an accounting churn event is flagged after 3 months of inactivity."
  }

  measure: count_organizations_with_reactivated_accounting_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_accounting_integration_reactivated: "yes"]
    drill_fields: [detail*]
    group_label: "Integration Churn and Reactivation"
    description: "Count unique organizations with reactivated accounting integration event; a reactivate accounting churn event is flagged with activity after churn."
  }

  measure: count_churned_accounting_integrations {
    type: count_distinct
    sql: ${integration_id} ;;
    filters: [is_accounting_integration_churned: "yes"]
    drill_fields: [detail*]
    group_label: "Integration Churn and Reactivation"
    description: "Count churned accounting integrations; a reactivate accounting churn event is flagged with activity after churn."
  }

  measure: first_accounting_integration_churned_month {
    type: min
    sql: ${TABLE}.accounting_integration_churned_month ;;
    group_label: "Integration Churn and Reactivation"
    description: "First time (in month) when the accounting integration was flagged as churned."
  }

  measure: last_accounting_integration_churned_month {
    type: max
    sql: ${TABLE}.accounting_integration_churned_month ;;
    group_label: "Integration Churn and Reactivation"
    description: "Last time (in month) when the accounting integration was flagged as churned."
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
