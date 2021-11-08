connection: "snowflake_analytics"

include: "../views/DBT_PRODUCT/deel_premium.view.lkml"
include: "../views/DBT_PRODUCT/heap_contracts_funnel.view.lkml" # include all views in the views/ folder in this project
include: "../views/DBT_POSTGRES_RDS/*"                # include all views in the views/ folder in this project

explore: deel_premium {}

explore: dim_user {}

explore: heap_contracts_funnel {}