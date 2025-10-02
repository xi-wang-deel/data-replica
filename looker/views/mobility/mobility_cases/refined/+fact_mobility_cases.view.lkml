include: "../base/fact_mobility_cases.view.lkml"
view: +fact_mobility_cases {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [case_id,
      contract_oid,
      case_id_with_link,
      created_at_date,
      closed_at_date,
      is_onboarding,
      has_new_case,
      organization_id,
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
    sql: ${case_type_name} in ('Self-Sponsored Visa', 'Sponsored Visa');;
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

  dimension: case_id_with_link {
    type: string
    sql: ${case_id} ;;
    link: {
      label: "Case Link"
      url: "https://admin.deel.network/mobility/case-management/cases/{{ value }}"
    }
    description: "Case Id with Link to the case in admin"
  }

  dimension: case_link {
    type: string
    sql: concat('https://admin.deel.network/mobility/case-management/cases/', ${case_id}) ;;
    description: "Link to the case in admin"
  }

  dimension: has_salesforce_url {
    type: yesno
    sql: ${salesforce_url} is not null;;
    description: "Boolean for if the case has a salesforce case attached"
  }

  dimension: is_worker_signup_expected_and_not_completed {
    type: yesno
    sql: ${has_worker_signup} and not ${is_worker_signup_expected} is not null;;
    description: "Boolean for if the case is expected to have a worker signup but does not"
  }

  dimension: days_since_previous_case {
    type: number
    sql: datediff('day', ${previous_case_completed_at_raw}, ${created_at_raw}) ;;
    description: "How many days it took the applicant to create a new case after the previous one was completed"
  }

  dimension: days_to_complete {
    type: number
    sql: datediff('day', ${created_at_raw}, ${completed_at_raw}) ;;
    description: "How many days it took Deel to Complete the Case"
  }

  dimension: days_to_quote_approval {
    type: number
    sql: datediff('day', ${created_at_raw}, ${quote_approved_at_raw}) ;;
    description: "How many days it took the Sales team to close the deal"
  }

  dimension: awaiting_documents_friction {
    type: string
    sql: case when ${number_of_awaiting_documents_statuses} = 1 then 'No' when ${number_of_awaiting_documents_statuses} > 1 then 'Yes' end;;
    description: "If the case was closed with with the documents being approved the first time or they took mutliple times to be approved"
  }

  dimension: case_link_admin {
    label: "Case Link Admin"
    type: string
    sql: ${TABLE}.case_id;;
    html: <a href="https://admin.deel.network/mobility/case-management/cases/{{ value }}" target="https://admin.deel.network/mobility/case-management/cases/{{ value }}"><img src="https://cdn1.iconfinder.com/data/icons/user-interface-simple-1/24/-_external_link-512.png" height=16 width=16> {{ value }}</a> ;;
    description: "The Admin link of the Case"
  }


  parameter: core_dimensions_parameter {
    group_label: "Core Dimensions"
    type: unquoted
    description: "Parameter field to select a core dimension."
    allowed_value: {
      label: "Total"
      value: "overall_total"
    }

    allowed_value: {
      label: "Country"
      value: "country"
    }

    allowed_value: {
      label: "Case Type"
      value: "case_type_name"
    }

    allowed_value: {
      label: "Status"
      value: "status"
    }

    allowed_value: {
      label: "Is Onboarding"
      value: "is_onboarding"
    }

    allowed_value: {
      label: "Origin"
      value: "origin"
    }

    allowed_value: {
      label: "Has New Case"
      value: "has_new_case"
    }

    allowed_value: {
      label: "Is Application Case"
      value: "is_application_case"
    }

    allowed_value: {
      label: "Deel Region"
      value: "deel_region"
    }

    allowed_value: {
      label: "Deel Sub Region"
      value: "sub_region"
    }

    allowed_value: {
      label: "Current Process Status"
      value: "current_process_status"
    }

    allowed_value: {
      label: "Is Standalone"
      value: "is_standalone"
    }

    allowed_value: {
      label: "Is Vendor Portal"
      value: "is_vendor_portal"
    }
  }



  dimension: dynamic_core_dimension {
    group_label: "Core Dimensions"
    type: string
    description: "Uses the relevant dimension based on the field selected in core_dimensions_parameter."
    sql:
    {% if core_dimensions_parameter._parameter_value == 'overall_total' %}
    'Overall Total'
    {% elsif core_dimensions_parameter._parameter_value == 'country' %}
      ${country}
    {% elsif core_dimensions_parameter._parameter_value == 'case_type_name' %}
      ${case_type_name}
    {% elsif core_dimensions_parameter._parameter_value == 'status' %}
      ${status}
    {% elsif core_dimensions_parameter._parameter_value == 'is_onboarding' %}
      ${is_onboarding}
    {% elsif core_dimensions_parameter._parameter_value == 'origin' %}
      ${origin}
    {% elsif core_dimensions_parameter._parameter_value == 'has_new_case' %}
      ${has_new_case}
    {% elsif core_dimensions_parameter._parameter_value == 'is_application_case' %}
      ${is_application_case}
    {% elsif core_dimensions_parameter._parameter_value == 'deel_region' %}
      ${deel_region}
    {% elsif core_dimensions_parameter._parameter_value == 'sub_region' %}
      ${sub_region}
    {% elsif core_dimensions_parameter._parameter_value == 'current_process_status' %}
      ${current_process_status}
    {% elsif core_dimensions_parameter._parameter_value == 'is_vendor_portal' %}
      ${is_vendor_portal_case}
    {% elsif core_dimensions_parameter._parameter_value == 'is_standalone' %}
      ${is_standalone}
    {% else %}
    NULL
    {% endif %}
    ;;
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

  measure: number_cases_with_petition_ai {
    type: count_distinct
    sql: ${case_id} ;;
    filters: [used_petition_ai: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that used petition ai"
  }

  measure: number_cases_without_petition_ai {
    type: count_distinct
    sql: ${case_id} ;;
    filters: [used_petition_ai: "no"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that did not use petition ai"
  }

  measure: number_new_case_cases {
    type: count_distinct
    sql: case when ${has_new_case} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that had a new case created as replacement at closure"
  }

  measure: number_completed_cases {
    type: count_distinct
    sql: ${case_id} ;;
    filters: [is_completed: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that are closed favourably"
  }

  measure: number_repeated_cases {
    type: count_distinct
    sql: ${case_id} ;;
    filters: [has_previous_completed_case: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases for which the applicant has a previous completed case"
  }

  measure: number_application_cases {
    type: count_distinct
    sql: ${case_id} ;;
    filters: [is_application_case: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that are created to process a visa"
  }

  measure: number_cases_completed_before_eta {
    type: count_distinct
    sql: case when ${is_completed_before_eta} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that were closed before ETA"
  }

  measure: number_cases_eta_breached {
    type: count_distinct
    sql: ${case_id};;
    filters: [is_eta_breached: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that have breached ETA"
  }

  measure: number_worker_signup_cases {
    type: count_distinct
    sql: case when ${has_worker_signup} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that do not have a contract attached to them"
  }

  measure: number_is_worker_signup_expected_and_not_completed_cases {
    type: count_distinct
    sql: case when ${is_worker_signup_expected_and_not_completed} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that are expected to have a worker signup but does not"
  }

  measure: number_salesforce_cases {
    type: count_distinct
    sql: case when ${has_salesforce_url} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that do not have a contract attached to them"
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

  measure: avg_days_from_previous_case {
    type: average
    sql: ${days_since_previous_case} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of days between the applicants last completed case date and the current case created date"
  }

  measure: avg_days_to_complete {
    type: average
    sql: ${days_to_complete} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of days it took for our agents to complete the case"
  }

  measure: median_days_to_complete {
    type: median
    sql: ${days_to_complete} ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Median number of days it took for our agents to complete the case"
  }

  measure: p95_days_to_complete {
    type: percentile
    percentile: 95
    sql: ${days_to_complete} ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Percentile 95 number of days it took for our agents to complete the case"
  }

  measure: number_cases_with_awaiting_documents_friction {
    type: count_distinct
    sql: case when ${awaiting_documents_friction} = 'Yes' and ${is_completed} = 'Yes' then ${case_id} end ;;
    drill_fields: [detail*]
    description: "How many Right to work cases were completed with friction, meaning, they were not approved the first time"
  }

}
