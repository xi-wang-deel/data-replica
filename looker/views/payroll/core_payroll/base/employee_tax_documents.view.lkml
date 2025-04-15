access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: employee_tax_documents {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.employee_tax_documents
    -- if prod -- analytics.payroll.employee_tax_documents
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  #{

  ## Owner:Joao Ducatti ;;
  ## Created date: - ;;
  ## Updated date: 07-Feb-2024;;
  ## Description: 'This model is for surfacing the Employee Tax Document data in the Analytics database for EOR, GP, HRIS and PEO contracts';;

  #}


  ##################
  #------SETS------#
  ##################

  #{

  set: detail {
    fields: [employee_tax_document_id, eor_contract_id, client_legal_entity_id, status, country, experience_type, document_type, file ]
  }

  #}


  ##################
  #---DIMENSIONS---#
  ##################


  dimension: employee_tax_document_id {
    primary_key: yes
    group_label: "IDs"
    type: string
    description: "Primary key for each record. ID for each employee tax document"
    sql: ${TABLE}."EMPLOYEE_TAX_DOCUMENT_ID" ;;
  }

  dimension_group: first_approval {
    type: time
    group_label: "Date Field"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      time
    ]
    description: "Timestamp of the employee tax document first approval"
    sql: ${TABLE}."FIRST_APPROVAL_AT" ;;
  }

  dimension_group: last_approval {
    type: time
    group_label: "Date Field"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      time
    ]
    description: "Timestamp of the employee tax document last approval"
    sql: ${TABLE}."LAST_APPROVAL_AT" ;;
  }

  dimension: first_approval_user_id {
    type: string
    group_label: "IDs"
    description: "User ID of the first approval"
    sql: ${TABLE}."FIRST_APPROVAL_USER_ID" ;;
  }

  dimension: last_approval_user_id {
    type: string
    group_label: "IDs"
    description: "User ID of the last approval"
    sql: ${TABLE}."LAST_APPROVAL_USER_ID" ;;
  }

  dimension: client_legal_entity_id {
    type: string
    group_label: "IDs"
    description: "Legal entity ID"
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }

  dimension: country {
    type: string
    group_label: "Tax Document Information"
    map_layer_name: countries
    description: "Country for tax document package"
    sql: ${TABLE}."COUNTRY" ;;
  }

   dimension: contract_oid {
    type: string
    group_label: "IDs"
    description: "Hashed ID for the contract, used on Deel Platform"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension_group: created {
    type: time
    group_label: "Date Field"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      time
    ]
    description: "Date when the tax document was uploaded"
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: document_type {
    type: string
    group_label: "Tax Document Information"
    description: "Type of document"
    sql: ${TABLE}."DOCUMENT_TYPE" ;;
  }

  dimension: eor_contract_id {
    type: string
    group_label: "IDs"
    description: "ID of EOR contracts"
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: hris_contract_id {
    type: string
    group_label: "IDs"
    description: "ID of HRIS contracts"
    sql: ${TABLE}."HRIS_CONTRACT_ID" ;;
  }

  dimension: peo_contract_id {
    type: string
    group_label: "IDs"
    description: "ID of PEO contracts"
    sql: ${TABLE}."PEO_CONTRACT_ID" ;;
  }

  dimension: experience_type {
    type: string
    group_label: "Contract Information"
    description: "Indicates if package is EOR, GP, PEO or HRIS related"
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }

  dimension: file {
    required_access_grants: [can_access_pii_data]
    type: string
    group_label: "Tax Document Information"
    description: "Employee tax document file name"
    sql: ${TABLE}."FILE" ;;
  }

  dimension: gp_contract_id {
    type: string
    group_label: "IDs"
    description: "ID of GP contracts"
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension_group: published {
    type: time
    group_label: "Date Field"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      time
    ]
    description: "Date when the employee tax document was published"
    sql: ${TABLE}."PUBLISHED_AT" ;;
  }

  dimension: published_by {
    type: string
    group_label: "IDs"
    description: "ID of publisher"
    sql: ${TABLE}."PUBLISHED_BY" ;;
  }

  dimension_group: rejected {
    type: time
    group_label: "Date Field"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    description: "Date when the employee tax document was rejected"
    sql: ${TABLE}."REJECTED_AT";;
  }

  dimension: rejected_by_id {
    type: string
    group_label: "IDs"
    description: "ID from those who rejected"
    sql: ${TABLE}."REJECTED_BY_ID" ;;
  }

  dimension: contractor_profile_id {
    type: string
    group_label: "IDs"
    description: "Contractor profile ID. It is the equivalent of EOR employee profile ID but for HRIS, PEO and GP contracts"
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: employee_profile_id {
    type: string
    group_label: "IDs"
    description: "Employee profile ID for EOR contracts"
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: status {
    type: string
    group_label: "Tax Document Information"
    description: "Status of document"
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: tax_document_package_id {
    type: string
    group_label: "IDs"
    description: "ID of tax document package"
    sql: ${TABLE}."TAX_DOCUMENT_PACKAGE_ID" ;;
  }

  dimension_group: updated {
    type: time
    group_label: "Date Field"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    description: "Last date when the employee tax document record was updated"
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: uploader_id {
    type: string
    group_label: "IDs"
    description: "ID for the employee tax document uploader"
    sql: ${TABLE}."UPLOADER_ID" ;;
  }

  dimension: year {
    type: string
    group_label: "Tax Document Information"
    description: "Tax document year reference"
    sql: ${TABLE}."YEAR" ;;
  }

  dimension: count_total_active_peo_contracts {
    hidden: yes
    type: number
    group_label: "Contract Information"
    sql: ${TABLE}."COUNT_TOTAL_ACTIVE_PEO_CONTRACTS" ;;
  }

  dimension: count_total_active_eor_contracts {
    hidden: yes
    type: number
    group_label: "Contract Information"
    sql: ${TABLE}."COUNT_TOTAL_ACTIVE_EOR_CONTRACTS" ;;
  }

  dimension: count_total_active_gp_contracts {
    hidden: yes
    type: number
    group_label: "Contract Information"
    sql: ${TABLE}."COUNT_TOTAL_ACTIVE_GP_CONTRACTS" ;;
  }

  dimension: count_total_active_hris_contracts {
    hidden: yes
    type: number
    group_label: "Contract Information"
    sql: ${TABLE}."COUNT_TOTAL_ACTIVE_HRIS_CONTRACTS" ;;
  }

  dimension: is_active_now {
    type: yesno
    group_label: "Contract Information"
    description: "YES indicates the contract is active in the current calendar date"
    sql: ${TABLE}."IS_ACTIVE_NOW" ;;
  }

  ##################
  #----MEASURES----#
  ##################


  measure: count {
    label: "Count Employee Tax Document"
    type: count
    group_label: "Tax Measure"
    description: "Total count of employee tax documents"
    drill_fields: [detail*]
  }

  measure: count_published {
    type: count
    label: "Count Published Employee Tax Document"
    group_label: "Tax Measure"
    description: "Total count of employee tax documents with status PUBLISHED"
    filters: [status: "PUBLISHED"]
    drill_fields: [detail*]
  }

  measure: count_rejected {
    type: count
    label: "Count Rejected Employee Tax Document"
    group_label: "Tax Measure"
    description: "Total count of employee tax documents with status REJECTED"
    filters: [status: "REJECTED"]
    drill_fields: [detail*]
  }

  measure: count_tax_active_eor_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [experience_type: "EOR", is_active_now: "Yes"]
    label: "Count Active EOR Contracts with Tax"
    group_label: "Contracts with Tax"
    description: "Total count of active EOR contracts with at least one employee tax document uploaded"
    drill_fields: [detail*]
  }

  measure: count_tax_active_gp_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [experience_type: "GP", is_active_now: "Yes"]
    label: "Count Active GP Contracts with Tax"
    group_label: "Contracts with Tax"
    description: "Total count of active GP contracts with at least one employee tax document uploaded"
    drill_fields: [detail*]
  }

  measure: count_tax_active_hris_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [experience_type: "HRIS", is_active_now: "Yes"]
    label: "Count Active HRIS Contracts with Tax"
    group_label: "Contracts with Tax"
    description: "Total count of active HRIS contracts with at least one employee tax document uploaded"
    drill_fields: [detail*]
  }

  measure: count_tax_active_peo_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    filters: [experience_type: "PEO", is_active_now: "Yes"]
    label: "Count Active PEO Contracts with Tax"
    group_label: "Contracts with Tax"
    description: "Total count of active PEO contracts with at least one employee tax document uploaded"
    drill_fields: [detail*]
  }

  measure: total_active_gp_contracts {
    type: average
    label: "Total Active GP contracts"
    group_label: "Total Active Contracts per Country"
    description: "Total count of active GP contracts per country from contracts table"
    sql: ${count_total_active_gp_contracts} ;;
    drill_fields: [detail*]
  }

  measure: total_active_eor_contracts {
    type: average
    label: "Total Active EOR contracts"
    group_label: "Total Active Contracts per Country"
    description: "Total count of active EOR contracts per country from contracts table"
    sql: ${count_total_active_eor_contracts} ;;
    drill_fields: [detail*]
  }

  measure: total_active_hris_contracts {
    type: average
    label: "Total Active HRIS contracts"
    group_label: "Total Active Contracts per Country"
    description: "Total count of active HRIS contracts per countryfrom contracts table"
    sql: ${count_total_active_hris_contracts} ;;
    drill_fields: [detail*]
  }

  measure: total_active_peo_contracts {
    type: average
    label: "Total Active PEO contracts"
    group_label: "Total Active Contracts per Country"
    description: "Total count of active PEO contracts per country from contracts table"
    sql: ${count_total_active_peo_contracts} ;;
    drill_fields: [detail*]
  }

}
