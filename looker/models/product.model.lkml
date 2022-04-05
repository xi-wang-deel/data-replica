connection: "snowflake_analytics"

include: "../views/DBT_PRODUCT/*.view.lkml"
include: "../views/DBT/*.view.lkml"
include: "../views/DBT_INTEGRATIONS/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/DBT_INTEGRATIONS/*.view"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT_SUCCESS/*.view.lkml"
include: "../views/DBT_REVENUE/*.view.lkml"



explore: deel_premium {
  join: dim_client {
    from: dim_client
    relationship: many_to_one
    sql_on: ${deel_premium.client_profile_id} = ${dim_client.id} ;;
  }
}

explore: dim_user {
  label: "Product Users"
}

explore: dim_client {
  label: "Product Clients"
}

explore: heap_contracts_funnel {}

explore: approvals {
  join: fact_contracts {
    from: fact_contracts
    relationship: many_to_one
    sql_on: ${approvals.contract_id} = ${fact_contracts.contract_id} ;;
  }
}

explore: integrations {
  label: "Integrations"
  join: fact_organization_activity {
    type: full_outer
    sql_on: ${fact_organization_activity.organization_id} = ${integrations.organization_id}
      and ${fact_organization_activity.activity_month} = ${integrations.day_month};;
    relationship: one_to_one
  }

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
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: client_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${client_country.alpha_2} ;;
  }

  join: churn_and_retention {
    from: churn_and_retention
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention.organization_id} ;;
  }


}


explore: integrations_revenues {
  label: "Integrations Revenues"
  from: integrations
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${integrations_revenues.organization_id} = ${organization.id} ;;
  }

  join: revenues {
    from: revenues
    relationship: many_to_one
    sql_on: ${organization.id} = ${revenues.organization_id} ;;
  }

  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }
}

explore: integrations_invoices {
  label: "Integrations Invoices"
  from: derived_monthly_integrations_count
  join: fact_organization_activity {
    from: fact_organization_activity
    type: full_outer
    relationship: one_to_one
    sql_on: ${fact_organization_activity.organization_id} = ${integrations_invoices.organization_id}
      and ${fact_organization_activity.activity_month} = ${integrations_invoices.month_month};;
  }
}

explore: dim_custom_data_reports {
  label: "Custom Data Reports"
  }

explore: salary_insights {
  from: fact_salary_insights
  join: seniorities {
    from: dim_seniority
    type: left_outer
    relationship: many_to_one
    sql_on: ${seniorities.seniority_level} = ${salary_insights.seniority_level} ;;
  }
  join: country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${country.alpha_2} = ${salary_insights.country};;
  }
}

explore: fact_referral_invitations {}

explore: fact_csat_ratings {}
