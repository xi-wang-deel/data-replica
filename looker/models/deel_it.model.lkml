connection: "snowflake_analytics"


# Source schema includes

include: "../views/dbt_deel_it/base/fact_deel_it_acquisition_monthly.view.lkml"
include: "../views/dbt_deel_it/*/*fact_deel_it_bookings.view.lkml"

# Specific other schemas includes, order alphabetically


################
#---EXPLORES---#
################

explore: fact_deel_it_bookings {
  view_label: "» Deel IT Bookings"
}

explore: fact_deel_it_acquisition_monthly {
  view_label: "» Deel IT Monthly Acquisition Performance"
}
