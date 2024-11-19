include: "/looker/views/dbt_deel_shield/base/misclassification_assessments.view.lkml"

view: +misclassification_assessments {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:11/17/23;;
## Updated date:11/18/24;;
## Description:'The measures for misclassification_assesments view';;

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

  measure: completed_assessments {
    type: count_distinct
    sql: ${misclassification_assessment_id} ;;
    filters: [assessment_status: "COMPLETED"]
    drill_fields: [detail*]
    description: "Count of completed misclassification assessments"
  }

  measure: contract_upgrades {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    filters: [contract_change_path: "-null"]
    description: "Count of IC contract upgrades"
  }

  measure: contract_upgrades_within_90_days {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    filters: [is_contract_upgraded_within_90_days: "yes"]
    description: "Count of IC contract upgrades within 90 days after taking a misclassification assessment"
  }

measure: assessments_with_contract_within_90_days_ratio {
  type: number
  sql: ${contract_upgrades_within_90_days} / NULLIF(${completed_assessments}, 0) ;;
  description: "Ratio of assessments with a contract upgrade within 90 days to completed assessments"
}

  measure: assessments_to_contract_upgrades_ratio {
    type: number
    sql: ${contract_upgrades} / NULLIF(${completed_assessments}, 0) ;;
    description: "Ratio of total contract upgrades to completed assessments"
}

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
