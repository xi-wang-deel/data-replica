connection: "snowflake_analytics"

# Source schema includes

# Specific other schemas includes, order alphabetically


include: "../views/dbt_deel_extra/base/dim_candidates.view.lkml"
include: "../views/dbt_deel_extra/base/dim_requisitions.view.lkml"
include: "../views/dbt_deel_extra/base/dim_vendors.view.lkml"

access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}


################
#---EXPLORES---#
################

explore: dim_vendors {
  view_label: "» Vendors"
  }

explore: dim_candidates {
  view_label: "» Candidates"
}

explore: dim_requisitions {
  view_label: "» Requisitions"
}
