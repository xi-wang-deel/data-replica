view: dim_partnerships_manager {
  sql_table_name: "DBT_SALES"."DIM_PARTNERSHIPS_MANAGER"
    ;;

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: partner_ref_code {
    type: string
    primary_key: yes
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: partnerships_manager {
    type: string
    sql: ${TABLE}."PARTNERSHIPS_MANAGER" ;;
  }

  dimension: partner_channel {
    type: string
    sql: ${TABLE}."PARTNER_CHANNEL" ;;
  }

  dimension: partner_type {
    type: string
    sql: ${TABLE}."PARTNER_TYPE" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: partnership_team_opportunity_id {
    type: string
    sql: ${TABLE}."PARTNERSHIP_TEAM_OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_team_partnership_manager {
    type: string
    sql: ${TABLE}."OPPORTUNITY_TEAM_PARTNERSHIP_MANAGER" ;;
  }

  dimension: account_team_partnership_manager {
    type: string
    sql: ${TABLE}."ACCOUNT_TEAM_PARTNERSHIP_MANAGER" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
