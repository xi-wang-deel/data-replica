#include: "../base/playvox_deel__sections.view.lkml"
#
#view: +playvox_deel__sections {
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'JAVIER_GAMBOA' ;;
### Created date:11/03/21;;
### Updated date:11/03/23;;
### Description:' Table with Playvox Sections aggregated table. ';;
#
##}
#
###################
##------SETS------#
###################
#
##{
#
#
#  set: section_detail {
#    fields: [playvox_deel__evaluations.evaluation_link, playvox_deel__evaluations.ZD_ticket_link, #playvox_deel__evaluations.agent,
#      playvox_deel__evaluations.workload_name, playvox_deel__evaluations.team_leader,
#      playvox_deel__evaluations.team_name,
#      section_name, section_overall_score, section_performance_percentage ]
#
#  }
#
#
##}
#
#
#########################
##------PARAMETERS------#
#########################
#
##{
#
#  #}
#
#########################
##---CUSTOM DIMENSIONS---#
#########################
#
##{
#
#
##}
#
#########################
##---CUSTOM MEASURES---#
#########################
#
#
##{
#
#  measure: avg_score_per_section {
#    group_label: "Sections"
#    type: average
#    precision: 2
#    value_format: "0.0"
#    sql: ${section_overall_score};;
#    drill_fields: [section_detail*]
#  }
#
#  measure: avg_performance_per_section {
#    group_label: "Sections"
#    type: average
#    precision: 2
#    value_format: "0.0"
#    sql: ${section_performance_percentage};;
#    drill_fields: [section_detail*]
#  }
#
##}
#
#}
#
