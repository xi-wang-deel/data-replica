#include: "../base/playvox_deel__questions.view.lkml"
#
#view: +playvox_deel__questions {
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
### Description:' Table with Playvox questions & feedbacks aggregated table. ';;
#
##}
#
###################
##------SETS------#
###################
#
##{
#
#  set: question_detail {
#    fields: [playvox_deel__evaluations.evaluation_link,
#            playvox_deel__evaluations.ZD_ticket_link, playvox_deel__evaluations.agent,
#            playvox_deel__evaluations.workload_name, playvox_deel__evaluations.team_leader,
#            playvox_deel__evaluations.team_name,
#            question_name, question_score, question_feedback, question_comment
#    ]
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
#
#  measure: count {
#    type: count
#    group_label: "Questions"
#    drill_fields: [question_detail*]
#  }
#
#
#  measure: avg_score_per_question {
#    group_label: "Questions"
#    type: average
#    precision: 2
#    value_format: "0.0"
#    sql: ${question_score};;
#    drill_fields: [question_detail*]
#  }
#
#
##}
#
#}
#
