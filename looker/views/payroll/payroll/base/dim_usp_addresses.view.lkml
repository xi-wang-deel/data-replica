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
## Created date: 07/08/25;;
## Updated date: 07/08/25;;
## Description: 'Table with all addresses for USP contracts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: employment_id {
    primary_key: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.employment_id ;;
    description: "Reference to employment.employments table"
  }

  dimension: employee_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.employee_id ;;
    description: "Reference to employee model"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables."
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

  dimension: payroll_settings_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_settings_id ;;
    description: "The ACTIVE payroll settings for which the employment is tied to"
  }

  dimension: contract_country {
    type: string
    group_label: "Contract Address"
    sql: ${TABLE}.contract_country ;;
    description: "The country of the contract address"
  }

  dimension: home_country {
    type: string
    group_label: "Home Address"
    sql: ${TABLE}.home_country ;;
    description: "The home country of the contract"
  }

  dimension: work_location_physical_country {
    type: string
    group_label: "Work Location Physical Address"
    sql: ${TABLE}.work_location_physical_country ;;
    description: "The work location country of the contract"
  }

  dimension: work_country {
    type: string
    group_label: "Work Address"
    sql: ${TABLE}.work_country ;;
    description: "The work country of the contract"
  }

  dimension: contract_state {
    type: string
    group_label: "Contract Address"
    sql: ${TABLE}.contract_state ;;
    description: "The state of the contract address"
  }

  dimension: home_state {
    type: string
    group_label: "Home Address"
    sql: ${TABLE}.home_state ;;
    description: "The home state of the contract"
  }

  dimension: work_location_physical_state {
    type: string
    group_label: "Work Location Physical Address"
    sql: ${TABLE}.work_location_physical_state ;;
    description: "The work location state of the contract"
  }

  dimension: work_state {
    type: string
    group_label: "Work Address"
    sql: ${TABLE}.work_state ;;
    description: "The work state of the contract"
  }

  dimension: contract_city {
    type: string
    group_label: "Contract Address"
    sql: ${TABLE}.contract_city ;;
    description: "The city of the contract address"
  }

  dimension: home_city {
    type: string
    group_label: "Home Address"
    sql: ${TABLE}.home_city ;;
    description: "The home city of the contract"
  }

  dimension: work_location_physical_city {
    type: string
    group_label: "Work Location Physical Address"
    sql: ${TABLE}.work_location_physical_city ;;
    description: "The work location city of the contract"
  }

  dimension: work_city {
    type: string
    group_label: "Work Address"
    sql: ${TABLE}.work_city ;;
    description: "The work city of the contract"
  }

  dimension: contract_street {
    type: string
    group_label: "Contract Address"
    sql: ${TABLE}.contract_street ;;
    description: "The street of the contract address"
  }

  dimension: home_street {
    type: string
    group_label: "Home Address"
    sql: ${TABLE}.home_street ;;
    description: "The home street of the contract"
  }

  dimension: work_location_physical_street {
    type: string
    group_label: "Work Location Physical Address"
    sql: ${TABLE}.work_location_physical_street ;;
    description: "The work location street of the contract"
  }

  dimension: work_street {
    type: string
    group_label: "Work Address"
    sql: ${TABLE}.work_street ;;
    description: "The work street of the contract"
  }

  dimension: contract_zip {
    type: string
    group_label: "Contract Address"
    sql: ${TABLE}.contract_zip ;;
    description: "The postal code/zip of the contract address"
  }

  dimension: home_zip {
    type: string
    group_label: "Home Address"
    sql: ${TABLE}.home_zip ;;
    description: "The home postal code/zip of the contract"
  }

  dimension: work_location_physical_zip {
    type: string
    group_label: "Work Location Physical Address"
    sql: ${TABLE}.work_location_physical_zip ;;
    description: "The work location postal code/zip of the contract"
  }

  dimension: work_zip {
    type: string
    group_label: "Work Address"
    sql: ${TABLE}.work_zip ;;
    description: "The work postal code/zip of the contract"
  }

  dimension: full_contract_address {
    type: string
    group_label: "Contract Address"
    sql: ${TABLE}.full_contract_address ;;
    description: "Full contract address of the contract"
  }

  dimension: full_home_address {
    type: string
    group_label: "Home Address"
    sql: ${TABLE}.full_home_address ;;
    description: "Full home address of the contract"
  }

  dimension: full_work_location_physical_address {
    type: string
    group_label: "Work Location Physical Address"
    sql: ${TABLE}.full_work_location_physical_address ;;
    description: "Full work location address of the contract"
  }

  dimension: full_work_address {
    type: string
    group_label: "Work Address"
    sql: ${TABLE}.full_work_address ;;
    description: "Full work address of the contract"
  }

  dimension: state_jurisdiction {
    type: string
    group_label: "Jurisdiction Tax Fields"
    sql: ${TABLE}.state_jurisdiction ;;
    description: "the state/province level tax jurisdiction of the location"
  }

  dimension: local_jurisdiction {
    type: string
    group_label: "Jurisdiction Tax Fields"
    sql: ${TABLE}.local_jurisdiction ;;
    description: "the city/district level tax jurisdiction"
  }

  dimension: is_wfh {
    type: yesno
    group_label: "Boolean Flags"
    sql: ${TABLE}.is_wfh ;;
    description: "Boolean indicating Work-from-home location"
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
