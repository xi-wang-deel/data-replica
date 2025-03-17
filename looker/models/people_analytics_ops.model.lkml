connection: "people_analytics"

# Source schema includes

include: "../views/people_analytics/ops/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

access_grant: internal_comp {
  user_attribute: can_access_aggregated_internal_compensation
  allowed_values: ["yes"]
}


################
#---EXPLORES---#
################


explore: fact_ops_headcount_support_rate {
  required_access_grants: [internal_comp]
  label: "Ops HC Support Rate"
  view_label: "» Ops HC Support Rate"
}
