view: deel_customer_h1_b_activity {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_customer_h1_b_activity
        -- if prod -- analytics.dbt_mobility.deel_customer_h1_b_activity
    ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: csm {
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: csm_email {
    type: string
    sql: ${TABLE}."CSM_EMAIL" ;;
  }

  dimension: csm_id {
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: legal_company_name_clean {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME_CLEAN" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: total_h1_b_approvals {
    type: number
    sql: ${TABLE}."TOTAL_H1B_APPROVALS" ;;
  }

  dimension: website {
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  measure: count {
    type: count
    drill_fields: [account_name]
  }
}
