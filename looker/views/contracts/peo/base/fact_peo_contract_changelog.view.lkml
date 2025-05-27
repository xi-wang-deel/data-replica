view: fact_peo_contract_changelog {
  sql_table_name:
   -- if dev -- dev_analytics.peo.fact_peo_contract_changelog
   -- if prod -- analytics.peo.fact_peo_contract_changelog
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:09/06/24;;
## Updated date:09/06/24;;
## Description:'Table consolidating changes made to PEO Contracts. As of 2024-09-05, this model only includes changes to: Address, State, Prism Contract Status, and Job Title. Note that Address and State are retrieved from the HRIS Profile linked to the contract, not the contract itself.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for contract field change"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract that changed"
  }

  dimension: field_changed {
    type: string
    sql: ${TABLE}.field_changed ;;
    description: "Name of field changed"
  }

  dimension: previous_prism_contract_status {
    type: string
    sql: ${TABLE}.previous_prism_contract_status ;;
    description: "Previous value of Status"
  }

  dimension: new_prism_contract_status {
    type: string
    sql: ${TABLE}.new_prism_contract_status ;;
    description: ""
  }

  dimension: previous_job_title {
    type: string
    sql: ${TABLE}.previous_job_title ;;
    description: "Previous value of Job Title"
  }

  dimension: new_job_title {
    type: string
    sql: ${TABLE}.new_job_title ;;
    description: "New value of Job Title"
  }

  dimension: previous_address {
    type: string
    sql: ${TABLE}.previous_address ;;
    description: "Previous value of Address"
  }

  dimension: new_address {
    type: string
    sql: ${TABLE}.new_address ;;
    description: "New value of Address"
  }

  dimension: previous_state {
    type: string
    sql: ${TABLE}.previous_state ;;
    description: "Previous value of State"
  }

  dimension: new_state {
    type: string
    sql: ${TABLE}.new_state ;;
    description: "New value of State"
  }

  dimension: previous_first_name {
    type: string
    sql: ${TABLE}.previous_first_name ;;
    description: "Previous value of First Name"
  }

  dimension: new_first_name {
    type: string
    sql: ${TABLE}.new_first_name ;;
    description: "New value of First Name"
  }

  dimension: previous_last_name {
    type: string
    sql: ${TABLE}.previous_last_name ;;
    description: "Previous value of Last Name"
  }

  dimension: new_last_name {
    type: string
    sql: ${TABLE}.new_last_name ;;
    description: "New value of Last Name"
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
    description: "Timestamp when field was updated"
  }

#}

}
