connection: "snowflake_analytics"

include: "../views/DBT_PRODUCT/deel_premium.view.lkml"
include: "../views/DBT_PRODUCT/approvals.view.lkml"
include: "../views/DBT_PRODUCT/heap_contracts_funnel.view.lkml" # include all views in the views/ folder in this project
include: "../views/DBT_POSTGRES_RDS/*"                # include all views in the views/ folder in this project

explore: deel_premium {}

explore: dim_user {
  label: "Product Users"
}

explore: dim_client {
  label: "Product Clients"
}

explore: heap_contracts_funnel {}

explore: approvals {}
