include: "/looker/views/dbt_product/base/fact_background_checks.view.lkml"
view: +fact_background_checks {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [background_check_id,
      background_check_account_id,
      created_at_date,
      status,
      organization_id,
      contract_id,
      contract_oid
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: status_grouped {
    label: "Grouped status"
    type: string
    sql: case when ${status} in ('WAITING_CONTRACTOR_SIGNATURE','READY_TO_BE_REQUESTED','REQUESTED','IN_PROGRESS') then 'In Process'
          when ${status} = 'COMPLETE' then 'Completed'
          when ${status} = 'CANCELLED' then 'Cancelled'
          end;;
  }

  dimension: hours_to_approve {
    type: number
    sql: datediff('hours', ${requested_at_raw}, ${approved_at_raw}) ;;
    description: "How many hours it takes for the third party provider to approve the BGC"
  }

  dimension: is_approved {
    type:  yesno
    sql: ${approved_at_raw} is not null ;;
    description: "Has the BGC been approved by the third party provider"
  }


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count_background_checks {
    label: "Count Background Checks"
    type: count_distinct
    sql: ${background_check_id} ;;
    drill_fields: [detail*]
  }

  measure: count_approved_background_checks {
    label: "Count Approved Background Checks"
    type: count_distinct
    sql: case when ${is_approved} then ${background_check_id} end ;;
    drill_fields: [detail*]
  }

  measure: requested_background_checks {
    label: "Requested Background checks"
    type: count_distinct
    sql: case when ${status} in ('WAITING_CONTRACTOR_SIGNATURE','READY_TO_BE_REQUESTED','REQUESTED','IN_PROGRESS') then ${background_check_id} end;;
    drill_fields: [detail*]
  }

  measure: requested_background_checks_percent {
    label: "Requested Background checks %"
    type: number
    value_format: "0.00%"
    sql: ${requested_background_checks}/${count_background_checks};;
    drill_fields: [detail*]
  }

  measure: completed_background_checks {
    label: "Successful Background checks"
    type: count_distinct
    sql: case when ${status} = 'COMPLETE' then ${background_check_id} end;;
    drill_fields: [detail*]
  }

  measure: completed_background_checks_percent {
    label: "Successful Background checks %"
    type: number
    value_format: "0.00%"
    sql: ${completed_background_checks}/${count_background_checks};;
    drill_fields: [detail*]
  }

  measure: finalised_background_checks {
    label: "Finalised Background checks"
    type: count_distinct
    sql: case when ${status} in ('COMPLETE','CANCELLED') then ${background_check_id} end;;
    drill_fields: [detail*]
  }

  measure: finalised_background_checks_percent {
    label: "Finalised Background checks %"
    type: number
    value_format: "0.00%"
    sql: ${finalised_background_checks}/${count_background_checks};;
    drill_fields: [detail*]
  }

  measure: completed_in_first_thirty_days {
    label: "Background checks completed in 30 days"
    type: count_distinct
    sql: case when ${grouped_time_since_contract_creation} = 'below 30 days' then ${background_check_id} end;;
    drill_fields: [detail*]
  }

  measure: completed_in_first_thirty_days_percent {
    label: "Background checks completed in 30 days %"
    type: number
    value_format: "0.00%"
    sql: ${completed_in_first_thirty_days}/${count_background_checks};;
    drill_fields: [detail*]
  }

  measure: avg_minutes_to_complete {
    label: "Average Minutes to Complete BGC"
    type: average
    value_format_name: decimal_0
    sql: ${minutes_to_complete};;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete {
    label: "Average Hours to Complete BGC"
    type: average
    value_format_name: decimal_0
    sql: ${minutes_to_complete} / 60;;
    drill_fields: [detail*]
  }

  measure: avg_minutes_since_contract_creation {
    label: "Average Minutes since Contract Creation"
    type: average
    value_format_name: decimal_0
    sql: ${minutes_since_contract_creation};;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_approve {
    label: "Average Hours to Approve"
    type: average
    value_format_name: decimal_0
    sql: ${hours_to_approve};;
    drill_fields: [detail*]
  }

  measure: total_requested_price_usd {
      type: sum
      value_format_name: decimal_0
      sql: ${individual_item_price};;
      drill_fields: [detail*]
  }

  measure: total_completed_price_usd {
    type: sum
    value_format_name: decimal_0
    sql: case when ${status} = 'COMPLETE' then ${individual_item_price} end;;
    drill_fields: [detail*]
  }

#}

}
