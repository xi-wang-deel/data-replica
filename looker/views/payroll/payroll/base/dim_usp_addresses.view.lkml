view: dim_usp_addresses {
  sql_table_name:
   -- if dev -- dev_analytics.payroll.dim_usp_addresses
   -- if prod -- analytics.payroll.dim_usp_addresses
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 07/09/25;;
## Updated date: 07/09/25;;
## Description: 'Table with all addresses for USP contracts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: "IDs"
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Table PK"
  }

  dimension: employment_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.employment_id ;;
    description: "Reference to employment.employments table"
  }

  dimension: employee_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.employee_id ;;
    description: "FK for employee models"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "FK for contract models"
  }

  dimension: contract_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables."
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Unique ID of the legal entity handling the payroll for this contract"
  }

  dimension: employee_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.employee_address_id ;;
    description: "FK for legal_entity.employee_addresses"
  }

  dimension: contract_address_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_address_id ;;
    description: "FK to int_contract_addresses"
  }

  dimension: contract_country {
    type: string
    group_label: "Contract Address Fields"
    sql: ${TABLE}.contract_country ;;
    description: "The country of the contract address"
  }

  dimension: employee_home_country {
    type: string
    group_label: "Employee Home Address Fields"
    sql: ${TABLE}.employee_home_country ;;
    description: "The country of the employee home address"
  }

  dimension: employee_work_location_physical_country {
    type: string
    group_label: "Employee Work Physical Address Fields"
    sql: ${TABLE}.employee_work_location_physical_country ;;
    description: "The country of the employee work physical location address"
  }

  dimension: employee_work_country {
    type: string
    group_label: "Employee Work Address Fields"
    sql: ${TABLE}.employee_work_country ;;
    description: "The country of the employee work address"
  }

  dimension: contract_state {
    type: string
    group_label: "Contract Address Fields"
    sql: ${TABLE}.contract_state ;;
    description: "The state of the contract address"
  }

  dimension: employee_home_state {
    type: string
    group_label: "Employee Home Address Fields"
    sql: ${TABLE}.employee_home_state ;;
    description: "The state of the employee home address"
  }

  dimension: employee_work_location_physical_state {
    type: string
    group_label: "Employee Work Physical Address Fields"
    sql: ${TABLE}.employee_work_location_physical_state ;;
    description: "The state of the employee work physical location address"
  }

  dimension: employee_work_state {
    type: string
    group_label: "Employee Work Address Fields"
    sql: ${TABLE}.employee_work_state ;;
    description: "The state of the employee work address"
  }

  dimension: contract_city {
    type: string
    group_label: "Contract Address Fields"
    sql: ${TABLE}.contract_city ;;
    description: "The city of the contract address"
  }

  dimension: employee_home_city {
    type: string
    group_label: "Employee Home Address Fields"
    sql: ${TABLE}.employee_home_city ;;
    description: "The city of the employee home address"
  }

  dimension: employee_work_location_physical_city {
    type: string
    group_label: "Employee Work Physical Address Fields"
    sql: ${TABLE}.employee_work_location_physical_city ;;
    description: "The city of the employee work physical location address"
  }

  dimension: employee_work_city {
    type: string
    group_label: "Employee Work Address Fields"
    sql: ${TABLE}.employee_work_city ;;
    description: "The city of the employee work address"
  }

  dimension: contract_street {
    type: string
    group_label: "Contract Address Fields"
    sql: ${TABLE}.contract_street ;;
    description: "The street of the contract address"
  }

  dimension: employee_home_street {
    type: string
    group_label: "Employee Home Address Fields"
    sql: ${TABLE}.employee_home_street ;;
    description: "The street of the employee home address"
  }

  dimension: employee_work_location_physical_street {
    type: string
    group_label: "Employee Work Physical Address Fields"
    sql: ${TABLE}.employee_work_location_physical_street ;;
    description: "The street of the employee work physical location address"
  }

  dimension: employee_work_street {
    type: string
    group_label: "Employee Work Address Fields"
    sql: ${TABLE}.employee_work_street ;;
    description: "The street of the employee work address"
  }

  dimension: contract_zip {
    type: string
    group_label: "Contract Address Fields"
    sql: ${TABLE}.contract_zip ;;
    description: "The postal code of the contract address"
  }

  dimension: employee_home_zip {
    type: string
    group_label: "Employee Home Address Fields"
    sql: ${TABLE}.employee_home_zip ;;
    description: "The postal code of the employee home address"
  }

  dimension: employee_work_location_physical_zip {
    type: string
    group_label: "Employee Work Physical Address Fields"
    sql: ${TABLE}.employee_work_location_physical_zip ;;
    description: "The postal code of the employee work physical location address"
  }

  dimension: employee_work_zip {
    type: string
    group_label: "Employee Work Address Fields"
    sql: ${TABLE}.employee_work_zip ;;
    description: "The postal code of the employee work address"
  }

  dimension: full_contract_address {
    type: string
    group_label: "Contract Address Fields"
    sql: ${TABLE}.full_contract_address ;;
    description: "Full contract address"
  }

  dimension: full_employee_home_address {
    type: string
    group_label: "Employee Home Address Fields"
    sql: ${TABLE}.full_employee_home_address ;;
    description: "Full employee home address"
  }

  dimension: full_employee_work_location_physical_address {
    type: string
    group_label: "Employee Work Physical Address Fields"
    sql: ${TABLE}.full_employee_work_location_physical_address ;;
    description: "Full employee work physical location address"
  }

  dimension: full_employee_work_address {
    type: string
    group_label: "Employee Work Address Fields"
    sql: ${TABLE}.full_employee_work_address ;;
    description: "Full employee work address"
  }

  dimension: employee_state_jurisdiction {
    type: string
    group_label: "Employee Jurisdictions"
    sql: ${TABLE}.employee_state_jurisdiction ;;
    description: "the state/province level tax jurisdiction of the location of the employee"
  }

  dimension: employee_local_jurisdiction {
    type: string
    group_label: "Employee Jurisdictions"
    sql: ${TABLE}.employee_local_jurisdiction ;;
    description: "the city/district level tax jurisdiction of the employee"
  }

  dimension: is_wfh {
    type: yesno
    group_label: "Flags Fields"
    sql: ${TABLE}.is_wfh ;;
    description: "Boolean indicating Work-from-home location"
  }

  dimension: is_employee_address_pending {
    type: yesno
    group_label: "Flags Fields"
    sql: ${TABLE}.is_employee_address_pending ;;
    description: "EmployeeAddress is pending while we are confirming the associated taxes with this combination of work location and home address.
    So only non pending EmployeeAddresses have EmployeeAddressSubjectedTaxes."
  }

  dimension: is_employee_address_active {
    type: yesno
    group_label: "Flags Fields"
    sql: ${TABLE}.is_employee_address_active ;;
    description: "TRUE for active employee address"
  }

  dimension: employee_address_start_date {
    type: date
    group_label: "Employee Address Time Fields"
    sql: ${TABLE}.employee_address_start_date ;;
    description: "Date when work location or home address changed, or employee is hired"
  }

  dimension: employee_address_end_date {
    type: date
    group_label: "Employee Address Time Fields"
    sql: ${TABLE}.employee_address_end_date ;;
    description: "Date when work location or home address changed, or employee is terminated. If null, then employeeAddress is active."
  }

  dimension_group: employee_address_created {
    type: time
    group_label: "Employee Address Time Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employee_address_created_at ;;
    description: "Timestamp of when the employee address record was created"
  }

  dimension_group: employee_address_updated {
    type: time
    group_label: "Employee Address Time Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.employee_address_updated_at ;;
    description: "Last update time of the employee address record"
  }

  dimension_group: contract_address_created {
    type: time
    group_label: "Contract Address Time Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_address_created_at ;;
    description: "Timestamp of when the contract address record was created"
  }

  dimension_group: contract_address_updated {
    type: time
    group_label: "Contract Address Time Fields"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_address_updated_at ;;
    description: "Last update time of the contract address record"
  }

#}

##################
#----MEASURES----#
##################

#{

 measure: count {
   type: count
   label: "Count Contracts/Employments"
 }

#}

}
