connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
#include: "../views/dbt_mobility/*.view.lkml"
include: "../views/dbt_marketing_legalpad/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_sales_legalpad/*.view.lkml"

################
#---EXPLORES---#
################

explore: legalpad_customer_acquisition_costs {
  label: "Model joining Salesforce conversion data with Netsuite costs for Sales and Marketing teams"
  view_label: "Model joining Salesforce conversion data with Netsuite costs for Sales and Marketing teams"

  }
