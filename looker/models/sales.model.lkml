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
include: "../views/dbt_product/fact_admin_tags.view.lkml"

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


explore: base_sales_reporting {
  required_access_grants: [can_access_crediting_data]
  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${base_sales_reporting.team_id} = ${saas_fees_details.team_id} ;;
  }
}


explore: fact_quotas_attainment {
  required_access_grants: [can_access_crediting_data]
}

explore: dim_crediting_multipliers {
  required_access_grants: [can_access_crediting_data]
}

explore: dim_sales_quotas {
  required_access_grants: [can_access_crediting_data]
}


###############################
## - Dev Ops KPI Data Pack - ##
## - Leads                 - ##
###############################

explore: RevOp_DP_Leads_model {
  view_name: inbound_leads
  join: lead_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.country_code} = ${lead_country.alpha_2} ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
    fields: [
      partner_pricebook.account_id,
      partner_pricebook.account_name,
      partner_pricebook.account_type,
      partner_pricebook.partner_channel,
      partner_pricebook.partner_ref_code,
      partner_pricebook.partner_type,
      partner_pricebook.partnerships_manager
    ]
    sql_where: ${partner_pricebook.account_type} = 'Partner' and ${partner_pricebook.partner_ref_code} is not null
      ;;
  }

  join: opportunity_team_partnership_manager {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.account_id} = ${opportunity_team_partnership_manager.account_id} ;;
    fields: [
      opportunity_team_partnership_manager.account_id,
      opportunity_team_partnership_manager.account_name,
      opportunity_team_partnership_manager.account_type,
      opportunity_team_partnership_manager.partner_channel,
      opportunity_team_partnership_manager.partner_ref_code,
      opportunity_team_partnership_manager.partner_type,
      opportunity_team_partnership_manager.opportunity_team_partnership_manager,
      opportunity_team_partnership_manager.partnership_team_opportunity_id
    ]
    }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.owner_id} = ${lead_owner.user_id} ;;
  }

  join: salesforce_model {
    from: salesforce_model
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.id}=${salesforce_model.lead_id} ;;
  }

  join: salesforce_stage_processing_time {
    from: salesforce_stage_processing_time
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_stage_processing_time.opportunity_id} = ${salesforce_model.opportunity_id} ;;
  }

}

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

  join: salesforce_model {
    from: salesforce_model
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.account_id} = ${organization.account_id} ;;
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
    from: fact_contracts
    fields: [contracts.status, contracts.is_active_now, contracts.contract_type, contracts.contract_type_group, contracts.contract_label]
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
