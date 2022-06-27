view: fact_ex_audit_onboarding_actions {
  sql_table_name: "DBT_EOR"."FACT_EX_AUDIT_ONBOARDING_ACTIONS"
    ;;

  dimension: action_type {
    type: string
    sql: ${TABLE}."ACTION_TYPE" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: new_contract_status {
    type: string
    sql: ${TABLE}."NEW_CONTRACT_STATUS" ;;
  }

  dimension: new_country_specific_check_items_done {
    type: yesno
    sql: ${TABLE}."NEW_COUNTRY_SPECIFIC_CHECK_ITEMS_DONE" ;;
  }

  dimension: old_contract_status {
    type: string
    sql: ${TABLE}."OLD_CONTRACT_STATUS" ;;
  }

  dimension: old_country_specific_check_items_done {
    type: yesno
    sql: ${TABLE}."OLD_COUNTRY_SPECIFIC_CHECK_ITEMS_DONE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}."USER_EMAIL" ;;
  }


  dimension: compound_primary_key {
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."USER_EMAIL" || '-' ||  ${TABLE}."CONTRACT_ID" || '-' ||${TABLE}."UPDATED_AT" || '-' || ${TABLE}."NEW_CONTRACT_STATUS" ;;
  }

  measure: count {
    type: count
    drill_fields: [contracts.admin_dash_link, contract_id, action_type, updated_time, user_email]
  }
}
