connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_finance/*.view.lkml"

################
#---EXPLORES---#
################

explore: fintech__margin_payin {
  from: fintech__margin_payin
  hidden: yes
  description: "A table that summarizes our Pay-in movements and help capture both Fintech revenue and costs from these transactions"
}

# VALUE FORMATS
named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}
