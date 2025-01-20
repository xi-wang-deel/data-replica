include: "/looker/views/dbt_product/base/dim_signup_and_onboarding_contracts.view.lkml"
view: +dim_signup_and_onboarding_contracts {

#### There are many commentted out metrics as the onboarding product analytics team is working on refactoring the core model for this view

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [contract_oid,
      contractor_onboarding_completed_at_date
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

  measure: total_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    drill_fields: [detail*]
  }

  measure: total_onboarded_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [is_contractor_onboarding_completed: "yes"]
    description: "How many contracts finished all the mandatory steps"
    drill_fields: [detail*]
  }

  measure: total_custom_onboarding_step_completions {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [is_contractor_complete_custom_fields_step_completed: "yes"]
    description: "How many contracts finished the custom field steps"
    drill_fields: [detail*]
  }

  measure: AVG_days_in_onboarding_contract {
    type: average
    value_format: "0.00"
    description: "How many days it took contractors to finish their onboarding on average"
    sql: ${minutes_in_contractor_onboarding}/1440 ;;
  }

  measure: median_days_in_onboarding_contract {
    type: median
    value_format: "0.00"
    description: "How many days it took contractors to finish their onboarding on median"
    sql: ${minutes_in_contractor_onboarding}/1440 ;;
  }

## Ratio Metrics

  measure: entities_total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Created Contracts"
    type: number
    value_format_name: percent_0
    sql:  div0(${total_onboarded_contracts}, ${total_contracts});;
  }

}
