connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/base/dim_eor_contracts.view.lkml"
include: "../views/dbt_eor/refined/+dim_eor_contracts.view.lkml"
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_revops/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_sales/base/*.view.lkml"
include: "../views/dbt_sales/refined/*.view.lkml"
include: "../views/dbt_product/fact_admin_tags.view.lkml"
include: "../views/dbt_marketing/*/*.view.lkml"
include: "../views/dbt_contracts/base/dim_contracts.view.lkml"
include: "../views/dbt_contracts/refined/+dim_contracts.view.lkml"


##############
#---ACCESS---#
##############

access_grant: can_access_crediting_data {
  user_attribute: can_access_crediting_data
  allowed_values: ["yes"]
}

################
#---EXPLORES---#
################

explore: fact_organization_activity {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${fact_organization_activity.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

  join: legal_entity {
    from:  dim_legal_entity
    type: left_outer
    relationship: one_to_many
    sql_on: ${legal_entity.organization_id} = ${fact_organization_activity.organization_id}
      and ${legal_entity.created_at_month} <= ${fact_organization_activity.activity_month};;
  }

  join: fact_admin_tags {
    view_label: "Admin Tags"
    from: fact_admin_tags
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_organization_activity.organization_id} = ${fact_admin_tags.organization_id} ;;

  }

}

explore: revops_comission_calculation {}


# explore: base_sales_reporting {
#   required_access_grants: [can_access_crediting_data]
#   join: saas_fees_details {
#     from: fact_saas_fees
#     type: left_outer
#     relationship: many_to_one
#     sql_on: ${base_sales_reporting.team_id} = ${saas_fees_details.team_id} ;;
#   }
# }


explore: fact_quotas_attainment {
  required_access_grants: [can_access_crediting_data]
}

# explore: dim_crediting_multipliers {
#   required_access_grants: [can_access_crediting_data]
# }

explore: dim_sales_quotas {
  required_access_grants: [can_access_crediting_data]
}


###############################
## - Dev Ops KPI Data Pack - ##
## - Leads                 - ##
###############################


###############################
## - Dev Ops KPI Data Pack - ##
## - Revenue               - ##
###############################

explore: RevOps_DP_rev {
  view_name: revenues
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: organization {
    from: dim_organization
    relationship: many_to_one
    sql_on: ${organization.id} = ${revenues.organization_id} ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: org_country {
    from:  dim_country
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.account_owner_id} = ${account_owner.user_id} ;;
  }
  join: eor_revenue_details {
    from: fact_eor_revenues
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_revenue_details.invoice_id} ;;
    sql_where: ${revenue_stream.revenue_stream_id} = 9 ;;
  }

  join: eor_benefit_revenue_details {
    from: fact_eor_benefit_revenues_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_benefit_revenue_details.invoice_id} ;;
    sql_where: ${revenue_stream.revenue_stream_id} = 10 ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [dim_eor_contracts.health_plan_enrolled_at_month, dim_eor_contracts.health_insurance_plan_status, dim_eor_contracts.end_month]
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_benefit_revenue_details.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }

  join: contracts {
    from: dim_contracts
    fields: [contracts.status, contracts.is_active_now, contracts.contract_type, contracts.contract_type_group]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${contracts.contract_id} ;;
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.team_id} = ${saas_fees_details.team_id} ;;
  }

}





###################
#---ORDER FORMS---#
###################

explore: order_form_line_items {
  from: rpt_order_form_line_items
  view_label: "» Order Form Line Items"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_opportunities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
}

explore: order_form_line_items_monthly {
  from: rpt_order_form_line_items_monthly
  view_label: "» Order Form Line Items Monthly"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_opportunities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items_monthly.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
}

explore: order_form_revenue_comparison_monthly {
  from: rpt_order_form_revenue_comparison_monthly
  view_label: "» Order Form Revenue Comparison Monthly"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_revenue_comparison_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }
}




# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
