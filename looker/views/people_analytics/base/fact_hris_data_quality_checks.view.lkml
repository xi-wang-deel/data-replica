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
## Updated date:08/09/24;;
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
    description: "The ID of the worker, referred on HRIS model"
  }

  dimension: ssot_email {
    type: string
    sql: ${TABLE}.ssot_email ;;
    description: "The email of the worker on SSOT spreadsheet"
  }

  dimension: hris_email {
    type: string
    sql: ${TABLE}.hris_email ;;
    description: "The email of the worker on HRIS model"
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

  dimension: is_ssot_null {
    type: yesno
    sql: ${TABLE}.is_ssot_null ;;
    description: "Boolean indicating if the entry in SSOT is null"
  }

  dimension: is_hris_null {
    type: yesno
    sql: ${TABLE}.is_hris_null ;;
    description: "Boolean indicating if the entry in HRIS is null"
  }

  dimension: is_unique_null {
    type: yesno
    sql: ${TABLE}.is_unique_null ;;
    description: "Boolean indicating if there is an exclusive null entry between SSOT and HRIS"
  }

  dimension: is_entry_equal {
    type: yesno
    sql: ${TABLE}.is_entry_equal ;;
    description: "Boolean indicating if the entries in both SSOT and HRIS are equal. It doesn't evaluate if the entry is wrong or not"
  }

  dimension: is_entry_wrong {
    type: yesno
    sql: ${TABLE}.is_entry_wrong ;;
    description: "Boolean indicating if the entry is wrong accordingly with the conditions written for said column"
  }

  dimension: is_column_nullable {
    type: yesno
    sql: ${TABLE}.is_column_nullable ;;
    description: "Boolean indicating if the entry for that column can be null, i.e. a null entry will not necessarily set the entry as wrong"
  }

  dimension: column_name {
    type: string
    sql: ${TABLE}.column_name ;;
    description: "Name of the column being checked. The name will be referring to the SSOT spreadsheet column name"
  }

  dimension: hris_count {
    type: number
    sql: ${TABLE}.hris_count ;;
    description: "The count of non-null values in HRIS for the column being checked"
  }

  dimension: hris_null_count {
    type: number
    sql: ${TABLE}.hris_null_count ;;
    description: "The count of null values in HRIS for the column being checked"
  }

  dimension: ssot_count {
    type: number
    sql: ${TABLE}.ssot_count ;;
    description: "The count of non-null values in SSOT for the column being checked"
  }

  dimension: ssot_null_count {
    type: number
    sql: ${TABLE}.ssot_null_count ;;
    description: "The count of null values in SSOT for the column being checked"
  }

  dimension: matching_entry_count {
    type: number
    sql: ${TABLE}.matching_entry_count ;;
    description: "The total number of matching (equal) entries for the column being checked"
  }

  dimension: unmatching_entry_count {
    type: number
    sql: ${TABLE}.unmatching_entry_count ;;
    description: "The total number of unmatching (not equal) entries for the column being checked"
  }

  dimension: correct_data_count {
    type: number
    sql: ${TABLE}.correct_data_count ;;
    description: "The total number of correct (accordingly to the conditions written for the column) entries for the column being checked"
  }

  dimension: wrong_data_count {
    type: number
    sql: ${TABLE}.wrong_data_count ;;
    description: "The total number of wrong (accordingly to the conditions written for the column) entries for the column being checked"
  }

  dimension: correct_data_pct {
    type: number
    sql: ${TABLE}.correct_data_pct ;;
    description: "The percentage of correct data divided by total data"
  }

  dimension: matching_data_pct {
    type: number
    sql: ${TABLE}.matching_data_pct ;;
    description: "The percentage of matching data divided by total data"
  }

  dimension_group: checked_at {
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

  measure: hris_count_measure {
    type: sum_distinct
    sql_distinct_key: ${hris_count} ;;
    sql: ${column_name} ;;
  }

  measure: hris_null_count_measure {
    type: sum_distinct
    sql_distinct_key: ${hris_null_count} ;;
    sql: ${column_name} ;;
  }

  measure: ssot_null_count_measure {
    type: sum_distinct
    sql_distinct_key: ${ssot_null_count} ;;
    sql: ${column_name} ;;
  }
  
  measure: ssot_count_measure {
    type: sum_distinct
    sql_distinct_key: ${ssot_count} ;;
    sql: ${column_name} ;;
  }

  measure: matching_entry_count_measure {
    type: sum_distinct
    sql_distinct_key: ${matching_entry_count} ;;
    sql: ${column_name} ;;
  }

  measure: unmatching_entry_count_measure {
    type: sum_distinct
    sql_distinct_key: ${unmatching_entry_count} ;;
    sql: ${column_name} ;;
  }

  measure: correct_data_count_measure {
    type: sum_distinct
    sql_distinct_key: ${correct_data_count} ;;
    sql: ${column_name} ;;
  }

  measure: wrong_data_count_measure {
    type: sum_distinct
    sql_distinct_key: ${wrong_data_count} ;;
    sql: ${column_name} ;;
  }

  measure: correct_data_pct_measure {
    type: sum_distinct
    sql_distinct_key: ${correct_data_pct} ;;
    sql: ${column_name} ;;
  }

  measure: matching_data_pct_measure {
    type: sum_distinct
    sql_distinct_key: ${matching_data_pct} ;;
    sql: ${column_name} ;;
  }

#}

}
