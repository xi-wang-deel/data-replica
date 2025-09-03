include: "../base/fact_connectivity_org_monthly_activity.view.lkml"
view: +fact_connectivity_org_monthly_activity {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-17
## Updated date: 2025-09-02
## Description:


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
      activity_month_raw,
      organization_id,
      product_name,
      product_category,
      product_segment,
      number_of_products_used,
      has_active_api_usage,
      has_active_deel_integration,
      has_active_partner_integration
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: has_adopted_calendar {
     type: yesno
     sql: contains(${product_category},'calendar') ;;
     group_label: "product category flags"
     description: "yes if organization has adopted calendar as product category"
 }

  dimension: has_adopted_ats {
    type: yesno
    sql: contains(${product_category},'ats') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted ats as product category"
  }

  dimension: has_adopted_company_communications {
    type: yesno
    sql: contains(${product_category},'company communications') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted company communications as product category"
  }

  dimension: has_adopted_accounting {
    type: yesno
    sql: contains(${product_category},'accounting') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted accounting as product category"
  }

  dimension: has_adopted_sso {
    type: yesno
    sql: contains(${product_category},'sso') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted sso as product category, regardless of deel / partner built"
  }

  dimension: has_adopted_hris {
    type: yesno
    sql: contains(${product_category},'hris') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted hris as product category"
  }

  dimension: has_adopted_expense_management {
    type: yesno
    sql: contains(${product_category},'expense management') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted expense management as product category, regardless of deel / partner built."
  }

  dimension: has_adopted_equity {
    type: yesno
    sql: contains(${product_category},'equity') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted equity as product category, regardless of deel / partner built."
  }

  # # # # # # # # # # # # # # # partner-built specific categories # # # # # # # # # # # # # # #

  dimension: has_adopted_analytics {
    type: yesno
    sql: contains(${product_category},'analytics') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted analytics as product category"
  }

  dimension: has_adopted_internal {
    type: yesno
    sql: contains(${product_category},'internal') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted internal as product category"
  }

  dimension: has_adopted_learning_management {
    type: yesno
    sql: contains(${product_category},'learning_management') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted learning management as product category"
  }

  dimension: has_adopted_aggregator {
    type: yesno
    sql: contains(${product_category},'aggregator') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted aggregator as product category"
  }

  dimension: has_adopted_time_tracking {
    type: yesno
    sql: contains(${product_category},'time_tracking') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted time tracking as product category"
  }

  dimension: has_adopted_unknown_category {
    type: yesno
    sql: contains(${product_category},'unknown') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted unknown as product category"
  }


  # # # # # # # # # # # # # # # api categories # # # # # # # # # # # # # # #

  dimension: has_adopted_api {
    type: yesno
    sql: contains(${product_category},'api') ;;
    group_label: "product category flags"
    description: "yes if organization has adopted api as product category"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count unique organizations."
  }

  measure: count_organizations_adopted_connectivity {
    type: count_distinct
    filters: [has_active_connectivity_usage: "yes"]
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count unique organizations with connectivity product usage."
  }

  measure: count_organizations_adopted_deel_built_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_active_deel_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations adopted with deel built integrations"
  }

  measure: count_organizations_adopted_partner_built_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_active_partner_integration: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations adopted with partner built integrations"
  }

  measure: count_organizations_adopted_api_integrations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_active_api_usage: "yes"]
    drill_fields: [detail*]
    description: "Count unique organizations adopted with api"
  }

  measure: count_calendar_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_calendar: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted calendar as product category."
  }

  measure: count_ats_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_ats: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted ats as product category."
  }

  measure: count_company_communications_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_company_communications: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted company communications as product category."
  }

  measure: count_accounting_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_accounting: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted accounting as product category."
  }

  measure: count_sso_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_sso: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted sso as product category,regardless of deel / partner built."
  }

  measure: count_hris_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_hris: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted hris as product category."
  }

  measure: count_expense_management_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_expense_management: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted expense management as product category, regardless of deel / partner built."
  }

  measure: count_equity_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_equity: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted equity as product category, regardless of deel / partner built."
  }

  measure: count_api_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_api: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted api as product category."
  }

# # # # # # # # # # # # # # # partner-built specific categories # # # # # # # # # # # # # # #
  measure: count_analytics_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_analytics: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted analytics as product category."
  }

  measure: count_internal_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_internal: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted internal as product category."
  }

  measure: count_learning_management_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_learning_management: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted learning management as product category."
  }

  measure: count_aggregator_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_aggregator: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted aggregator as product category."
  }

  measure: count_time_tracking_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_time_tracking: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted time_tracking as product category."
  }

  measure: count_unknown_category_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_adopted_unknown_category: "yes"]
    drill_fields: [detail*]
    group_label: "product category organization count"
    description: "Count organizations that have adopted unknown as product category."
  }
  # # # # # # # # # # # # # # # Accounting Integrations categories # # # # # # # # # # # # # # #

  measure: count_new_orgs {
    type: count_distinct
    group_label: "Activation Timing"
    description: "count number of organizations where organizations have the first invoice due date within the current month"
    sql: ${organization_id};;
    filters: [is_new_client_this_month: "yes"]    
    drill_fields: [detail*]
  }

  measure: count_orgs_activated_acc_integration {
    type: count_distinct
    group_label: "Activation Timing"
    description: "count number of organizations where organizations have the first invoice due date within the current month"
    sql: ${organization_id};;
    filters: [is_new_client_this_month: "yes", has_ever_activated_accounting_integration: "yes"]    
    drill_fields: [detail*]
  }

  measure: perc_new_orgs_activated_acc_integration {
    type: number
    group_label: "Activation Timing"
    description: "percentage of new organizations that activated an accounting integration within the current month"
    sql:  iff(${count_new_orgs} > 0, ${count_orgs_activated_acc_integration}/${count_new_orgs}, NULL);;
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  # # # # # # # # # # # # # # # Revenue specific categories # # # # # # # # # # # # # # #

  measure: total_revenue_usd {
    type: sum
    sql: ${revenue_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    group_label: "Revenue Metrics"
    description: "Sum revenue in usd"
  }

  measure: connectivity_revenue {
    type: sum
    sql: ${revenue_usd} ;;
    drill_fields: [detail*]
    filters: [has_active_connectivity_usage: "yes"]
    value_format_name: currency_value_format
    group_label: "Revenue Metrics"
    description: "Sum revenue in usd for organizations with connectivity usage"
  }

  measure: api_revenue {
    type: sum
    sql: ${revenue_usd} ;;
    drill_fields: [detail*]
    filters: [has_active_api_usage: "yes"]
    value_format_name: currency_value_format
    group_label: "Revenue Metrics"
    description: "Sum revenue in usd for organizations with api usage usage"
  }

  measure: deel_integration_revenue {
    type: sum
    sql: ${revenue_usd} ;;
    drill_fields: [detail*]
    filters: [has_active_deel_integration: "yes"]
    value_format_name: currency_value_format
    group_label: "Revenue Metrics"
    description: "Sum revenue in usd for organization with deel built integrations usage"
  }

  measure: partner_built_integration_revenue {
    type: sum
    sql: ${revenue_usd} ;;
    drill_fields: [detail*]
    filters: [has_active_partner_integration: "yes"]
    value_format_name: currency_value_format
    group_label: "Revenue Metrics"
    description: "Sum revenue in usd for organization with partner built integrations usage"
  }

  measure: perc_revenue_adopted_connectivity {
    type: number
    sql: ${connectivity_revenue}/NULLIF(${total_revenue_usd},0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    group_label: "Revenue Metrics"
    description: "Percentage revenue in usd for organizations with connectivity usage"
  }

  measure: perc_revenue_adopted_api {
    type: number
    sql: ${api_revenue}/NULLIF(${total_revenue_usd},0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    group_label: "Revenue Metrics"
    description: "Percentage revenue in usd for organizations with api usage"
  }

  measure: perc_revenue_adopted_deel_intg {
    type: number
    sql: ${deel_integration_revenue}/NULLIF(${total_revenue_usd},0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    group_label: "Revenue Metrics"
    description: "Percentage revenue in usd for organizations with deel integrations usage"
  }

  measure: total_gmv_usd {
    type: sum
    sql: ${gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    group_label: "GMV Metrics"
    description: "Sum gmv in usd"
  }

  measure: connectivity_gmv_usd {
    type: sum
    sql: ${gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    filters: [has_active_connectivity_usage: "yes"]
    group_label: "GMV Metrics"
    description: "Sum gmv in usd for organization which has connectivity usage"
  }

  measure: deel_built_integrations_gmv_usd {
    type: sum
    sql: ${gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    filters: [has_active_deel_integration: "yes"]
    group_label: "GMV Metrics"
    description: "Sum gmv in usd for organization which has active integrations usage"
  }

  measure: partner_built_integrations_gmv_usd {
    type: sum
    sql: ${gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    filters: [has_active_partner_integration: "yes"]
    group_label: "GMV Metrics"
    description: "Sum gmv in usd for organization which has active partner integrations usage"
  }

  measure: total_api_gmv_usd {
    type: sum
    sql: ${api_gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    group_label: "GMV Metrics"
    description: "Sum gmv handled by api in usd"
  }

  measure: perc_api_gmv {
    type: number
    sql: ${total_api_gmv_usd}/NULLIF(${total_gmv_usd},0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    group_label: "GMV Metrics"
    description: "Percentage gmv is handled by api"
  }

  measure: perc_deel_built_integrations_gmv {
    type: number
    sql: ${deel_built_integrations_gmv_usd}/NULLIF(${total_gmv_usd},0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    group_label: "GMV Metrics"
    description: "Percentage gmv is from org that has deel built integrations"
  }

  measure: total_gp_integration_gmv_usd {
    type: sum
    sql: ${gp_integration_gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    group_label: "GMV Metrics"
    description: "Sum gmv of gp integrations in usd"
  }

  measure: total_connectivity_handled_gmv_usd {
    type: number
    sql: ${total_gp_integration_gmv_usd} + ${total_api_gmv_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
    group_label: "GMV Metrics"
    description: "Connectivity GMV in usd - sum of GMV handled by API and the GMV handled by GP integrations"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
