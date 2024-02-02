
include: "/looker/views/dbt_product/base/rpt_platform_product_adoption.view.lkml"
view: +rpt_platform_product_adoption {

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
    sql: case when ${total_background_checks} > 0 then  ${organization_id} end;;
    drill_fields: [detail*]
    description: "Organizations that have hired at least 1 BGC in its live at Deel"
  }

  measure: organizations_registration_submissions_active {
    type: count_distinct
    sql: case when ${total_registration_submissions} > 0 then  ${organization_id} end;;
    drill_fields: [detail*]
    description: "Organizations that have submitted at least 1 file to registration in its live at Deel"
  }

  measure: organizations_sv_files_active {
    type: count_distinct
    sql: case when ${total_sv_files} > 0 then  ${organization_id} end;;
    drill_fields: [detail*]
    description: "Organizations that have submitted at least 1 file to secure vault in its live at Deel"
  }

  measure: organizations_custom_documents_active {
    type: count_distinct
    sql: case when ${total_custom_documents} > 1 and ${dim_organization.is_deel_hr_enabled} then  ${organization_id} end;;
    drill_fields: [detail*]
    description: "Organizations that have created at least 2 custom documents in its live at Deel and have Deel HR enabled"
  }

  measure: organizations_termination_reasons_active {
    type: count_distinct
    sql: case when ${total_termination_reasons} > 0 then  ${organization_id} end;;
    drill_fields: [detail*]
    description: "Organizations that have created at least 1 termination reason in its live at Deel"
  }

  measure: organizations_termination_letters_active {
    type: count_distinct
    sql: case when ${total_termination_letters} > 0 then  ${organization_id} end;;
    drill_fields: [detail*]
    description: "Organizations that have created at least 1 termination letter in its live at Deel"
  }

  measure: activated_background_checks {
    type: sum
    sql: ${num_background_checks} ;;
    drill_fields: [detail*]
  }

  measure: rolling_total_background_checks {
    type: sum
    sql: ${total_background_checks} ;;
    drill_fields: [detail*]
  }

  measure: activated_registration_submissions {
    type: sum
    sql: ${num_registration_submissions} ;;
    drill_fields: [detail*]
  }

  measure: rolling_total_registration_submissions {
    type: sum
    sql: ${total_registration_submissions} ;;
    drill_fields: [detail*]
  }

  measure: activated_sv_files {
    type: sum
    sql: ${num_registration_submissions} ;;
    drill_fields: [detail*]
  }

  measure: rolling_total_sv_files {
    type: sum
    sql: ${total_registration_submissions} ;;
    drill_fields: [detail*]
  }

  measure: activated_custom_documents {
    type: sum
    sql: ${num_custom_documents} ;;
    drill_fields: [detail*]
  }

  measure: rolling_total_custom_documents {
    type: sum
    sql: ${total_custom_documents} ;;
    drill_fields: [detail*]
  }

  measure: activated_termination_reasons {
    type: sum
    sql: ${num_termination_reasons} ;;
    drill_fields: [detail*]
  }

  measure: rolling_total_termination_reasons {
    type: sum
    sql: ${total_termination_reasons} ;;
    drill_fields: [detail*]
  }

  measure: activated_termination_letters {
    type: sum
    sql: ${num_termination_letters} ;;
    drill_fields: [detail*]
  }

  measure: rolling_total_termination_letters {
    type: sum
    sql: ${total_termination_letters} ;;
    drill_fields: [detail*]
  }

  measure: background_checks_adoption_rate {
    type: number
    sql: ${organizations_background_checks_active} / ${number_organizations} ;;
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: registration_submissions_adoption_rate {
    type: number
    sql: ${organizations_registration_submissions_active} / ${number_organizations} ;;
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: sv_files_adoption_rate {
    type: number
    sql: ${organizations_sv_files_active} / ${number_organizations} ;;
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: custom_documents_adoption_rate {
    type: number
    sql: ${organizations_custom_documents_active} / ${number_organizations} ;;
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: termination_reasons_adoption_rate {
    type: number
    sql: ${organizations_termination_reasons_active} / ${number_organizations} ;;
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: termination_letters_adoption_rate {
    type: number
    sql: ${organizations_termination_letters_active} / ${number_organizations} ;;
    drill_fields: [detail*]
    value_format_name: percent_2
  }


}
