connection: "snowflake_analytics"

# Standard includes
include: "/looker/views/core/utilities/*/*.view.lkml"

# Specific includes, order alphabetically
include: "/looker/views/contracts/benefits/*/*dim_ba_benefit_providers_per_country.view.lkml"
include: "/looker/views/contracts/benefits/*/*fact_ba_benefits_off_cycle_ingests.view.lkml"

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

explore: fact_ba_benefits_off_cycle_ingests {
  from: fact_ba_benefits_off_cycle_ingests
  label: "Benefits Off Cycle"
}

# VALUE FORMATS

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
