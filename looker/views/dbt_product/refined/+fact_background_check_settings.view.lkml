include: "/looker/views/dbt_product/base/fact_background_check_settings.view.lkml"
view: +fact_background_check_settings {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      created_at_date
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
    description: "Measure for the Number of Organizations that have the setting"
  }

  measure: number_allow_storage_organizations {
    type: count_distinct
    sql: case when ${allow_background_check_storage} then ${organization_id} end;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that allow us to store their BGC Results"
  }

  measure: number_automation_organizations {
    type: count_distinct
    sql: case when ${auto_create_background_check} then ${organization_id} end;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations want to automatically create a BGC on creation"
  }

  measure: number_signature_organizations {
    type: count_distinct
    sql: case when ${is_signature_dependency_enabled} then ${organization_id} end;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations want to approve BGC before contract signature"
  }

  measure: number_eor_quote_generation_organizations {
    type: count_distinct
    sql: case when ${request_background_check_on_eor_quote_generation} then ${organization_id} end;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations want to request a BGC on Quote Generate"
  }

  measure: number_eor_blocked_organizations {
    type: count_distinct
    sql: case when ${is_eor_blocked} then ${organization_id} end;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that block EOR from countersigning"
  }

  measure: number_contractor_blocked_organizations {
    type: count_distinct
    sql: case when ${is_contractor_blocked} then ${organization_id} end;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that block Contractors from countersigning"
  }

}
