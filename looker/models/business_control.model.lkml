connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_business_control/*.view.lkml"

################
#---EXPLORES---#
################

explore: month_metrics {}

explore: contractor_fee_monthly_checks {}
