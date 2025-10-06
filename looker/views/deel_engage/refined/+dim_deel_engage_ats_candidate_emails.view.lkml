include: "../ats/dim_deel_engage_ats_candidate_emails.view.lkml"

view: +dim_deel_engage_ats_candidate_emails {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'KWESI_ABRAMPAH' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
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



#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_candidates_with_emails{
    label: "Count distinct - Candidates with Emails"
    type: count_distinct
    sql: ${candidate_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of candidates that were sent emails"
  }

  measure: count_applications_with_emails{
    label: "Count distinct - Application with Emails"
    type: count_distinct
    sql: ${application_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of applications with emails sent"
  }

  measure: count_organizations_with_emails{
    label: "Count distinct - Organizations with Emails"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of organizations that have sent emails"
  }



#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
