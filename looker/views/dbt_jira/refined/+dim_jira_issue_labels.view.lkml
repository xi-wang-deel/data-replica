include: "/looker/views/dbt_jira/base/dim_jira_issue_labels.view.lkml"

view: +dim_jira_issue_labels {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description:' Extends Dim Jira Issue Base View';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [issue_id, label_value
    ]
  }

#}

##################
#----MEASURES----#
##################

#{

measure: count {
  hidden: no
  type: count
  drill_fields: [detail*]
  description: "Count Aggregation - Counts each row in a group"
}

########################
#----CUSTOM MEASURES----#
########################


measure: count_distinct_labels {
  type: count_distinct
  sql: ${label_value} ;;
  description: "Distinct count of labels of the selected issue(s)"
}

#}




}
