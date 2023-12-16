view: fact_gp_organization {
  sql_table_name: "DBT_PAYROLL"."FACT_GP_ORGANIZATION" ;;

  dimension_group: first_payroll_cycle_generated {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PAYROLL_CYCLE_GENERATED_AT" ;;
  }
  dimension_group: first_payroll_cycle_completed {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PAYROLL_CYCLE_COMPLETED_AT" ;;
  }
  dimension_group: gp_msa_uploaded {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."GP_MSA_UPLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: first_started_onboarding_at {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_STARTED_ONBOARDING_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: time_to_onboard_client_days {
    type: number
    group_label: "GP Payroll Dimensions"
    sql: ${TABLE}."TIME_TO_ONBOARD_CLIENT_DAYS" ;;
  }
  dimension: time_to_onboard_client_days_new {
    type: number
    group_label: "GP Payroll Dimensions"
    sql: ${TABLE}."TIME_TO_ONBOARD_CLIENT_DAYS_NEW" ;;
  }
  measure: count {
    type: count
  }

  set: drill_down_set {
    fields: [organization_id, dim_organization.company_name, dim_organization.admin_org_link, dim_organization.global_payroll_last_enabled_date]
  }
}
