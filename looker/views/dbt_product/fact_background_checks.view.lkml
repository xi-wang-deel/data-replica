view: fact_background_checks {
  sql_table_name: "DBT_PRODUCT"."FACT_BACKGROUND_CHECKS"
    ;;

  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: application_url {
    type: string
    sql: ${TABLE}."APPLICATION_URL" ;;
  }

  dimension: background_check_account_id {
    type: number
    sql: ${TABLE}."BACKGROUND_CHECK_ACCOUNT_ID" ;;
  }

  dimension: background_check_id {
    type: number
    sql: ${TABLE}."BACKGROUND_CHECK_ID" ;;
  }

  dimension_group: contract_created {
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
    sql: ${TABLE}."CONTRACT_CREATED_AT" ;;
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: time_since_contract_creation {
    type: string
    sql: ${TABLE}."TIME_SINCE_CONTRACT_CREATION" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status_grouped {
    label: "Grouped status"
    type: string
    sql: case when ${status} in ('WAITING_CONTRACTOR_SIGNATURE','READY_TO_BE_REQUESTED','REQUESTED','IN_PROGRESS') then 'In Process'
          when ${status} = 'COMPLETE' then 'Completed'
          when ${status} = 'CANCELLED' then 'Cancelled'
          end;;
  }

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

##### MEASURES #####


  measure: count_background_checks {
    label: "Count Background Checks"
    type: count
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
}
