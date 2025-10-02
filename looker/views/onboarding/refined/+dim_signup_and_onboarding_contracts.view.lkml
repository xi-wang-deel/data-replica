include: "../base/dim_signup_and_onboarding_contracts.view.lkml"
view: +dim_signup_and_onboarding_contracts {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [contract_oid,
      onboarding_completed_at_date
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
    filters: [is_onboarding_completed: "yes"]
    description: "How many contracts finished all the mandatory steps"
    drill_fields: [detail*]
  }

  measure: total_created_contracts {
    type: count_distinct
    sql: case when ${contract_created_at_date} is not null then ${contract_oid} end ;;
    description: "How many contracts started onboarding"
    drill_fields: [detail*]
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.00"
    description: "How many days it took contractors to finish their onboarding on average"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

  measure: median_days_in_onboarding {
    type: median
    value_format: "0.00"
    description: "How many days it took contractors to finish their onboarding on median"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

  measure: avg_days_from_invitation_to_contract_created {
    type: average
    value_format: "0.00"
    description: "How many days it took on average for a contractor to start onboarding since they were invited"
    sql: ${invitation_to_signup_minutes}/1440 ;;
  }

  measure: median_days_from_invitation_to_contract_created {
    type: median
    value_format: "0.00"
    description: "How many days it took on median for a contractor to start onboarding since they were invited"
    sql: ${invitation_to_signup_minutes}/1440 ;;
  }

  measure: avg_days_from_invitation_to_onboarding {
    type: average
    value_format: "0.00"
    description: "How many days it took on average for a contractor to complete onboarding since they were invited"
    sql: ${invitation_to_onboarding_completed_minutes}/1440 ;;
  }

  measure: median_days_from_invitation_to_onboarding {
    type: median
    value_format: "0.00"
    description: "How many days it took on median for a contractor to complete onboarding since they were invited"
    sql: ${invitation_to_onboarding_completed_minutes}/1440 ;;
  }

## Ratio Metrics

  measure: contractor_total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Created Contracts"
    type: number
    value_format_name: percent_0
    sql:  div0(${total_onboarded_contracts}, ${total_created_contracts});;
  }

  measure: contractor_total_created_out_of_total_invited {
    label: "Total Created over Total Invited Contracts"
    type: number
    value_format_name: percent_0
    sql:  div0(${total_created_contracts}, ${total_contracts});;
  }

  measure: contractor_total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Invited Contracts"
    type: number
    value_format_name: percent_0
    sql:  div0(${total_onboarded_contracts}, ${total_contracts});;
  }

}
