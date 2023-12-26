include: "/looker/views/dbt_deel_shield/base/misclassification_assessments.view.lkml"

view: +misclassification_assessments {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'The measure for misclassification_assesments view';;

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


  measure: count_misclassification_assessments {
    type: count_distinct
    sql: ${misclassification_assessment_id} ;;
    drill_fields: [detail*]
    description: "Count distinct misclassification assessments"
  }


  measure: count_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct hris profiles"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
