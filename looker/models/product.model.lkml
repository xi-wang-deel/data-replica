connection: "snowflake_analytics"

include: "../views/DBT_PRODUCT/deel_premium.view.lkml"
include: "../views/DBT_POSTGRES_RDS/dim_client.view.lkml"
include: "../views/DBT_POSTGRES_RDS/fact_contracts.view.lkml"
include: "../views/DBT_PRODUCT/approvals.view.lkml"
include: "../views/DBT_PRODUCT/heap_contracts_funnel.view.lkml" # include all views in the views/ folder in this project
include: "../views/DBT_POSTGRES_RDS/*"                # include all views in the views/ folder in this project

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
