include: "../learning/base/dim_deel_engage_journey_structure.view.lkml"

view: +dim_deel_engage_journey_structure {
##################
#---VIEW ADMIN---#
##################
#{
## Owner:'PABLO MARTINEZ' ;;
## Created date:01/05/25;;
## Updated date:01/05/25;;
## Description:'';;
#}
##################
#---PARAMETERS---#
##################
#{
#}
############
#---SETS---#
############
#{
set: detail {
  fields: [
  ]
}
#}
#########################
#---CUSTOM DIMENSIONS---#
#########################
#{
dimension: filter_deel_academy_only {
  group_label: "Deel Academy"
  label: "Only Deel Academy"
  type: yesno
  description: "Set to Yes to filter for records from Deel Academy (org_id = 203491)."
  sql: ${TABLE}.organization_id = 203491 ;;
}
#}
#################
#--- MEASURES ---#
#################
#{

#}
#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################
#{
#}
}
