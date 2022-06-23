view: churn_and_retention_1mth {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_1MTH_ORG_LEVEL"
    ;;

  # Note this source only contains a number of revenue streams for SaaS focused payments:
        # deelShield
        # eorRevenues
        # eorRevenuesGrid
        # saasFees
        # serviceFees
        # deelPremium

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: CONCAT(${TABLE}."ANALYSED_MONTH", ${TABLE}."ORGANIZATION_ID") ;;
  }

  dimension_group: analysed_month {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  dimension_group: subscription_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SUBSCRIPTION_START" ;;
  }

  dimension: month_since_start {
    type: number
    sql: ${TABLE}."MONTH_SINCE_START" ;;
  }

  dimension: activity_type {
    type: string
    sql: ${TABLE}."ACTIVITY_TYPE" ;;
  }

  dimension: organization_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  measure: orgs_at_the_beginning {
    type: sum
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, orgs_at_the_beginning]
  }

  measure: retained_orgs {
    type: sum
    sql: ${TABLE}."RETAINED_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs]
  }

  measure: churned_orgs {
    type: sum
    sql: ${TABLE}."CHURNED_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs]
  }

  measure: new_orgs {
    type: sum
    sql: ${TABLE}."NEW_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, new_orgs]
  }

  measure: upsell_orgs {
    type: sum
    sql: ${TABLE}."UPSELL_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, upsell_orgs]
  }

  measure: downsell_orgs {
    type: sum
    sql: ${TABLE}."DOWNSELL_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, downsell_orgs]
  }

  measure: active_org {
    type: sum
    sql: ${TABLE}."ACTIVE_ORG" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, active_org]
  }

  measure: logo_retention {
    type:  number
    value_format_name: percent_2
    sql: ${retained_orgs} * 1.0 / nullif(${orgs_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs, orgs_at_the_beginning]
  }

  measure: logo_churn {
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_orgs} * 1.0 / nullif(${orgs_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs, orgs_at_the_beginning]
  }

  measure: mrr_at_the_beginning {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_AT_THE_BEGINNING" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning]
  }

  measure: retained_mrr {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."RETAINED_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr]
  }

  measure: current_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CURRENT_REVENUE" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, current_revenue]
  }

  measure: churned_mrr {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURNED_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr]
  }

  measure: new_mrr {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."NEW_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, new_mrr]
  }

  measure: upsell_mrr {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."UPSELL_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, upsell_mrr]
  }

  measure: downsell_mrr {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."DOWNSELL_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, downsell_mrr]
  }

  measure: mrr_retention {
    type:  number
    value_format_name: percent_2
    sql: ${retained_mrr} * 1.0 / nullif(${mrr_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr, mrr_at_the_beginning]
  }

  measure: mrr_churn {
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_mrr} * 1.0 / nullif(${mrr_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr, mrr_at_the_beginning]
  }

  measure: net_revenue_retention {
    type:  number
    value_format_name: percent_2
    sql: nullif((${mrr_at_the_beginning} + ${upsell_mrr} + ${downsell_mrr} + ${churned_mrr}),0) / nullif(${mrr_at_the_beginning},0);;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning, upsell_mrr, downsell_mrr, churned_mrr]
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization.company_name,account_owner.user_name,account_owner.team,account_owner.sales_lead,customer_success_manager.user_name,organization.company_size,]
  }
}
