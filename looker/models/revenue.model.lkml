connection: "snowflake_analytics"

include: "../views/dbt_sales/*.view.lkml"
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT_REVENUE/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT/*.view.lkml"                # include all views in the views/ folder in this project

explore: revenues {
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

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: legal_entity {
    from: dim_legal_entity
    relationship: one_to_many
    sql_on: ${legal_entity.organization_id} = ${organization.id} ;;
  }

  join: client {
    from: dim_client
    relationship: many_to_one
    sql_on: ${revenues.profile_id} = ${client.id} ;;
  }

  join: client_country {
    from:  dim_country
    relationship: many_to_one
    sql_on: ${client.country_code} = ${client_country.alpha_2} ;;
  }

  join: revenue_monthly_targets {
    from:  revenue_summary
    type: full_outer
    relationship: many_to_many
    sql_on: ${revenue_stream.revenue_stream} = ${revenue_monthly_targets.revenue_stream}  ;;
  }
}