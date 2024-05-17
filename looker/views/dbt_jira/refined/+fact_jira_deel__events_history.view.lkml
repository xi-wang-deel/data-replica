include: "/looker/views/dbt_jira/base/fact_jira_deel__events_history.view.lkml"

view: +fact_jira_deel__events_history {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/08/24;;
## Updated date:05/08/24;;
## Description:' Extends Events History Base View ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [fact_jira_issues.jira_issue_link, event_category, event_starting_value_name, author_name, event_started_at_time
    ]
  }

#}

#######################
#------PARAMETERS-----#
#######################

#{



##########################
#---CUSTOM DIMENSIONS--- #
##########################

#{

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_starting_value {
    type: sum
    sql: ${event_starting_value_name} ;;
    drill_fields: [detail*]
    description: "Sums the total starting values for the Issue (works only for numeric fields)"
  }

#}



}
