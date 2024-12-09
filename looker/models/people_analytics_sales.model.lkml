connection: "people_analytics"

include: "../views/people_analytics_sales/*/*.view.lkml"

explore: deel_quota_comp_multipliers {
  label: "test explore"
}
