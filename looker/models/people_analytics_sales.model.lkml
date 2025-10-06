connection: "people_analytics"

# Source schema includes

include: "/looker/views/people_analytics/*/*/*deel_quota_comp_multipliers.view.lkml"

# Specific other schemas includes, order alphabetically


################
#---EXPLORES---#
################


explore: deel_quota_comp_multipliers {
  label: "[IN DEVELOPMENT] People Analytics Quota Attainment"
  from:  deel_quota_comp_multipliers
  view_label: "» 1.0 Quota Attainment"
  sql_always_where: ${deel_quota_comp_multipliers.combined_filter_logic} = TRUE ;;

}
