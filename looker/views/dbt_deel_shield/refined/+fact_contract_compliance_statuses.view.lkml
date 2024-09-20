include: "/looker/views/dbt_deel_shield/base/fact_contract_compliance_statuses.view.lkml"
view: +fact_contract_compliance_statuses {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      compliance_status_id,
      contract_id,
      misclassification_assessment_id,
      compliance_status,
      contract_type_main,
      contract_type
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{
#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "count unique organizations"
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [detail*]
    description: "count unique contracts"
  }

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [is_contract_active_now: "yes"]
    drill_fields: [detail*]
    description: "count unique active contracts"
  }

  measure: count_contracts_with_worker_assessment {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [has_worker_assessment: "yes"]
    drill_fields: [detail*]
    description: "count unique contracts with worker assessment"
  }

  measure: count_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    description: "count unique hris_profile_id"
  }

  measure: count_misclassification_assessments {
    type: count_distinct
    sql: ${misclassification_assessment_id} ;;
    drill_fields: [detail*]
    description: "count unique misclassification assessments"
  }


}
