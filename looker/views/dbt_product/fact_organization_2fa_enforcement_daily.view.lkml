view: fact_organization_2fa_enforcement_daily {
  sql_table_name:
  -- if dev -- dev_analytics.platform.fact_organization_2fa_enforcement_daily
  -- if prod -- analytics.platform.fact_organization_2fa_enforcement_daily
  ;;

  dimension: organization_id {
    type: string
    description: "The ID of each organization in the Deel platform"
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: role_id {
    type: string
    description: "ID of the role"
    sql: ${TABLE}."ROLE_ID" ;;
  }

  dimension: role_setting_id {
    type: string
    description: "ID of the role setting"
    sql: ${TABLE}."ROLE_SETTING_ID" ;;
  }

  dimension: role_name {
    type: string
    description: "The name of the role"
    sql: ${TABLE}."ROLE_NAME" ;;
  }

  dimension: role_scope {
    type: string
    description: "Scope of the role"
    sql: ${TABLE}."ROLE_SCOPE" ;;
  }

  dimension_group: role_setting_created {
    type: time
    description: "Timestamp when the role setting was created"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ROLE_SETTING_CREATED_AT" ;;
  }

  dimension_group: valid_from {
    type: time
    description: "Initial timestamp of the period this role setting was valid for"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."VALID_FROM" ;;
  }

  dimension_group: valid_to {
    type: time
    description: "Final timestamp of the period this role setting was valid for. Null if it is still valid"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."VALID_TO" ;;
  }

  dimension_group: reporting {
    type: date
    description: "The date of activity."
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DATE" ;;
  }


##### MEASURES #####
  measure: count_organization_ids {
    type: count_distinct
    description: "Distinct count of Organization ID"
    sql: ${organization_id}  ;;
  }

  measure: count_role_ids {
    type: count_distinct
    description: "Distinct count of Role ID"
    sql: ${role_id}  ;;
  }

  measure: count_role_setting_ids {
    type: count_distinct
    description: "Distinct count of Role Setting ID"
    sql: ${role_setting_id}  ;;
  }
}
