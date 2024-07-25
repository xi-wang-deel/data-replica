view: fact_hris_data_quality_checks {
  sql_table_name:
   -- if dev -- people_analytics.dbt_employees.fact_hris_data_quality_checks
   -- if prod -- people_analytics.dbt_employees.fact_hris_data_quality_checks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:06/26/24;;
## Updated date:07/15/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key of hris_profile_id, contract_oid and data_check_name fields."
  }

  dimension: worker_id {
    type: string
    sql: ${TABLE}.worker_id ;;
    description: "The profile id of a worker on Deel HRIS."
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "The contract oid."
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name."
  }

  dimension: is_worker_active {
    type: yesno
    sql: ${TABLE}.is_worker_active ;;
    description: "Boolean indicating if the worker is active. Checks if they have already started and didn't terminate yet."
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "The main type of the contract, one of these values ('ic', 'gp', 'eor', 'hris', 'cmod')"
  }

  dimension: data_check_name {
    type: string
    sql: ${TABLE}.data_check_name ;;
    description: "Standardized name of the quality check. It is the concatenation of the column being checked and '_check' on end"
  }

  dimension: ssot_value {
    type: string
    sql: ${TABLE}.ssot_value ;;
    description: "The value on the SSOT Spreadsheet source of the column being checked"
  }

  dimension: hris_value {
    type: string
    sql: ${TABLE}.hris_value ;;
    description: "The value on the Deel HRIS source of the column being checked"
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to."
  }

  dimension: hris_start_date {
    type: date
    sql: ${TABLE}.hris_start_date ;;
    description: "The start date related to the contract on Deel HRIS."
  }

  dimension: ssot_is_null {
    type: yesno
    sql: ${TABLE}.ssot_is_null ;;
    description: "Boolean indicating if the value on the SSOT Spreadsheet source is null"
  }

  dimension: hris_is_null {
    type: yesno
    sql: ${TABLE}.hris_is_null ;;
    description: "Boolean indicating if the value on the Deel HRIS source is null"
  }

  dimension: checked_at {
    type: string
    sql: ${TABLE}.checked_at ;;
    description: "The minimum value between Deel HRIS table build time and SSOT Spreadsheet last refresh"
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

#}

}
