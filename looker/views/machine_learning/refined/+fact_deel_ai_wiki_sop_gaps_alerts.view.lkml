include: "../base/fact_deel_ai_wiki_sop_gaps_alerts.view.lkml"

view: +fact_deel_ai_wiki_sop_gaps_alerts {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date: 02/18/25;;
## Description: 'Refined model fact_deel_ai_wiki_sop_gaps_alerts.';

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
      fields: [conversation_id, created_at_date, user_slack_id, user_name, manager_slack_id, user_department, required_sop_name, country, questions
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
      description: "Count total distinct of gaps alerted."
    }


#}

}
