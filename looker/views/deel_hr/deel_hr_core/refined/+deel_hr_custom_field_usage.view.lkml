include: "../base/deel_hr_custom_field_usage.view.lkml"

view: +deel_hr_custom_field_usage {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:09/05/25;;
## Updated date:09/05/25;;
## Description:'Refined View for Deel HR Custom Fields fillings.';;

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

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct organizations"
  }

  measure: count_custom_fields {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of the Custom Field IDs (not their filled values)"
  }
  
#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
