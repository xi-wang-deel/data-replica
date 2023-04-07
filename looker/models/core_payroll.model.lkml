connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_product/core_payroll/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: data_changes_management_logs {
}
