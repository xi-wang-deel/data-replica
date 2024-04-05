view: rpt_prm_workload {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.rpt_prm_workload
    -- if prod -- analytics.dbt_product.rpt_prm_workload
    ;;
  dimension: date_country_key {
    type: string
    primary_key: yes
    hidden: yes
    description: "surrogate key generated using country name and date month"
    sql: ${TABLE}."DATE_COUNTRY_KEY" ;;
  }
  dimension: avg_l3_csat_score_positive {
    type: number
    description: "Average of 4 and 5 CSAT tickets, divided by the total number of tickets"
    value_format_name: decimal_2
    sql: ${TABLE}.avg_l3_csat_score_positive ;;
  }
  dimension: count_gp_active_contracts {
    type: number
    description: "Volume of global payroll contracts"
    sql: ${TABLE}."COUNT_GP_ACTIVE_CONTRACTS" ;;
  }
  dimension: count_gp_active_entities {
    type: number
    description: "Volume of global payroll Entities"
    sql: ${TABLE}."COUNT_GP_ACTIVE_ENTITIES" ;;
  }
  dimension: count_gp_employees_onboarding {
    type: number
    description: "Volume of global payroll employees onboarding"
    sql: ${TABLE}."COUNT_GP_EMPLOYEES_ONBOARDING" ;;
  }
  dimension: count_gp_organization_onboarding {
    type: number
    description: "Volume of global payroll entities onboarding"
    sql: ${TABLE}."COUNT_GP_ORGANIZATION_ONBOARDING" ;;
  }
  dimension: count_monthly_zd_tickets {
    type: number
    description: "Volume of zendesk tickets"
    sql: ${TABLE}."COUNT_MONTHLY_ZD_TICKETS" ;;
  }
  dimension: count_of_eors {
    type: number
    description: "Volume of EORs"
    sql: ${TABLE}."COUNT_OF_EORS" ;;
  }
  dimension: count_prm {
    type: number
    description: "Number of PRM for each country"
    sql: ${TABLE}."COUNT_PRM" ;;
  }
  dimension: count_zd_sla_tpt_breaches {
    type: number
    description: "Volume of TPT breachs in zendesk tickets"
    sql: ${TABLE}."COUNT_ZD_SLA_TPT_BREACHES" ;;
  }
  dimension: country_code {
    type: string
    description: "2 letter country code"
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }
  dimension: country_name {
    type: string
    description: "Country name, string literal"
    sql: ${TABLE}."COUNTRY_NAME" ;;
  }
  dimension_group: date_month {
    type: time
    description: "The reference date for each metric, to be able to check historical data"
    label: "Ref_"
    timeframes: [month]
    sql: ${TABLE}."DATE_MONTH" ;;
  }
  dimension: icp_country_status {
    type: string
    description: "If the payment is Self processing or ICP processing"
    sql: ${TABLE}."ICP_COUNTRY_STATUS" ;;
  }
  dimension: is_l2_country_pods {
    type: yesno
    description: "If the ticket processing for the country pods is true or false"
    sql: ${TABLE}."IS_L2_COUNTRY_PODS" ;;
  }
  dimension: monthly_off_cycles_count {
    type: number
    description: "Volume of off cycles tickets"
    sql: ${TABLE}."MONTHLY_OFF_CYCLES_COUNT" ;;
  }
  dimension: payroll_regional_lead_email {
    type: string
    description: "contact email address of payroll regional lead"
    sql: ${TABLE}."PAYROLL_REGIONAL_LEAD_EMAIL" ;;
  }
  measure: count {
    type: count
    drill_fields: [country_name]
  }
}
