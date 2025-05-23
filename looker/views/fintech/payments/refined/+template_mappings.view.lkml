include: "../base/template_mappings.view.lkml"
view: +template_mappings {


##################
#---VIEW ADMIN---#
##################

## Owner:'Vishal Gandhi' ;;
## Created date: 2025-05-22 ;;
## Updated date: 2025-05-22 ;;
## Description: 'This view contains information about template mappings and whether the GP entities have a bank file template mapping request created and their status' ;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

##################
#--- MEASURES ---#
##################

#{
  measure: count_templates {
    type: count_distinct
    sql:  ${template_id} ;;
    description: "Distinct count of template_id"
  }

  measure: count_completed_templates {
    type: count_distinct
    sql:  ${template_id} ;;
    filters: [status: "COMPLETED"]
    description: "Count of completed templates"
  }

  measure: first_creation_date {
    sql:  min(${created_at_date}) ;;
    description: "First creation date"
  }

#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
