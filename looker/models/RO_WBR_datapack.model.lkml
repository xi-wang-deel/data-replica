connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_revops/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

week_start_day: sunday

################
#---EXPLORES---#
################


explore: paid_performance_weekly {
  view_name: paid_performance
}

explore: leads_inbound_weekly {
  view_name: inbound_leads
  join: lead_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${inbound_leads.country} = ${lead_country.alpha_2} ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.lead_owner} = ${lead_owner.user_id} ;;
  }
}

explore: organization_summary {
  view_name: fact_organization_activity
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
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
}


explore: salesforce {
  view_name: salesforce_model

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.lead_owner_id} = ${lead_owner.user_id} ;;
  }

  join: opportunity_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: shared_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.shared_owner_id} = ${shared_owner.user_id} ;;
  }

  join: partnership_manager {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.partner_ref_code} = ${partnership_manager.partner_ref_code} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.account_id} = ${organization.account_id} ;;
  }

  join: organization_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

  join: organization_activity {
    from: fact_organization_activity
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.deel_organization_id} = ${organization_activity.organization_id} ;;
  }
}


explore: revenue {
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
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: eor_revenue_details {
    from: fact_eor_revenues
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_revenue_details.invoice_id} AND ${revenue_stream.revenue_stream_id} = 9;;
  }

  join: eor_grid_revenue_details {
    from: fact_eor_revenue_grid
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_grid_revenue_details.invoice_id} and ${revenue_stream.revenue_stream_id} = 10 ;;
  }

  join: eor_contracts {
    from: fact_eor_contracts
    fields: [eor_contracts.health_plan_enrolled_month, eor_contracts.health_insurance_plan_status, eor_contracts.end_month]
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_grid_revenue_details.contract_id} = ${eor_contracts.contract_id} ;;
  }

  join: contracts {
    from: fact_contracts
    fields: [contracts.status, contracts.is_active_now, contracts.contract_type, contracts.contract_type_group, contracts.contract_label]
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_grid_revenue_details.contract_id} = ${contracts.contract_id} ;;
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.team_id} = ${saas_fees_details.team_id} ;;
  }
}
