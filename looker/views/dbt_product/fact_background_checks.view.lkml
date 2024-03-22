view: fact_background_checks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_background_checks
    -- if prod -- analytics.dbt_product.fact_background_checks
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/23/24;;
## Updated date:01/23/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [background_check_id,
      background_check_account_id,
      application_url,
      created_at_date,
      status,
      organization_id,
      contract_id,
      contract_oid
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: background_check_id {
    type: number
    sql: ${TABLE}.background_check_id ;;
    description: "Id for each record"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform"
  }

  dimension_group: contract_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_created_at ;;
    description: "timestamp for contract creation"
  }

  dimension: time_since_contract_creation {
    type: string
    sql: ${TABLE}.time_since_contract_creation ;;
    description: "how long it takes from the contract creation date to the bgc creation date"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}.applicant_id ;;
    description: "Related profile id for background check applicant"
  }

  dimension: background_check_account_id {
    type: number
    sql: ${TABLE}.background_check_account_id ;;
    description: "TBD"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: invoicing_legal_entity_id {
    type: number
    sql: ${TABLE}.invoicing_legal_entity_id ;;
    description: "id for the requesting legal entity"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Current contract status."
  }

  dimension: is_standalone {
    type: yesno
    sql: ${TABLE}.is_standalone ;;
    description: "boolean for whether the bgc has a contract or not"
  }

  dimension: candidate_country {
    type: string
    sql: ${TABLE}.candidate_country ;;
    description: "the candidates country"
  }

  dimension: requested_check {
    type: string
    sql: ${TABLE}.requested_check ;;
    description: "what type of check will be performed"
  }

  dimension: application_url {
    type: string
    sql: ${TABLE}.application_url ;;
    description: "Url to background check"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "timestamp for bgc creation"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "timestamp for bgc last update"
  }

  dimension: status_grouped {
    label: "Grouped status"
    type: string
    sql: case when ${status} in ('WAITING_CONTRACTOR_SIGNATURE','READY_TO_BE_REQUESTED','REQUESTED','IN_PROGRESS') then 'In Process'
          when ${status} = 'COMPLETE' then 'Completed'
          when ${status} = 'CANCELLED' then 'Cancelled'
          end;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_background_checks {
    label: "Count Background Checks"
    type: count_distinct
    sql: ${background_check_id} ;;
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
    sql: case when ${time_since_contract_creation} = 'below 30 days' then ${background_check_id} end;;
    drill_fields: [detail*]
  }

  measure: completed_in_first_thirty_days_percent {
    label: "Background checks completed in 30 days %"
    type: number
    value_format: "0.00%"
    sql: ${completed_in_first_thirty_days}/${count_background_checks};;
    drill_fields: [detail*]
  }

#}

}
