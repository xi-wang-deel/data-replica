view: data_changes_management_logs {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.data_changes_management_logs
    -- if prod -- analytics.payroll.data_changes_management_logs
    ;;

##################
#---VIEW ADMIN---#
##################

# Owner: Joao Ducatti
# Created date: 2023-04-07
# Updated date: 2023-10-05
# Description: This view contain data about data changes in management tables. It should be used to understand the volume of data changes about employees


##################
#---PARAMETERS---#
##################

############
#---SETS---#
############

  set: detail_data_change {
    fields: [
      data_changed_in_table,
      legal_entity_name,
      status,
      is_integrated_api
    ]
  }

##################
#---DIMENSIONS---#
##################

  dimension: change_log_id {
    primary_key: yes
    description: "Unique identifier for each change log"
    type: string
    sql: ${TABLE}."CHANGE_LOG_ID" ;;
  }

  dimension_group: created {
    type: time
    description: "Time at which change log created"
    timeframes: [raw,time,date,week,month,quarter,year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: audit_clk {
    type: time
    description: "Wall clock time at which audited event's trigger call occurred"
    timeframes: [raw,time,date,week,month,quarter,year]
    sql: CAST(${TABLE}."AUDIT_CLK_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: synced_at {
    type: time
    description: "Time at which user synced the change log"
    timeframes: [raw,time,date,week,month,quarter,year]
    sql: CAST(${TABLE}.synced_at AS TIMESTAMP_NTZ) ;;
  }

  dimension: sync_user_id {
    type: string
    description: "User id who synced the change log"
    sql: ${TABLE}."SYNC_USER_ID" ;;
  }

  dimension: data_point_id {
    type: string
    description: "Identifier of data point in the table"
    sql: ${TABLE}."DATA_POINT_ID" ;;
  }

  dimension: employee_contract_oid {
    type: string
    sql: ${TABLE}."EMPLOYEE_CONTRACT_OID" ;;
  }

  dimension: employment_country_code {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY_CODE" ;;
  }

  dimension: status {
    type: string
    description: "Status of the change log"
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: data_point_name {
    type: string
    description: "The name of attribute that had the value changed. The name of the attribute that has had its value changed. Each attribute is a dimension of a database"
    sql: ${TABLE}."DATA_POINT_NAME" ;;
  }

  dimension: schema_name {
    type: string
    description: "The name of schema that had the value changed"
    sql: ${TABLE}.schema_name ;;
  }

  dimension: data_point_full_path {
    type: string
    description: "Full path name that had the value changed"
    sql: ${TABLE}.data_point_full_path ;;
  }

  dimension: data_changed_in_table {
    type: string
    description: "Identify the table name where the data changed"
    sql: ${TABLE}."DATA_CHANGED_IN_TABLE" ;;
  }

  dimension: vendor {
    type: string
    description: "Name of the payroll vendor"
    sql: ${TABLE}.vendor ;;
  }

  dimension: is_payspace_active {
    type: yesno
    description: "TRUE for payspace vendor"
    sql: iff(${vendor} = 'PAYSPACE', true, false) ;;
  }

  dimension: is_checked_by_prm {
    type: yesno
    description: "Determines if PRM checked new values of such a record"
    sql: ${TABLE}."IS_CHECKED_BY_PRM" ;;
  }

  dimension: is_integrated_api {
    type: yesno
    description: "Boolean field to identify if the employee data change was done by API"
    sql: ${TABLE}."IS_INTEGRATED_API" ;;
  }

  dimension: is_important {
    type: yesno
    description: "Determines if we should highlight the record on the frontend"
    sql: ${TABLE}."IS_IMPORTANT" ;;
  }

  dimension: legal_entity_id {
    description: "Employee legal entity identifier"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: old_value {
    type: string
    description: "Previous value of the updated data_point"
    sql: ${TABLE}.old_value ;;
  }

  dimension: new_value {
    type: string
    description: "Current value of the updated data_point"
    sql: ${TABLE}.new_value ;;
  }

  dimension: employee_legal_name {
    type: string
    description: "Employee legal name"
    sql: ${TABLE}.employee_legal_name ;;
  }

  dimension_group: effective_at {
    type: time
    description: "Time when change log will be valid - when changes will be realized"
    timeframes: [raw,time,date,week,month,quarter,year]
    sql: ${TABLE}.effective_at ;;
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################


#################
#--- MEASURES ---#
#################

  measure: count {
    type: count
    description: "Count of total data changes in management log"
    drill_fields: [detail_data_change*]
  }

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

}
