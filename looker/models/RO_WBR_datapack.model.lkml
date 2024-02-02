connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_eor/base/dim_eor_contracts.view.lkml"
include: "../views/dbt_eor/refined/+dim_eor_contracts.view.lkml"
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

explore: sales_team_sf_change_tracker {}

explore: api_tracking {
  sql_always_where: ${unique_record_id} is not null ;;
}

explore: leads_inbound_weekly {
  view_name: inbound_leads
  join: lead_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${inbound_leads.country_code} = ${lead_country.alpha_2} ;;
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
    sql_on: ${inbound_leads.owner_id} = ${lead_owner.user_id} ;;
  }
}

explore: organization_summary {
  view_name: org_activity_extend
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${org_activity_extend.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user_extend
    type: full_outer
    relationship: many_to_one
    sql_on: ${org_activity_extend.account_owner_id} = ${account_owner.user_id} ;;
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
  join: parameters_revops {view_label: "Parameters"}   ## RevOps parameter file hidden from this explore
}


explore: salesforce {
  view_name: salesforce_model_extend

  join: lead_owner {
    from: dim_salesforce_user_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model_extend.lead_owner_id} = ${lead_owner.user_id} ;;
  }

  join: opportunity_owner {
    from: dim_salesforce_user_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model_extend.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model_extend.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: shared_owner {
    from: dim_salesforce_user_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model_extend.shared_owner_id} = ${shared_owner.user_id} ;;
  }

  join: partnership_manager {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model_extend.partner_ref_code} = ${partnership_manager.partner_ref_code} ;;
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
    sql_on: ${salesforce_model_extend.account_id} = ${organization.account_id} ;;
  }

  join: organization_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

  join: organization_activity {
    from: org_activity_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model_extend.deel_organization_id} = ${organization_activity.organization_id} ;;
  }
  join: parameters_revops {view_label: "Parameters"}   ## RevOps parameter file hidden from this explore
}


explore: revenue {
  view_name: fact_revenue_ro_extend
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${fact_revenue_ro_extend.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: organization {
    from: dim_organization
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_revenue_ro_extend.organization_id} ;;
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
    from: dim_salesforce_user_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_revenue_ro_extend.account_owner_id} = ${account_owner.user_id} ;;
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
    sql_on: ${fact_revenue_ro_extend.invoice_id} = ${eor_revenue_details.invoice_id} AND ${revenue_stream.revenue_stream_id} = 9;;
  }

  join: eor_benefit_revenue_details {
    from: fact_eor_benefit_revenues_extend
    type: full_outer
    relationship: many_to_one
    sql_on: ${fact_revenue_ro_extend.invoice_id} = ${eor_benefit_revenue_details.invoice_id} and ${revenue_stream.revenue_stream_id} = 10 ;;
  }

  join: eor_contracts {
    from: fact_eor_contracts
    fields: [eor_contracts.health_plan_enrolled_month, eor_contracts.health_insurance_plan_status, eor_contracts.end_month]
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_benefit_revenue_details.contract_id} = ${eor_contracts.contract_id} ;;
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
    sql_on: ${eor_benefit_revenue_details.contract_id} = ${contracts.contract_id} ;;
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_revenue_ro_extend.team_id} = ${saas_fees_details.team_id} ;;
  }
  join: parameters_revops {view_label: "Parameters"}   ## RevOps parameter file hidden from this explore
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
