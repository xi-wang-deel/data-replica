include: "/looker/views/dbt_credit_control/base/credit_control_organization_documents.view.lkml"

view: +credit_control_organization_documents {

##################
#---VIEW ADMIN---#
##################

## Owner: Carlos Lopez
## Created date: 2024-12-26
## Updated date: 2024-12-26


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

#################
#--- MEASURES ---#
#################

#{

  measure: count_documents {
    type: count_distinct
    sql:   ${organization_documents_id};;
  }

  measure: count_organizations {
    type: count_distinct
    sql:   ${organization_id};;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
