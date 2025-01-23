view: master_country_teams {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.master_country_teams
    -- if prod -- analytics.data_internal.master_country_teams
    ;;

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}."COUNTRY_NAME" ;;
  }

  dimension: mobility_regional_lead {
    type: string
    sql: ${TABLE}."MOBILITY_REGIONAL_LEAD" ;;
  }

  dimension: mobility_specialists {
    type: string
    sql: ${TABLE}."MOBILITY_SPECIALISTS" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: row_id {
    type: number
    sql: ${TABLE}."ROW_ID" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: visa_immigration_assessment {
    type: string
    sql: ${TABLE}."VISA_IMMIGRATION_ASSESSMENT" ;;
  }

  dimension: prm_back_up {
    type: string
    sql: ${TABLE}."PRM_BACK_UP" ;;
  }

  dimension: hrx_country_owners {
    type: string
    sql: ${TABLE}."HRX_COUNTRY_OWNERS" ;;
  }

  dimension: fintech_owners {
    type: string
    sql: ${TABLE}."FINTECH_OWNERS" ;;
  }

  dimension: cfm {
    type: string
    sql: ${TABLE}."CFM" ;;
  }

  dimension: hrx_regional_team_lead {
    type: string
    sql: ${TABLE}."HRX_REGIONAL_TEAM_LEAD_" ;;
  }

  dimension: fintech_backup {
    type: string
    sql: ${TABLE}."FINTECH_BACKUP_" ;;
  }

  dimension: legal_commercial {
    type: string
    sql: ${TABLE}."LEGAL_COMMERCIAL_" ;;
  }

  dimension: treasury_owners {
    type: string
    sql: ${TABLE}."TREASURY_OWNERS_" ;;
  }


  dimension: payroll_team_lead {
    type: string
    sql: ${TABLE}."PAYROLL_TEAM_LEAD_" ;;
  }

  dimension: treasury_backup {
    type: string
    sql: ${TABLE}."TREASURY_BACKUP_" ;;
  }

  dimension: legal_employment_contractors {
    type: string
    sql: ${TABLE}."LEGAL_EMPLOYMENT_CONTRACTORS_" ;;
  }

  dimension: support_country_specialist_back_up {
    type: string
    sql: ${TABLE}."SUPPORT_COUNTRY_SPECIALIST_BACK_UP_" ;;
  }

  dimension: mobility_invoicing {
    type: string
    sql: ${TABLE}."MOBILITY_INVOICING_" ;;
  }

  dimension: mobility_specialists_backup {
    type: string
    sql: ${TABLE}."MOBILITY_SPECIALISTS_BACKUP_" ;;
  }

  dimension: visa_immigration_assessment_back_up {
    type: string
    sql: ${TABLE}."VISA_IMMIGRATION_ASSESSMENT_BACK_UP_" ;;
  }

  dimension: payroll_regional_lead {
    type: string
    sql: ${TABLE}."PAYROLL_REGIONAL_LEAD" ;;
  }

  measure: count {
    type: count
    drill_fields: [country_name]
  }
}
