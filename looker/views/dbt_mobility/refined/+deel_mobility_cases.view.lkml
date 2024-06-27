include: "/looker/views/dbt_mobility/base/deel_mobility_cases.view.lkml"
view: +deel_mobility_cases {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [case_id,
      contract_oid,
      created_at_date,
      closed_at_date,
      is_onboarding,
      has_new_case,
      updated_by_id]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_closed {
    type: yesno
    sql: ${closed_at_date} is not null;;
    description: "Boolean for if the case has been closed"
  }

  dimension: is_standalone {
    type: yesno
    sql: ${case_type_name} in ('SPONSORED_VISA_APPLICATION', 'PRE_HIRE_SPONSORHIPS_VISA_APPLICATION');;
    description: "Boolean for if the case is standalone or not"
  }

  dimension: completed_or_cancelled {
    type: string
    sql: case when ${closure_reason_type} is not null or ${has_new_case} then 'Cancelled' else 'Completed' end;;
    description: "Boolean for if the case was closed lost, based on if the reason type is null or not"
  }

  dimension: is_new_case_same_type{
    type: yesno
    sql: ${new_case_type_name} = ${case_type_name};;
    description: "Boolean for if the new case has the same type as the current one"
  }

  dimension: case_link {
    type: string
    sql: concat('https://admin.deel.network/mobility/case-management/cases/', ${case_id}) ;;
    description: "Link to the case in admin"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_standalone_cases {
    type: count_distinct
    sql: case when ${is_standalone} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that do not have a contract attached to them"
  }

  measure: number_onboarding_cases {
    type: count_distinct
    sql: case when ${is_onboarding} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that were created during onboarding"
  }

  measure: number_closed_cases {
    type: count_distinct
    sql: case when ${is_closed} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that were closed"
  }

  measure: number_new_case_cases {
    type: count_distinct
    sql: case when ${has_new_case} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that had a new case created as replacement at closure"
  }

  measure: avg_days_to_close {
    type: average
    sql: ${days_to_close} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of days it took for our agents to close the case"
  }

  measure: avg_days_difference_to_expected_completion_date {
    type: average
    sql: ${days_difference_to_expected_completion_date} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of days between processed date and expected completion date"
  }


}
