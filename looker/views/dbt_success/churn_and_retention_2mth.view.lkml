view: churn_and_retention_2mth {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_2MTH_ORG_LEVEL"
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
    group_label: "Cohort Analytics"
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
    group_label: "Cohort Analytics"
    type: number
    sql: datediff(month, ${subscription_start_date}, ${analysed_month_date};;
  }

  dimension: month_since_start_groups {
    group_label: "Cohort Analytics"
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 3 then '2) Onboarding Phase (1-3)' when ${month_since_start} >= 4 and ${month_since_start} <= 6 then '3) Invest Phase (4-6)' when ${month_since_start} >= 7 and ${month_since_start} <= 12 then '4) Grow Phase (7-12)' else '5) Year 2+ Phase' end;;
  }

  dimension_group: latest_2mth_churn {
    group_label: "Churn/Return Analytics"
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
    sql: ${TABLE}."LATEST_CHURN_DATE" ;;
  }

  dimension: month_since_churn {
    group_label: "Cohort Analytics"
    type: number
    sql: datediff(month, ${latest_2mth_churn_date}, ${analysed_month_date});;
  }

  dimension: is_latest_churn_2mth {
    group_label: "Churn/Return Analytics"
    type: yesno
    sql: ${TABLE}."LATEST_IS_CHURN" ;;
  }

  dimension: churn_return_status {
    group_label: "Churn/Return Analytics"
    type: string
    sql: ${TABLE}."CHURN_RETURN_STATUS" ;;
  }

  dimension_group: prev_2mth_churn {
    group_label: "Churn/Return Analytics"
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
    sql: ${TABLE}."PREV_CHURN_DATE" ;;
  }

  dimension: months_till_return_2mth {
    group_label: "Churn/Return Analytics"
    type: number
    sql: datediff(month, ${prev_2mth_churn_date}, ${analysed_month_date});;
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

  measure: returning_2mth_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${TABLE}."ACTIVITY_TYPE" = 'Returning 2 mths' then 1 else 0 end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, activity_type, analysed_month_date, prev_2mth_churn_date, returning_2mth_orgs]
  }

  measure: avg_month_return_2mth {
    group_label: "Churn/Return Analytics"
    type: average
    value_format:"0.00"
    sql: ${months_till_return_2mth} ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, activity_type, analysed_month_date, prev_2mth_churn_date, sum_month_return_2mth, avg_month_return_2mth]
  }

  measure: sum_month_return_2mth {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: ${months_till_return_2mth} ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, activity_type, analysed_month_date, prev_2mth_churn_date, sum_month_return_2mth]
  }

  measure: orgs_at_the_beginning_v2 {
    type: sum
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, orgs_at_the_beginning_v2]
  }

  measure: retained_orgs_v2 {
    type: sum
    sql: ${TABLE}."RETAINED_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs_v2]
  }

  measure: churned_orgs_v2 {
    type: sum
    sql: ${TABLE}."CHURNED_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs_v2]
  }

  measure: new_orgs_v2 {
    type: sum
    sql: ${TABLE}."NEW_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, new_orgs_v2]
  }

  measure: upsell_orgs_v2 {
    type: sum
    sql: ${TABLE}."UPSELL_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, upsell_orgs_v2]
  }

  measure: downsell_orgs_v2 {
    type: sum
    sql: ${TABLE}."DOWNSELL_ORGS_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, downsell_orgs_v2]
  }

  measure: churn_risk_orgs_v2 {
    type: sum
    sql: case when ${TABLE}."CHURN_1MTH_PH" > 0 then 1 when ${TABLE}."CHURN_1MTH_PH" < 0 then -1 else 0 end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, active_org]
  }

  measure: logo_retention_v2 {
    type:  number
    value_format_name: percent_2
    sql: ${retained_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_orgs_v2, orgs_at_the_beginning_v2]
  }

  measure: logo_churn_v2 {
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_orgs_v2, orgs_at_the_beginning_v2]
  }

  measure: mrr_at_the_beginning_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_AT_THE_BEGINNING_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning_v2]
  }

  measure: retained_mrr_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."RETAINED_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr_v2]
  }

  measure: churn_risk_mrr_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURN_1MTH_PH" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, active_org]
  }

  measure: churned_mrr_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURNED_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr_v2]
  }

  measure: new_mrr_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."NEW_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, new_mrr_v2]
  }

  measure: upsell_mrr_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."UPSELL_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, upsell_mrr_v2]
  }

  measure: downsell_mrr_v2 {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."DOWNSELL_MRR_V2" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, downsell_mrr_v2]
  }

  measure: mrr_start {
    group_label: "Cohort Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_START" ;;
  }

  measure: final_revenue{
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."LATEST_REVENUE" ;;
  }

  measure: mrr_retention_v2 {
    type:  number
    value_format_name: percent_2
    sql: ${retained_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, retained_mrr_v2, mrr_at_the_beginning_v2]
  }

  measure: mrr_churn_v2 {
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, churned_mrr_v2, mrr_at_the_beginning_v2]
  }

  measure: net_revenue_retention_v2 {
    type:  number
    value_format_name: percent_2
    sql: (${mrr_at_the_beginning_v2} + ${upsell_mrr_v2} + ${downsell_mrr_v2} + ${churned_mrr_v2} + ${churn_risk_mrr_v2}) / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0);;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, mrr_at_the_beginning_v2, upsell_mrr_v2, downsell_mrr_v2, churned_mrr_v2]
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
    group_label: "Cohort Analytics"
    type: count_distinct
    sql: ${analysed_month_month} ;;
  }

  measure: churn_and_return_mrr {
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn and Return' then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size,  analysed_month_date, latest_2mth_churn_date, is_latest_churn_2mth, churn_return_status, churn_and_return_mrr]
  }

  measure: churn_and_return_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${churn_return_status} = 'Churn and Return' then -1 end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, analysed_month_date, latest_2mth_churn_date, is_latest_churn_2mth, churn_return_status, churn_and_return_orgs]
  }

  measure: churn_final_mrr {
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${activity_type} = 'Churn 2 mths' and ${latest_2mth_churn_date} = ${analysed_month_date} and ${is_latest_churn_2mth} = TRUE then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, analysed_month_date, latest_2mth_churn_date, is_latest_churn_2mth, churn_return_status, churn_final_mrr]
  }

  measure: churn_final_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${churn_return_status} = 'Churn Final' then -1 end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, analysed_month_date, latest_2mth_churn_date, is_latest_churn_2mth, churn_return_status, churn_final_orgs]
  }

  measure: churn_and_growth_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then ${TABLE}."CHURNED_ORGS_V2" end ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, analysed_month_date, churned_mrr_v2, final_revenue, churn_return_status, churn_and_growth_orgs]
  }

  measure: current_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CURRENT_REVENUE" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, current_revenue]
  }

  measure: active_org {
    type: sum
    sql: ${TABLE}."ACTIVE_ORG" ;;
    drill_fields: [customer_success_manager.user_name, organization.company_name, organization.company_size, active_org]
  }


}
