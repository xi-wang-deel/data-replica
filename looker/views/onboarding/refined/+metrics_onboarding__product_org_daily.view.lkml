include: "../base/metrics_onboarding__product_org_daily.view.lkml"
view: +metrics_onboarding__product_org_daily {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_last_day_of_month {
    type: yesno
    sql: EXTRACT(day from DATEADD(day,1,${reporting_date}) ) = 1 or ${reporting_date} = current_date ;;
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }

  measure: organizations_background_checks_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_background_checks_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have hired at least 1 BGC in its live at Deel"
  }

  measure: organizations_more_than_one_background_check_active {
    type: count_distinct
    sql: case when ${total_background_checks} > 1 then  ${organization_id} end;;
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have hired more than 1 BGC in its live at Deel"
  }

  measure: organizations_registration_submissions_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_registration_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have submitted at least 1 file to registration in its live at Deel"
  }

  measure: organizations_sv_files_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_sv_files_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have submitted at least 1 file to secure vault in its live at Deel"
  }

  measure: organizations_worker_sv_files_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_worker_sv_files_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have submitted at least 1 file to worker secure vault in its live at Deel"
  }

  measure: organizations_client_sv_files_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_client_sv_files_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have submitted at least 1 file to client secure vault in its live at Deel"
  }

  measure: organizations_custom_documents_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_custom_documents_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have created at least 2 custom documents in its live at Deel and have Deel HR enabled"
  }

  measure: organizations_termination_reasons_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_termination_reasons_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have created at least 1 termination reason in its live at Deel"
  }

  measure: organizations_termination_letters_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_termination_letters_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have created at least 1 termination letter in its live at Deel"
  }

  measure: organizations_mobility_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_mobility_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have created a case or had mobility revenue in its live at Deel"
  }

  measure: organizations_nda_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_nda_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have created at least one NDA document in its live at Deel"
  }

  measure: organizations_dpa_active {
    type: count_distinct
    sql: ${organization_id};;
    filters: [is_dpa_adopted: "yes"]
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have created at least one DPA document in its live at Deel"
  }

  measure: organizations_more_than_one_completed_mobility_case_active {
    type: count_distinct
    sql: case when ${total_mobility_completed_cases} > 1 then  ${organization_id} end;;
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have more than 1 completed case in its live at Deel"
  }

  measure: organizations_more_than_one_completed_mobility_visa_case_active {
    type: count_distinct
    sql: case when ${total_mobility_completed_visa_cases} > 1 then  ${organization_id} end;;
    drill_fields: [detail*]
    group_label: "Organizations Activity"
    description: "Organizations that have more than 1 completed visa case in its live at Deel"
  }

  measure: average_percentage_active_contracts_with_bgc {
    type: average
    sql: ${pctg_active_contracts_with_background_checks} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: sum_onboarding_revenue_usd {
    type: sum
    sql: ${onboarding_services_revenue_usd} ;;
    group_label: "Revenue Measures"
    drill_fields: [detail*]
  }

  measure: sum_background_checks_revenue_usd {
    type: sum
    sql: ${background_checks_revenue_usd} ;;
    group_label: "Revenue Measures"
    drill_fields: [detail*]
  }

  measure: sum_mobility_revenue_usd {
    type: sum
    sql: ${mobility_revenue_usd} ;;
    group_label: "Revenue Measures"
    drill_fields: [detail*]
  }

  measure: activated_background_checks {
    type: sum
    sql: ${count_background_checks} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_registration_submissions {
    type: sum
    sql: ${count_registration_submissions} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_sv_files {
    type: sum
    sql: ${count_sv_files} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_worker_sv_files {
    type: sum
    sql: ${count_worker_sv_files} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_client_sv_files {
    type: sum
    sql: ${count_client_sv_files} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_custom_documents {
    type: sum
    sql: ${count_custom_documents} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_termination_reasons {
    type: sum
    sql: ${count_termination_reasons} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_termination_letters {
    type: sum
    sql: ${count_termination_letters} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_cases {
    type: sum
    sql: ${count_mobility_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_sponsored_cases {
    type: sum
    sql: ${count_mobility_sponsored_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_non_sponsored_cases {
    type: sum
    sql: ${count_mobility_non_sponsored_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_visa_cases {
    type: sum
    sql: ${count_mobility_visa_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_non_visa_cases {
    type: sum
    sql: ${count_mobility_non_visa_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_completed_cases {
    type: sum
    sql: ${count_mobility_completed_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_completed_visa_cases {
    type: sum
    sql: ${count_mobility_completed_visa_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_completed_non_visa_cases {
    type: sum
    sql: ${count_mobility_completed_non_visa_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_completed_sponsored_cases {
    type: sum
    sql: ${count_mobility_completed_sponsored_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_mobility_completed_non_sponsored_cases {
    type: sum
    sql: ${count_mobility_completed_non_sponsored_cases} ;;
    group_label: "Mobility Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_ndas {
    type: sum
    sql: ${count_ndas} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: activated_dpas {
    type: sum
    sql: ${count_dpas} ;;
    group_label: "Onboarding Feature Measures"
    drill_fields: [detail*]
  }

  measure: background_checks_adoption_rate {
    type: number
    sql: ${organizations_background_checks_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: more_than_one_background_check_adoption_rate {
    type: number
    sql: ${organizations_more_than_one_background_check_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: more_than_one_completed_mobility_case_adoption_rate {
    type: number
    sql: ${organizations_more_than_one_completed_mobility_case_active}/ ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: more_than_one_completed_mobility_visa_case_adoption_rate {
    type: number
    sql: ${organizations_more_than_one_completed_mobility_visa_case_active}/ ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: registration_submissions_adoption_rate {
    type: number
    sql: ${organizations_registration_submissions_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: sv_files_adoption_rate {
    type: number
    sql: ${organizations_sv_files_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: worker_sv_files_adoption_rate {
    type: number
    sql: ${organizations_worker_sv_files_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: client_sv_files_adoption_rate {
    type: number
    sql: ${organizations_client_sv_files_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: custom_documents_adoption_rate {
    type: number
    sql: ${organizations_custom_documents_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: termination_reasons_adoption_rate {
    type: number
    sql: ${organizations_termination_reasons_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: termination_letters_adoption_rate {
    type: number
    sql: ${organizations_termination_letters_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: mobility_adoption_rate {
    type: number
    sql: ${organizations_mobility_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: nda_adoption_rate {
    type: number
    sql: ${organizations_nda_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: dpa_adoption_rate {
    type: number
    sql: ${organizations_dpa_active} / ${number_organizations} ;;
    group_label: "Adoption Measures"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

}
