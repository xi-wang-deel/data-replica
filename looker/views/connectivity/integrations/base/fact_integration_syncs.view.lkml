view: fact_integration_syncs {
  sql_table_name:
    -- if dev -- dev_analytics.connectivity.fact_integration_syncs
    -- if prod -- analytics.connectivity.fact_integration_syncs
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/04/24;;
## Updated date:03/04/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [sync_id,
      resource_id,
      integration_id,
      organization_id,
      legal_entity_id,
      integration_name,
      integration_category,
      sync_status,
      sync_item,
      error_message,
      is_synced,
      is_error
    ]
  }

  #}

##################
#---DIMENSIONS---#
##################

#{

  dimension: sync_id {
    type: string
    sql: ${TABLE}.sync_id ;;
    primary_key: yes
    description: "ID of the sync event."
  }

  dimension: resource_id {
    type: string
    sql: ${TABLE}.resource_id ;;
    description: "The ID of resource that is synced against the integration."
  }

  dimension: integration_id {
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "UUID of the integration."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: external_employee_id {
    type: string
    sql: ${TABLE}.external_employee_id ;;
    description: "The raw employee reference ID for the sync."
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity ID associated with the sync."
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "ID of the contract associated with the sync."
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integration. e.g. `slack`, `bamboohr`, `xero` etc."
  }

  dimension: integration_category {
    type: string
    sql: ${TABLE}.integration_category ;;
    description: "The category of the integration.
    Can be one of: `ats`, `accounting`, `calendar`, `company communications`, `equity`, `expense management`, `hris`, `sso` or `unknown`."
  }

  dimension: sync_status {
    type: string
    sql: ${TABLE}.sync_status ;;
    description: "Status of the sync. Can be `sync_completed` or `sync_failed`."
  }

  dimension: sync_item {
    type: string
    sql: ${TABLE}.sync_item ;;
    description: "Item of the sync. e.g. `bill`, `payslip`, `time_off` etc."
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}.error_message ;;
    description: "The error message if the sync results in an error. "
  }

  dimension: error_type {
    type: string
    sql: ${TABLE}.error_type ;;
    description: "Type of error based on error message content."
  }

  dimension: error_category {
    type: string
    sql: ${TABLE}.error_category ;;
    description: "Categorizes errors for GP and accounting errors as follows:
    - 'client preventable error': errors caused by incomplete or incorrect client-provided data or configurations.
    - 'product preventable error': system-related errors, fixable through product enhancements.
    - 'undefined error': ambiguous errors.
    - 'uncategorized': unclassified errors."
  }

  dimension: is_synced {
    type: yesno
    sql: ${TABLE}.is_synced ;;
    description: "True if the sync is successful."
  }

  dimension: is_error {
    type: yesno
    sql: ${TABLE}.is_error ;;
    description: "True if the sync is error."
  }

  dimension: is_gp_resource {
    type: yesno
    sql: ${TABLE}.is_gp_resource ;;
    description: "True if sync is associated with GP (global payroll)."
  }

  dimension: is_invoice {
    type: yesno
    sql: ${TABLE}.is_invoice ;;
    description: "True if sync is associated with invoice."
  }

  dimension: is_gl {
    type: yesno
    sql: ${TABLE}.is_gl ;;
    description: "True if sync is associated with GL (General Ledger). General Ledger is a complete record of all the financial transactions of a business, organized by accounts. Deel allows clients to set up a GL from an approved payroll."
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}.is_deleted ;;
    description: "The boolean flagging rows that were deleted or the past versions of the rows changed in the source system."
  }

  dimension: has_solution {
    type: yesno
    sql: ${TABLE}.has_solution ;;
    description: "Flags if the sync error has a suggested solution."
  }

  dimension_group: sync_created_at {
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
    sql: ${TABLE}.sync_created_at ;;
    description: "The timestamp when the row was created."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_sync_attempts {
    type: count
    description: "Count number of sync attempts"
    drill_fields: [detail*]
  }

  measure: count_sync_errors {
    type: count
    description: "Count number of sync errors"
    filters: [is_error: "yes"]
    drill_fields: [detail*]
  }

  measure: count_unique_employee {
    type: count_distinct
    description: "Count unique employees"
    sql: ${external_employee_id} ;;
    drill_fields: [detail*]
  }

  measure: count_legal_entity_id {
    type: count_distinct
    description: "Count unique legal entities"
    sql: ${legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: count_contract_id {
    type: count_distinct
    description: "Count unique contract id"
    sql: ${contract_id} ;;
    drill_fields: [detail*]
  }


  measure: number_of_integrations_with_sync_attempts {
    group_label: "Count integrations"
    description: "count unique integrations sync attempts"
    type: count_distinct
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: number_of_integrations_synced {
    group_label: "Count integrations"
    type: count_distinct
    description: "count unique integrations with succesful syncs"
    filters: [is_error: "no"]
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: number_of_integrations_with_sync_errors {
    group_label: "Count integrations"
    type: count_distinct
    description: "count unique integrations with sync errors"
    filters: [is_error: "yes"]
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: count_orgs_with_sync_attempts {
    group_label: "Count organizations"
    type: count_distinct
    description: "count unique organizations with sync attempts"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_orgs_with_succesful_sync {
    group_label: "Count organizations"
    type: count_distinct
    description: "count unique organizations with successful syncs"
    filters: [is_error: "no"]
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_orgs_with_sync_errors {
    group_label: "Count organizations"
    type: count_distinct
    description: "count unique organizations with sync errors"
    filters: [is_error: "yes"]
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: avg_error_per_integration {
    group_label: "Sync error rate"
    type: number
    description: "Number of sync errors per integrations with sync attempts"
    value_format_name: "decimal_2"
    sql: iff(${number_of_integrations_with_sync_attempts} > 0, ${count_sync_errors}/${number_of_integrations_with_sync_attempts}, NULL);;
    drill_fields: [detail*]
  }

  measure: avg_error_per_successful_integration {
    group_label: "Sync error rate"
    type: number
    description: "Number of sync errors per successful integrations"
    value_format_name: "decimal_2"
    sql: iff(${number_of_integrations_synced} > 0, ${count_sync_errors}/${number_of_integrations_synced}, NULL);;
    drill_fields: [detail*]
  }

  measure: perc_syncs_with_error {
    group_label: "Sync error rate"
    type: number
    description: "Number of sync with errors"
    value_format_name: "percent_1"
    sql: iff(${count_sync_attempts} > 0, ${count_sync_errors}/${count_sync_attempts}, NULL);;
    drill_fields: [detail*]
  }

  #}

}
