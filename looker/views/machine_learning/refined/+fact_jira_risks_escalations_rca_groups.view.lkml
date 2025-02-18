include: "../base/fact_jira_risks_escalations_rca_groups.view.lkml"

view: +fact_jira_risks_escalations_rca_groups {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date: 02/18/25;;
## Description: 'Refined model fact_jira_risks_escalations_rca_groups.';

#}


########################
#------PARAMETERS------#
########################

#{

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [jira_issue_id, analysis_saved_at_date, group_id, group_cohort_number, group_summary, jira_issue_key
    ]
  }

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

#{

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count_distinct
    sql: ${pk} ;;
    drill_fields: [detail*]
    description: "Count total distinct groups and jira issue IDs."
  }


#}

   }
