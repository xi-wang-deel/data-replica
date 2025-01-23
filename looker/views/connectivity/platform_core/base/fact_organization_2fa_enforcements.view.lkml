view: fact_organization_2fa_enforcements {
  sql_table_name:
    -- if dev -- dev_analytics.platform.fact_organization_2fa_enforcements
    -- if prod -- analytics.platform.fact_organization_2fa_enforcements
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

  dimension: is_2fa_enforced {
    type: yesno
    description: "Indicates if 2FA is enforced"
    sql: ${TABLE}."IS_2FA_ENFORCED" ;;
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

  dimension_group: role_setting_updated {
    type: time
    description: "Timestamp when the role setting was updated"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ROLE_SETTING_UPDATED_AT" ;;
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
