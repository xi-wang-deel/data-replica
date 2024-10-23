connection: "snowflake_analytics"

# Source schema includes

# Specific other schemas includes, order alphabetically
include: "../views/dbt_benefits/base/dim_ba_benefit_providers_per_country.view.lkml"

access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

################
#---EXPLORES---#
################

explore: dim_ba_benefit_providers_per_country {
  from: dim_ba_benefit_providers_per_country
  label: "Benefits Providers Per Country"
}

#####################
#---VALUE FORMATS---#
####################

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}

named_value_format: million_thousand_value_format {
  value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
}

named_value_format: negative_million_thousand_value_format {
  value_format: "[<=1000000]0.00,,\"M\";[<=1000]0,\"K\";0"
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
