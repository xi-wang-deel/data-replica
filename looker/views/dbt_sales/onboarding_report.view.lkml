view: onboarding_report_test {
  sql_table_name: "DBT_SALES"."ONBOARDING_REPORT"
    ;;

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: opportunity_owner {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension: is_organization_created {
    type: yesno
    sql: ${TABLE}."IS_ORGANIZATION_CREATED" ;;
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }

  dimension: client_name {
    type: string
    sql: ${TABLE}."CLIENT_NAME" ;;
  }

  dimension: client_email {
    type: string
    sql: ${TABLE}."CLIENT_EMAIL" ;;
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: org_created_at {
    type: date
    sql: ${TABLE}."ORG_CREATED_AT" ;;
  }

  dimension: is_payment_method_created {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_METHOD_CREATED" ;;
  }

  dimension: ct_contracts_created {
    type: number
    sql: ${TABLE}."CT_CONTRACTS_CREATED" ;;
  }

  dimension: ct_contracts_signed_by_client {
    type: number
    sql: ${TABLE}."CT_CONTRACTS_SIGNED_BY_CLIENT" ;;
  }

  dimension: ct_contracts_signed_by_contractor {
    type: number
    sql: ${TABLE}."CT_CONTRACTS_SIGNED_BY_CONTRACTOR" ;;
  }

  dimension: ct_deposits_paid {
    type: string
    sql: ${TABLE}."CT_DEPOSITS_PAID" ;;
  }

  dimension: ct_first_payment_made {
    type: number
    sql: ${TABLE}."CT_FIRST_PAYMENT_MADE" ;;
  }
}
