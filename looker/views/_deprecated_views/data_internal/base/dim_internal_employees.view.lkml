view: dim_internal_employees {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.dim_internal_employees
    -- if prod -- analytics.data_internal.dim_internal_employees
    ;;

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: contract_type {
    type: string
    description: "Type of contract (payg tasks, time based, etc.)"
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contractor_profile_id {
    type: string
    description: "Link to contractor profile id"
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: country {
    type: string
    description: "Contract country"
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension_group: created_at {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    description: "Contract creation date"
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: employee_name {
    type: string
    description: "Contract(or) Name"
    sql: ${TABLE}."EMPLOYEE_NAME" ;;
  }

  dimension: entity_name {
    type: string
    sql: ${TABLE}."ENTITY_NAME" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: status {
    type: string
    description: "Status of the contract. Active contracts has the status 'in_progress'"
    sql: ${TABLE}."STATUS" ;;
  }

}
