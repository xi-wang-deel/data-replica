connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_marketing_legalpad/legalpad_customer_acquisition_costs.view.lkml"

# Specific other schemas includes, order alphabetically


################
#---EXPLORES---#
################

explore: legalpad_customer_acquisition_costs {
  label: "Model joining Salesforce conversion data with Netsuite costs for Sales and Marketing teams"
  view_label: "Model joining Salesforce conversion data with Netsuite costs for Sales and Marketing teams"

  }
