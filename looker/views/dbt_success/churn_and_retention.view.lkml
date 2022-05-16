view: churn_and_retention {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_ORG_LEVEL"
    ;;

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

  dimension: month_since_start_groups {
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 3 then '2) Onboarding Phase (1-3)' when ${month_since_start} >= 4 and ${month_since_start} <= 6 then '3) Invest Phase (4-6)' when ${month_since_start} >= 7 and ${month_since_start} <= 12 then '4) Grow Phase (7-12)' else '5) Year 2+ Phase' end;;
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

  dimension: count_orgs_start {
    type: number
    group_label: "Cohort Analysis"

    sql: ${TABLE}."SUB_ORGS_START" ;;
  }

  dimension: sum_rev_start {
    type: number
    group_label: "Cohort Analysis"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."SUB_MRR_START" ;;
  }

  measure: orgs_at_the_beginning {
    type: sum
    group_label: "1 month stats"
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, orgs_at_the_beginning]
  }

  measure: orgs_at_the_beginning_v2 {
    type: sum
    group_label: "2 months stats (Deel standard)"
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, orgs_at_the_beginning_v2]
  }

  measure: retained_orgs {
    type: sum
    group_label: "1 month stats"
    sql: ${TABLE}."RETAINED_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs]
  }

  measure: retained_orgs_v2 {
    type: sum
    group_label: "2 months stats (Deel standard)"
    sql: ${TABLE}."RETAINED_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs_v2]
  }

  measure: churned_orgs {
    type: sum
    group_label: "1 month stats"
    sql: ${TABLE}."CHURNED_ORGS" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs]
  }

  measure: churned_orgs_v2 {
    type: sum
    group_label: "2 months stats (Deel standard)"
    sql: ${TABLE}."CHURNED_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs_v2]
  }

  measure: new_orgs {
    type: sum
    group_label: "1 month stats"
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
    group_label: "Cohort Analysis"
    sql: ${TABLE}."ACTIVE_ORG" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, active_org]
  }

  measure: logo_retention {
    type:  number
    group_label: "1 month stats"
    value_format_name: percent_2
    sql: ${retained_orgs} * 1.0 / nullif(${orgs_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs, orgs_at_the_beginning]
  }

  measure: logo_retention_v2 {
    type:  number
    group_label: "2 months stats (Deel standard)"
    value_format_name: percent_2
    sql: ${retained_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs_v2, orgs_at_the_beginning_v2]
  }

  measure: logo_churn {
    type:  number
    group_label: "1 month stats"
    value_format_name: percent_2
    sql: -1 * ${churned_orgs} * 1.0 / nullif(${orgs_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs, orgs_at_the_beginning]
  }

  measure: logo_churn_v2 {
    type:  number
    group_label: "2 months stats (Deel standard)"
    value_format_name: percent_2
    sql: -1 * ${churned_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs_v2, orgs_at_the_beginning_v2]
  }


  measure: mrr_at_the_beginning {
    type: sum
    group_label: "1 month stats"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_AT_THE_BEGINNING" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning]
  }

  measure: mrr_at_the_beginning_v2 {
    type: sum
    group_label: "2 months stats (Deel standard)"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_AT_THE_BEGINNING_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning_v2]
  }

  measure: retained_mrr {
    type: sum
    group_label: "1 month stats"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."RETAINED_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr]
  }

  measure: retained_mrr_v2 {
    type: sum
    group_label: "2 months stats (Deel standard)"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."RETAINED_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr_v2]
  }

  measure: current_revenue {
    type: sum
    group_label: "Cohort Analysis"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CURRENT_REVENUE" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, current_revenue]
  }

  measure: churned_mrr {
    type: sum
    group_label: "1 month stats"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURNED_MRR" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr]
  }

  measure: churned_mrr_v2 {
    type: sum
    group_label: "2 months stats (Deel standard)"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURNED_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr_v2]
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

  measure: mrr_start {
    type: sum
    group_label: "Cohort Analysis"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_START" ;;
  }

  measure: sub_mrr_start {
    type: average
    group_label: "Cohort Analysis"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."SUB_MRR_START" ;;
  }

  measure: sub_orgs_start {
    type: average
    group_label: "Cohort Analysis"
    sql: ${TABLE}."SUB_ORGS_START" ;;
  }

  measure: rev_retention_ch {
    type:  number
    group_label: "Cohort Analysis"
    value_format: "0%"
    sql: nullif(${current_revenue},0) / nullif((${sub_mrr_start}),0);;
  }

  measure: logo_retention_ch {
    type:  number
    group_label: "Cohort Analysis"
    value_format: "0%"
    sql: nullif(${retained_orgs_v2},0) / nullif(${sub_orgs_start},0);;
  }

  measure: mrr_retention {
    type:  number
    group_label: "1 month stats"
    value_format_name: percent_2
    sql: ${retained_mrr} * 1.0 / nullif(${mrr_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr, mrr_at_the_beginning]
  }

  measure: mrr_retention_v2 {
    type:  number
    group_label: "2 months stats (Deel standard)"
    value_format_name: percent_2
    sql: ${retained_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr_v2, mrr_at_the_beginning_v2]
  }

  measure: mrr_churn {
    type:  number
    group_label: "1 month stats"
    value_format_name: percent_2
    sql: -1 * ${churned_mrr} * 1.0 / nullif(${mrr_at_the_beginning},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr, mrr_at_the_beginning]
  }

  measure: mrr_churn_v2 {
    type:  number
    group_label: "2 months stats (Deel standard)"
    value_format_name: percent_2
    sql: -1 * ${churned_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr_v2, mrr_at_the_beginning_v2]
  }

  measure: net_revenue_retention {
    type:  number
    group_label: "1 month stats"
    value_format_name: percent_2
    sql: nullif((${mrr_at_the_beginning} + ${upsell_mrr} + ${downsell_mrr} + ${churned_mrr}),0) / nullif(${mrr_at_the_beginning},0);;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning, upsell_mrr, downsell_mrr, churned_mrr]
  }

  measure: net_revenue_retention_v2 {
    type:  number
    group_label: "2 months stats (Deel standard)"
    value_format_name: percent_2
    sql: nullif((${mrr_at_the_beginning_v2} + ${upsell_mrr} + ${downsell_mrr} + ${churned_mrr_v2}),0) / nullif(${mrr_at_the_beginning_v2},0);;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning_v2, upsell_mrr, downsell_mrr, churned_mrr_v2]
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

  measure: count_distinct_months {
    type: count_distinct
    sql: ${analysed_month_month} ;;
  }
}
