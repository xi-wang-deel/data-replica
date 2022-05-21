view: churn_and_retention_2mth {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_2MTH_ORG_LEVEL"
    ;;

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: CONCAT(${TABLE}."ANALYSED_MONTH", ${TABLE}."ORGANIZATION_ID") ;;
  }

  dimension_group: analysed_month {
    group_label: "Date Fields"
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
    group_label: "Date Fields"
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
    group_label: "Date Fields"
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
    group_label: "Date Fields"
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

  dimension_group: final_2mth_churn {
    group_label: "Date Fields"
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
    sql: case when ${churn_return_status} = 'Churn Final' then ${TABLE}."ANALYSED_MONTH" end ;;
  }

  dimension: months_till_final_churn{
    group_label: "Churn/Return Analytics"
    type: number
    sql: datediff(month, ${subscription_start_date}, ${final_2mth_churn_date});;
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
    sql: case when ${TABLE}."ACTIVITY_TYPE" = 'Returning 2 mths' then 1 else 0 end;;
    drill_fields: [compare_to_prev_churn_drill*, returning_2mth_orgs]
  }

  measure: avg_month_return_2mth {
    group_label: "Churn/Return Analytics"
    type: average
    value_format:"0.00"
    sql: ${months_till_return_2mth} ;;
    drill_fields: [compare_to_prev_churn_drill*, sum_month_return_2mth, avg_month_return_2mth]
  }

  measure: median_month_return_2mth {
    group_label: "Churn/Return Analytics"
    type: median
    value_format:"0.00"
    sql: ${months_till_return_2mth} ;;
    drill_fields: [compare_to_prev_churn_drill*, sum_month_return_2mth, median_month_return_2mth]
  }

  measure: avg_month_till_final_churn {
    group_label: "Churn/Return Analytics"
    type: average
    value_format:"0.00"
    sql: ${months_till_final_churn} ;;
    drill_fields: [main_churn_and_return_drill*, subscription_start_date, final_2mth_churn_date, sum_month_till_final_churn, avg_month_till_final_churn]
}

  measure: median_month_till_final_churn {
    group_label: "Churn/Return Analytics"
    type: median
    value_format:"0.00"
    sql: ${months_till_final_churn} ;;
    drill_fields: [main_churn_and_return_drill*, subscription_start_date, final_2mth_churn_date, sum_month_till_final_churn, median_month_till_final_churn]
  }

  measure: sum_month_return_2mth {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: ${months_till_return_2mth} ;;
    drill_fields: [compare_to_prev_churn_drill*,sum_month_return_2mth]
  }

  measure: sum_month_till_final_churn {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: ${months_till_final_churn} ;;
    drill_fields: [main_churn_and_return_drill*, subscription_start_date, final_2mth_churn_date, sum_month_till_final_churn]
  }

  measure: orgs_at_the_beginning_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING_V2" ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2]
  }

  measure: retained_orgs_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: ${TABLE}."RETAINED_ORGS_V2" ;;
    drill_fields: [main_meta_drill*, retained_orgs_v2]
  }

  measure: churned_orgs_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: ${TABLE}."CHURNED_ORGS_V2" ;;
    drill_fields: [main_meta_drill*, churned_orgs_v2]
  }

  measure: new_orgs_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: ${TABLE}."NEW_ORGS_V2" ;;
    drill_fields: [main_meta_drill*, new_orgs_v2]
  }

  measure: upsell_orgs_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: ${TABLE}."UPSELL_ORGS_V2" ;;
    drill_fields: [main_meta_drill*, upsell_orgs_v2]
  }

  measure: downsell_orgs_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: ${TABLE}."DOWNSELL_ORGS_V2" ;;
    drill_fields: [main_meta_drill*, downsell_orgs_v2]
  }

  measure: churn_risk_orgs_v2 {
    group_label: "Count Org Fields"
    type: sum
    sql: case when ${TABLE}."CHURN_1MTH_PH" > 0 then 1 when ${TABLE}."CHURN_1MTH_PH" < 0 then -1 else 0 end ;;
    drill_fields: [main_meta_drill*, active_org]
  }

  measure: logo_retention_v2 {
    group_label: "Logo Metrics"
    type:  number
    value_format_name: percent_2
    sql: ${retained_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2, retained_orgs_v2]
  }

  measure: logo_churn_v2 {
    group_label: "Logo Metrics"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2, churned_orgs_v2, churn_and_return_orgs, churn_final_orgs]
    link: {
      label: "Details: Return After Churn Stats"
      url: "https://deel.cloud.looker.com/dashboards/410?Analysed+Month+Month={{ _filters['churn_and_retention_2mth.analysed_month_date'] | url_encode }}"
    }
  }

  measure: mrr_at_the_beginning_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."MRR_AT_THE_BEGINNING_V2" ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2]
  }

  measure: retained_mrr_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."RETAINED_MRR_V2" ;;
    drill_fields: [main_meta_drill*, retained_mrr_v2]
  }

  measure: churn_risk_mrr_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURN_1MTH_PH" ;;
    drill_fields: [main_meta_drill*, churn_risk_mrr_v2]
  }

  measure: churned_mrr_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CHURNED_MRR_V2" ;;
    drill_fields: [main_meta_drill*, churned_mrr_v2]
  }

  measure: new_mrr_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."NEW_MRR_V2" ;;
    drill_fields: [main_meta_drill*, new_mrr_v2]
  }

  measure: upsell_mrr_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."UPSELL_MRR_V2" ;;
    drill_fields: [main_meta_drill*, upsell_mrr_v2]
  }

  measure: downsell_mrr_v2 {
    group_label: "Sum MRR Fields"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."DOWNSELL_MRR_V2" ;;
    drill_fields: [main_meta_drill*, downsell_mrr_v2]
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
    group_label: "MRR Metrics"
    type:  number
    value_format_name: percent_2
    sql: ${retained_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, churn_risk_mrr_v2, retained_mrr_v2]
  }

  measure: mrr_churn_v2 {
    group_label: "MRR Metrics"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, churn_risk_mrr_v2, churned_mrr_v2, churn_and_return_mrr, churn_final_mrr]
    link: {
      label: "Details: Return After Churn Stats"
      url: "https://deel.cloud.looker.com/dashboards/410?Analysed+Month+Month={{ _filters['churn_and_retention_2mth.analysed_month_date'] | url_encode }}"
    }
  }

  measure: net_revenue_retention_v2 {
    group_label: "NRR Metrics"
    type:  number
    value_format_name: percent_2
    sql: (${mrr_at_the_beginning_v2} + ${upsell_mrr_v2} + ${downsell_mrr_v2} + ${churned_mrr_v2} + ${churn_risk_mrr_v2}) / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0);;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, upsell_mrr_v2, downsell_mrr_v2, churn_risk_mrr_v2, churned_mrr_v2]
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
    drill_fields: [main_churn_and_return_drill*, churn_and_return_mrr]
  }

  measure: avg_churn_and_return_mrr {
    group_label: "Churn/Return Analytics"
    type: average
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0;"
    sql: case when ${churn_return_status} = 'Churn and Return' then -1 * ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_mrr, churn_and_return_orgs, avg_churn_and_return_mrr]
  }

  measure: median_churn_and_return_mrr {
    group_label: "Churn/Return Analytics"
    type: median
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn and Return' then -1 * ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_mrr, churn_and_return_orgs, median_churn_and_return_mrr]
  }

  measure: churn_and_return_mrr_rate {
    label: "MRR Churn and Return %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_and_return_mrr} / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_mrr]
  }

  measure: churn_and_return_mrr_adjusted_rate {
    label: "MRR Churn and Return Adjusted %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_return_mrr} / nullif(${churned_mrr_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_mrr, churned_mrr_v2]
  }

  measure: churn_and_return_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${churn_return_status} = 'Churn and Return' then -1 end ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_orgs]
  }

  measure: churn_and_return_org_rate{
    label: "Logo Churn and Return %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_and_return_orgs} / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_orgs]
  }

  measure: churn_and_return_org_adjusted_rate{
    label: "Logo Churn and Return Adjusted %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_return_orgs} / nullif(${churned_orgs_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_orgs, churned_orgs_v2]
  }

  measure: churn_final_mrr {
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn Final' then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_mrr]
  }

  measure: avg_churn_final_mrr {
    group_label: "Churn/Return Analytics"
    type: average
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn Final' then -1 * ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_mrr, churn_final_orgs, avg_churn_final_mrr]
  }

  measure: median_churn_final_mrr {
    group_label: "Churn/Return Analytics"
    type: median
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn Final' then -1 * ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_mrr, churn_final_orgs, median_churn_final_mrr]
  }

  measure: churn_final_mrr_rate {
    label: "MRR Churn Final %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_final_mrr} / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_mrr]
  }

  measure: churn_final_mrr_adjusted_rate {
    label: "MRR Churn Final Adjusted %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: ${churn_final_mrr} / nullif(${churned_mrr_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_mrr, churned_mrr_v2]
  }

  measure: churn_final_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${churn_return_status} = 'Churn Final' then -1 end ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_orgs]
  }

  measure: churn_final_orgs_rate {
    label: "Logo Churn Final %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_final_orgs} / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_orgs]
  }

  measure: churn_final_orgs_adjusted_rate {
    label: "Logo Churn Final Adjusted %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: ${churn_final_orgs} / nullif(${churned_orgs_v2},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_orgs, churned_orgs_v2]
  }

  measure: churn_and_growth_orgs {
    group_label: "Churn/Return Analytics"
    type: sum
    sql: case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then ${TABLE}."CHURNED_ORGS_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churned_mrr_v2, final_revenue, churn_and_growth_orgs]
  }

  measure: churn_and_growth_mrr {
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churned_mrr_v2, churn_and_growth_orgs, churn_and_growth_mrr]
  }

  measure: churn_and_growth_orgs_rate {
    label: "Logo Churn and Growth %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_growth_orgs} / nullif(${churn_and_return_orgs},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churned_mrr_v2, final_revenue, churn_and_growth_orgs, churn_and_return_orgs]
  }

  measure: churn_and_growth_mrr_rate {
    label: "MRR Churn and Growth %"
    group_label: "Churn/Return Analytics"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_growth_mrr} / nullif(${churn_and_return_mrr},0)   ;;
    drill_fields: [main_churn_and_return_drill*, churned_mrr_v2, churn_and_growth_mrr, final_revenue]
  }

  measure: churn_and_growth_mrr_churned {
    label: "CG MRR Churned"
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then (${TABLE}."CHURNED_MRR_V2") end ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_growth_mrr_churned, churn_and_growth_mrr_latest]
  }

  measure: churn_and_growth_mrr_latest {
    label: "CG MRR Latest"
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then ${TABLE}."LATEST_REVENUE" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_growth_mrr_churned, churn_and_growth_mrr_latest]
  }

  measure: churn_and_growth_mrr_delta{
    label: "CG MRR Delta"
    group_label: "Churn/Return Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: (case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then ${TABLE}."LATEST_REVENUE" end)
    + (case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then (${TABLE}."CHURNED_MRR_V2") end);;
    drill_fields: [main_churn_and_return_drill*, churn_and_growth_mrr_churned, churn_and_growth_mrr_latest, churn_and_growth_mrr_delta]
  }

  measure: current_revenue {
    group_label: "Cohort Analytics"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."CURRENT_REVENUE" ;;
    drill_fields: [main_meta_drill*, current_revenue]
  }

  measure: active_org {
    group_label: "Cohort Analytics"
    type: sum
    sql: ${TABLE}."ACTIVE_ORG" ;;
    drill_fields: [main_meta_drill*, active_org]
  }

# --------------------------------------------------------
# SETS - drill fields
# --------------------------------------------------------

set: main_meta_drill{
    fields: [
        customer_success_manager.user_name,
        organization.company_name,
        organization.company_size
    ]
  }

  set: main_churn_and_return_drill{
    fields: [
        main_meta_drill*,
        analysed_month_date,
        churn_return_status
    ]
  }

  set: compare_to_prev_churn_drill {
    fields: [
        main_meta_drill*,
        activity_type,
        analysed_month_date,
        prev_2mth_churn_date
    ]
  }

}
