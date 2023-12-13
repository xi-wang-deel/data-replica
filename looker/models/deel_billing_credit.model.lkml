connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt_deel_billing_credit/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: deel_billing_credits {
  label: "Deel Billing Credits"
  view_label: "Deel Billing Credits"
}

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: currency_value_format_2dec {
  value_format: "$0"
  # strict_value_format: yes
}
