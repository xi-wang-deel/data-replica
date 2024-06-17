connection: "snowflake_analytics"
label: "Cal.com"

# Standard includes
include: "../views/dbt_calcom/*/*.view.lkml"

# Specific includes, order alphabetically




################
#---EXPLORES---#
################

#{

explore: fact_calcom_bookings {
  label: "Bookings"
  description: "This Explore measures the bookings by users"

  from: fact_calcom_bookings
  view_label: "1. Bookings"
}

#}
