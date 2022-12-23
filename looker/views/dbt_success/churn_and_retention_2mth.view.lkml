view: churn_and_retention_2mth {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_2MTH_ORG_LEVEL"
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

  dimension: organization_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: analysed_month {
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  dimension: activity_type {
    type: string
    sql: ${TABLE}."ACTIVITY_TYPE" ;;
  }

  # --------------------------------------

  dimension_group: subscription_start {
    type: time
    timeframes: [
      date,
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
    sql: datediff(month, ${subscription_start_date}, ${analysed_month_date});;
  }

  dimension: month_since_start_groups {
    group_label: "Cohort Dimensions"
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 3 then '2) Onboarding Phase (1-3)' when ${month_since_start} >= 4 and ${month_since_start} <= 6 then '3) Invest Phase (4-6)' when ${month_since_start} >= 7 and ${month_since_start} <= 12 then '4) Grow Phase (7-12)' else '5) Year 2+ Phase' end;;
  }

  dimension: month_since_start_groups_sales {
    group_label: "Cohort Dimensions"
    type: string
    sql: case when ${month_since_start} = 0 then '1) Start Phase (0)' when ${month_since_start} >= 1 and ${month_since_start} <= 2 then '2) Onboarding Phase (1-2)' when ${month_since_start} >= 3 and ${month_since_start} <= 4 then '3) Invest Phase (3-4)' when ${month_since_start} >= 5 and ${month_since_start} <= 12 then '4) Grow Phase (5-12)' else '5) Year 1+ Phase' end;;
  }

  dimension_group: latest_2mth_churn {
    group_label: "Churn/Return Dimensions"
    label: "Date - Latest 2mth Churn"
    type: time
    timeframes: [
      date
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LATEST_CHURN_DATE" ;;
  }

  dimension: month_since_churn {
    group_label: "Churn/Return Dimensions"
    type: number
    sql: datediff(month, ${latest_2mth_churn_date}, ${analysed_month_date});;
  }

  dimension: is_latest_churn_2mth {
    group_label: "Churn/Return Dimensions"
    type: yesno
    sql: ${TABLE}."LATEST_IS_CHURN" ;;
  }

  dimension: churn_return_status {
    group_label: "Churn/Return Dimensions"
    type: string
    sql: ${TABLE}."CHURN_RETURN_STATUS" ;;
  }

  dimension_group: prev_2mth_churn {
    group_label: "Churn/Return Dimensions"
    label: "Date - Prev 2mth Churn"
    type: time
    timeframes: [
      date
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PREV_CHURN_DATE" ;;
  }

  dimension: months_till_return_2mth {
    group_label: "Churn/Return Dimensions"
    type: number
    sql: datediff(month, ${prev_2mth_churn_date}, ${analysed_month_date});;
  }

  dimension_group: final_2mth_churn {
    group_label: "Churn/Return Dimensions"
    label: "Date - Final 2mth Churn"
    type: time
    timeframes: [
      date
    ]
    convert_tz: no
    datatype: date
    sql: case when ${churn_return_status} = 'Churn Final' then ${TABLE}."ANALYSED_MONTH" end ;;
  }

  dimension: months_till_final_churn{
    group_label: "Churn/Return Dimensions"
    type: number
    sql: datediff(month, ${subscription_start_date}, ${final_2mth_churn_date});;
  }

  measure: sum_mrr_start{
    group_label: "Cohort Measures"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."MRR_START";;
  }

  # --------------------------------------

  measure: count {
    type: count
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization.company_name,account_owner.user_name,account_owner.team,account_owner.sales_lead,customer_success_manager.user_name,organization.company_size,]
  }

  # --------------------------------------

  measure: orgs_at_the_beginning_v2 {
    label: "Count Orgs At the Beginning V2"
    type: sum
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_count_drill*]
  }

  measure: retained_orgs_v2 {
    label: "Count Retained Orgs V2"
    type: sum
    sql: ${TABLE}."RETAINED_ORGS_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_count_drill*]
  }

  measure: churned_orgs_v2 {
    label: "Count Churned Orgs V2"
    type: sum
    sql: ${TABLE}."CHURNED_ORGS_V2" ;;
    drill_fields: [main_meta_drill*, count]
    }

  measure: new_orgs_v2 {
    label: "Count New Orgs V2"
    type: sum
    sql: ${TABLE}."NEW_ORGS_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_count_drill*]
  }

  measure: upsell_orgs_v2 {
    label: "Count Upsell Orgs V2"
    type: sum
    sql: ${TABLE}."UPSELL_ORGS_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_count_drill*]
  }

  measure: downsell_orgs_v2 {
    label: "Count Downsell Orgs V2"
    type: sum
    sql: ${TABLE}."DOWNSELL_ORGS_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_count_drill*]
  }

  measure: churn_risk_orgs_v2 {
    label: "Count Churn Risk Orgs V2"
    type: sum
    sql: case when ${TABLE}."CHURN_1MTH_PH" > 0 then 1 when ${TABLE}."CHURN_1MTH_PH" < 0 then -1 else 0 end ;;
    drill_fields: [main_meta_drill*, count]
  }

  # --------------------------------------

  measure: mrr_at_the_beginning_v2 {
    label: "Sum MRR At the Beginning MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."MRR_AT_THE_BEGINNING_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: retained_mrr_v2 {
    label: "Sum Retained MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."RETAINED_MRR_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: churn_risk_mrr_v2 {
    label: "Sum Churn Risk MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."CHURN_1MTH_PH" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: mrr_at_the_beginning_v2_adjusted {
    label: "Sum MRR At the Beginning Adjusted "
    type: number
    value_format_name: currency_value_format
    sql: ${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2} ;;
    drill_fields: [main_meta_drill_with_month*, mrr_at_the_beginning_v2_adjusted, main_rev_drill*]
  }

  measure: churned_mrr_v2 {
    label: "Sum Churned MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."CHURNED_MRR_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: new_mrr_v2 {
    label: "Sum New MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."NEW_MRR_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: upsell_mrr_v2 {
    label: "Sum Upsell MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."UPSELL_MRR_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  measure: downsell_mrr_v2 {
    label: "Sum Downsell MRR V2"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."DOWNSELL_MRR_V2" ;;
    drill_fields: [main_meta_drill_with_month*, main_rev_drill*]
  }

  # --------------------------------------

  measure: logo_retention_v2 {
    label: "Logo Retention V2"
    type:  number
    value_format_name: percent_2
    sql: ${retained_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2, retained_orgs_v2, logo_retention_v2]
  }

  measure: logo_churn_v2 {
    label: "Logo Churn V2"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_orgs_v2} * 1.0 / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2, churned_orgs_v2, logo_churn_v2]
  }

  measure: mrr_retention_v2 {
    label: "MRR Retention V2"
    type:  number
    value_format_name: percent_2
    sql: ${retained_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, churn_risk_mrr_v2, retained_mrr_v2, mrr_retention_v2]
  }

  measure: mrr_churn_v2 {
    label: "MRR Churn V2"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churned_mrr_v2} * 1.0 / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, churn_risk_mrr_v2, churned_mrr_v2, mrr_churn_v2]
  }

  measure: net_revenue_retention_v2 {
    label: "Net Revenue Retention V2"
    type:  number
    value_format_name: percent_2
    sql: (${mrr_at_the_beginning_v2} + ${upsell_mrr_v2} + ${downsell_mrr_v2} + ${churned_mrr_v2} + ${churn_risk_mrr_v2}) / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0);;
    # drill_fields: [net_revenue_retention_v2, analysed_month_date, organization.company_segment]
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, upsell_mrr_v2, downsell_mrr_v2, churn_risk_mrr_v2, churned_mrr_v2, net_revenue_retention_v2]
  }

  # --------------------------------------

  dimension: exclude_last_3_months{
    group_label: "Churn/Return Dimensions"
    type: yesno
    sql: ${TABLE}."ANALYSED_MONTH" < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  measure: returning_2mth_orgs {
    group_label: "Churn/Return Measures"
    label: "Count Returning 2mth Orgs"
    type: sum
    sql: case when ${TABLE}."ACTIVITY_TYPE" = 'Returning 2 mths' then 1 else 0 end;;
    drill_fields: [main_meta_drill_with_month*, returning_2mth_orgs]
  }

  measure: avg_month_return_2mth {
    group_label: "Churn/Return Measures"
    type: average
    value_format:"0.00"
    sql: ${months_till_return_2mth} ;;
    drill_fields: [compare_to_prev_churn_drill*, sum_month_return_2mth, avg_month_return_2mth]
  }

  measure: avg_month_till_final_churn {
    group_label: "Churn/Return Measures"
    type: average
    value_format:"0.00"
    sql: ${months_till_final_churn} ;;
    drill_fields: [main_churn_and_return_drill*, subscription_start_date, final_2mth_churn_date, sum_month_till_final_churn, avg_month_till_final_churn]
  }

  measure: sum_month_return_2mth {
    group_label: "Churn/Return Measures"
    type: sum
    sql: ${months_till_return_2mth} ;;
    drill_fields: [compare_to_prev_churn_drill*,sum_month_return_2mth]
  }

  measure: sum_month_till_final_churn {
    group_label: "Churn/Return Measures"
    type: sum
    sql: ${months_till_final_churn} ;;
    drill_fields: [main_churn_and_return_drill*, subscription_start_date, final_2mth_churn_date, sum_month_till_final_churn]
  }

  measure: churn_and_return_mrr {
    group_label: "Churn/Return Measures"
    label: "Sum Churn and Return MRR"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn and Return' then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, main_rev_drill*, churn_and_return_mrr]
  }

  measure: avg_churn_and_return_mrr {
    group_label: "Churn/Return Measures"
    type: average
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn and Return' then -1 * ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_and_return_mrr, churn_and_return_orgs, avg_churn_and_return_mrr]
  }

  measure: churn_and_return_mrr_rate {
    label: "MRR Churn and Return %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_and_return_mrr} / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0)   ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, churn_risk_mrr_v2, churn_and_return_mrr, churn_and_return_mrr_rate]
  }

  measure: churn_and_return_mrr_adjusted_rate {
    label: "MRR Churn and Return Adjusted %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_return_mrr} / nullif(${churned_mrr_v2},0)   ;;
  }

  measure: churn_and_return_orgs {
    group_label: "Churn/Return Measures"
    label: "Count Churn and Return Orgs"
    type: sum
    sql: case when ${churn_return_status} = 'Churn and Return' then -1 end ;;
    drill_fields: [main_churn_and_return_drill*, main_count_drill*, churn_and_return_orgs]
  }

  measure: churn_and_return_org_rate{
    label: "Logo Churn and Return %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_and_return_orgs} / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2, churn_and_return_orgs, churn_and_return_org_rate]
  }

  measure: churn_and_return_org_adjusted_rate{
    label: "Logo Churn and Return Adjusted %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_return_orgs} / nullif(${churned_orgs_v2},0)   ;;
  }

  measure: churn_final_mrr {
    group_label: "Churn/Return Measures"
    label: "Sum Churn Final MRR"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn Final' then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, main_rev_drill*, churn_final_mrr]
  }

  measure: avg_churn_final_mrr {
    group_label: "Churn/Return Measures"
    type: average
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn Final' then -1 * ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churn_final_mrr, churn_final_orgs, avg_churn_final_mrr]
  }

  measure: churn_final_mrr_rate {
    label: "MRR Churn Final %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_final_mrr} / nullif(${mrr_at_the_beginning_v2} + ${churn_risk_mrr_v2},0) ;;
    drill_fields: [main_meta_drill*, mrr_at_the_beginning_v2, churn_risk_mrr_v2, churn_final_mrr, churn_final_mrr_rate]
    }

  measure: churn_final_mrr_adjusted_rate {
    label: "MRR Churn Final Adjusted %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_final_mrr} / nullif(${churned_mrr_v2},0)   ;;
  }

  measure: churn_final_orgs {
    group_label: "Churn/Return Measures"
    label: "Count Churn Final Orgs"
    type: sum
    sql: case when ${churn_return_status} = 'Churn Final' then -1 end ;;
    drill_fields: [main_churn_and_return_drill*, main_count_drill*, churn_final_orgs]
  }

  measure: churn_final_orgs_rate {
    label: "Logo Churn Final %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${churn_final_orgs} / nullif(${orgs_at_the_beginning_v2},0)   ;;
    drill_fields: [main_meta_drill*, orgs_at_the_beginning_v2, churn_final_orgs, churn_final_orgs_rate]
  }

  measure: churn_final_orgs_adjusted_rate {
    label: "Logo Churn Final Adjusted %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_final_orgs} / nullif(${churned_orgs_v2},0)   ;;
  }

  measure: final_revenue{
    group_label: "Churn/Return Measures"
    type: sum
    hidden: yes
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."LATEST_REVENUE" ;;
  }

  measure: churn_and_growth_orgs {
    group_label: "Churn/Return Measures"
    label: "Count Churn and Growth Orgs"
    type: sum
    sql: case when ${churn_return_status} = 'Churn and Return' and -1 * (${TABLE}."CHURNED_MRR_V2") < ${TABLE}."LATEST_REVENUE" then ${TABLE}."CHURNED_ORGS_V2" end ;;
    drill_fields: [main_churn_and_return_drill*, churned_mrr_v2, final_revenue, churn_and_growth_orgs]
  }

  measure: churn_and_growth_orgs_rate {
    label: "Logo Churn and Growth %"
    group_label: "Churn/Return Measures"
    type:  number
    value_format_name: percent_2
    sql: ${churn_and_growth_orgs} / nullif(${churn_and_return_orgs},0)   ;;
    drill_fields: [main_meta_drill*, churn_and_growth_orgs, churn_and_return_orgs, churn_and_growth_orgs_rate]
  }


# -------------------------------------------------------------------
# --------------------------- START FORECASTING ---------------------
# -------------------------------------------------------------------

  dimension: date_filter_recent_3_months{
    group_label: "Churn/Return Dimensions - Forecast"
    type: yesno
    hidden: yes
    sql: ${TABLE}."ANALYSED_MONTH" > DATE_TRUNC('month', GETDATE()) - interval '7 month' and ${TABLE}."ANALYSED_MONTH" < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  # ------------- "Recent" fields are for performing table calculations ------------------------------------
  measure: recent_count_distinct_months {
    group_label: "Churn/Return Measures - Forecast"
    type: count_distinct
    sql: case when ${date_filter_recent_3_months} = 'yes' then ${analysed_month_month} end ;;
  }

  measure: recent_churn_final_mrr {
    group_label: "Churn/Return Measures - Forecast"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn Final' and ${date_filter_recent_3_months} = 'yes' then ${TABLE}."CHURNED_MRR_V2" end ;;
  }

  measure: recent_churn_mrr {
    group_label: "Churn/Return Measures - Forecast"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${date_filter_recent_3_months} = 'yes' then ${TABLE}."CHURNED_MRR_V2" end ;;
  }

  measure: recent_churn_final_logo {
    group_label: "Churn/Return Measures - Forecast"
    type: sum
    sql: case when ${churn_return_status} = 'Churn Final' and ${date_filter_recent_3_months} = 'yes' then ${TABLE}."CHURNED_ORGS_V2" end ;;
  }

  measure: recent_churn_logo {
    group_label: "Churn/Return Measures - Forecast"
    type: sum
    sql: case when ${date_filter_recent_3_months} = 'yes' then ${TABLE}."CHURNED_ORGS_V2" end ;;
  }
  # ---------------------------------------------------------------------------------------------------------

  # --- MRR

  measure: prior_churn_final_mrr {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn Final' and ${exclude_last_3_months} = 'yes' then ${TABLE}."CHURNED_MRR_V2" end ;;
  }

  measure: prior_mrr_at_the_beginning_adjusted {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${exclude_last_3_months} = 'yes' then (${TABLE}."MRR_AT_THE_BEGINNING_V2" + ${TABLE}."CHURN_1MTH_PH") end ;;
  }

  measure: prior_churn_final_mrr_rate {
    group_label: "Churn/Return Measures - Forecast"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${prior_churn_final_mrr} / nullif(${prior_mrr_at_the_beginning_adjusted},0) ;;
  }

  measure: forecast_churn_final_mrr {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${churn_return_status} = 'Churn Final' and ${exclude_last_3_months} = 'no' then ${TABLE}."CHURNED_MRR_V2" end ;;
  }

  measure: forecast_mrr_at_the_beginning_adjusted {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: case when ${exclude_last_3_months} = 'no' then (${TABLE}."MRR_AT_THE_BEGINNING_V2" + ${TABLE}."CHURN_1MTH_PH") end ;;
  }

  measure: forecast_churn_final_mrr_rate {
    group_label: "Churn/Return Measures - Forecast"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${forecast_churn_final_mrr} / nullif(${forecast_mrr_at_the_beginning_adjusted},0) ;;
  }

  # --- LOGO

  measure: prior_churn_final_logo {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    sql: case when ${churn_return_status} = 'Churn Final' and ${exclude_last_3_months} = 'yes' then ${TABLE}."CHURNED_ORGS_V2" end ;;
  }

  measure: prior_orgs_at_the_beginning {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    sql: case when ${exclude_last_3_months} = 'yes' then ${TABLE}."ORGS_AT_THE_BEGINNING_V2" end ;;
  }

  measure: prior_churn_final_logo_rate {
    group_label: "Churn/Return Measures - Forecast"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${prior_churn_final_logo} / nullif(${prior_orgs_at_the_beginning},0)   ;;
  }

  measure: forecast_churn_final_logo {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    sql: case when ${churn_return_status} = 'Churn Final' and ${exclude_last_3_months} = 'no' then ${TABLE}."CHURNED_ORGS_V2" end ;;
  }

  measure: forecast_orgs_at_the_beginning {
    group_label: "Churn/Return Measures - Forecast"
    hidden: yes
    type: sum
    sql: case when ${exclude_last_3_months} = 'no' then ${TABLE}."ORGS_AT_THE_BEGINNING_V2" end ;;
  }

  measure: forecast_churn_final_logo_rate {
    group_label: "Churn/Return Measures - Forecast"
    type:  number
    value_format_name: percent_2
    sql: -1 * ${forecast_churn_final_logo} / nullif(${forecast_orgs_at_the_beginning},0)   ;;
  }

# -------------------------------------------------------------------
# --------------------------- END FORECASTING ---------------------
# -------------------------------------------------------------------


  # --------------------------------------

  measure: count_distinct_months {
    type: count_distinct
    sql: ${analysed_month_month} ;;
  }

  measure: current_revenue {
    label: "Sum Current Revenue"
    type: sum
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."CURRENT_REVENUE" ;;
    drill_fields: [main_meta_drill*, current_revenue]
  }

  measure: avg_current_revenue {
    label: "Avg Current Revenue"
    type: average
    precision: 2
    value_format_name: currency_value_format
    sql: ${TABLE}."CURRENT_REVENUE" ;;
    drill_fields: [main_meta_drill*, avg_current_revenue]
  }

  measure: active_org {
    label: "Count Active Orgs"
    type: sum
    sql: ${TABLE}."ACTIVE_ORG" ;;
    drill_fields: [main_meta_drill*, active_org]
  }

  # --------------------------------------

  measure: current_rev_csm_growth_sum {
    group_label: "Leaderboard Measures"
    label: "Current Revenue (3-7)"
    hidden: no
    type: sum
    value_format_name: currency_value_format
    sql: case when ${month_since_start} >= 3 and ${month_since_start} <= 7 then ${TABLE}."CURRENT_REVENUE" end ;;
    drill_fields: [customer_success_manager.user_name, subscription_start_date, analysed_month_date, month_since_start, count_months_growth, current_rev_csm_growth_sum, csm_subscription_stats.start_revenue_sum, current_rev_csm_growth_rate]
  }

  measure: current_rev_csm_growth_rate {
    group_label: "Leaderboard Measures"
    label: "Revenue Growth % (3-7)"
    type:  number
    value_format_name: percent_2
    sql: ${current_rev_csm_growth_sum} / nullif((${csm_subscription_stats.start_revenue_sum}),0);;
    drill_fields: [customer_success_manager.user_name, subscription_start_date, count_months_growth, current_rev_csm_growth_sum, csm_subscription_stats.start_revenue_sum, current_rev_csm_growth_rate]
  }

  measure: count_months_growth {
    group_label: "Leaderboard Measures"
    label: "Count Months (3-7)"
    hidden: yes
    type:  count_distinct
    sql: case when ${month_since_start} >= 3 and ${month_since_start} <= 7 then ${analysed_month_date} else null end;;
    drill_fields: [customer_success_manager.user_name, subscription_start_date, analysed_month_date, month_since_start, count_months_growth, current_rev_csm_growth_sum, csm_subscription_stats.start_revenue_sum, current_rev_csm_growth_rate]
  }

  measure: mrr_begin_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    value_format_name: currency_value_format
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."MRR_AT_THE_BEGINNING_V2" end ;;
    drill_fields: [main_meta_drill_with_month*, mrr_begin_prev_month, upsell_prev_month, downsell_prev_month, churn_risk_prev_month, churn_prev_month, nrr_prev_month]

  }

  measure: upsell_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    value_format_name: currency_value_format
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."UPSELL_MRR_V2" end ;;
    drill_fields: [main_meta_drill_with_month*, mrr_begin_prev_month, upsell_prev_month, downsell_prev_month, churn_risk_prev_month, churn_prev_month, nrr_prev_month]
  }

  measure: downsell_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    value_format_name: currency_value_format
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."DOWNSELL_MRR_V2" end ;;
    drill_fields: [main_meta_drill_with_month*, mrr_begin_prev_month, upsell_prev_month, downsell_prev_month, churn_risk_prev_month, churn_prev_month, nrr_prev_month]
  }

  measure: churn_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    value_format_name: currency_value_format
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."CHURNED_MRR_V2" end ;;
    drill_fields: [main_meta_drill_with_month*, mrr_begin_prev_month, upsell_prev_month, downsell_prev_month, churn_risk_prev_month, churn_prev_month, nrr_prev_month]
  }

  measure: churn_risk_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    value_format_name: currency_value_format
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."CHURN_1MTH_PH" end ;;
    drill_fields: [main_meta_drill_with_month*, mrr_begin_prev_month, upsell_prev_month, downsell_prev_month, churn_risk_prev_month, churn_prev_month, nrr_prev_month]
  }

  measure: nrr_prev_month {
    group_label: "Leaderboard Measures"
    label: "Prev Net Revenue Retention"
    hidden: no
    type: number
    value_format_name: percent_2
    sql:(${mrr_begin_prev_month} + ${upsell_prev_month} + ${downsell_prev_month} + ${churn_prev_month} + ${churn_risk_prev_month})
      / nullif(${mrr_begin_prev_month} + ${churn_risk_prev_month},0);;
    drill_fields: [main_meta_drill*, mrr_begin_prev_month, upsell_prev_month, downsell_prev_month, churn_risk_prev_month, churn_prev_month, nrr_prev_month]
  }

  measure: retained_orgs_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."RETAINED_ORGS_V2" end ;;
    drill_fields: [main_meta_drill_with_month*, orgs_begin_prev_month, retained_orgs_prev_month, lr_prev_month]
  }

  measure: orgs_begin_prev_month {
    group_label: "Leaderboard Measures"
    hidden: yes
    type: sum
    sql:
    case when ${analysed_month_date} = date_trunc(month,current_timestamp()) - interval '1 month' then ${TABLE}."ORGS_AT_THE_BEGINNING_V2" end ;;
    drill_fields: [main_meta_drill_with_month*, orgs_begin_prev_month, retained_orgs_prev_month, lr_prev_month]
  }

  measure: lr_prev_month {
    group_label: "Leaderboard Measures"
    label: "Prev Logo Retention"
    type:  number
    value_format_name: percent_2
    sql: ${retained_orgs_prev_month} * 1.0 / nullif(${orgs_begin_prev_month},0)   ;;
    drill_fields: [main_meta_drill*, orgs_begin_prev_month, retained_orgs_prev_month, lr_prev_month]
  }

# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------
# Linked Fields
# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------

  dimension: kpi_breakdown_links {
    group_label: "Linked Fields"
    type:  string
    sql: 'See Retention KPI Details'   ;;
    link: {
      label: "KPI Breakdown"
      url: "https://deel.cloud.looker.com/dashboards/436?Analysed+Month={{ _filters['churn_and_retention_2mth.analysed_month_month'] | url_encode }}&Grouping+Option={{ _filters['parameters_cs.kpi_grouping_option'] | url_encode }}"    }
    link: {
      label: "Cohort Visualization"
      url: "https://deel.cloud.looker.com/dashboards/340"    }
  }

  dimension: kpi_details_links {
    group_label: "Linked Fields"
    type:  string
    sql: 'See Churn/Return Details'   ;;
    link: {
      label: "Churn/Return Stats"
      url: "https://deel.cloud.looker.com/dashboards/464?Analysed+Month={{ _filters['churn_and_retention_2mth.analysed_month_date'] | url_encode }}&Grouping+Option={{ _filters['parameters_cs.kpi_grouping_option'] | url_encode }}"    }
  }


# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------
# PARAMETERS & parameter based fields
# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------

  dimension: date_granularity_field{
    label: "Parameter - Date Granularity"
    label_from_parameter: parameters.date_granularity_param
    sql:
          {% if parameters.date_granularity_param._parameter_value == 'Monthly' %}
            ${analysed_month_month}
          {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
            ${analysed_month_quarter}
          {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
            ${analysed_month_year}
          {% else %}
            ${analysed_month_month}
          {% endif %} ;;
  }

  # --------------------------------------------------------

  dimension: kpi_grouping {
    group_label: "KPI Dimensions"
    label: "Parameter - KPI Grouping"
    label_from_parameter: parameters_cs.kpi_grouping_option
    sql:
          {% if parameters_cs.kpi_grouping_option._parameter_value == 'CSM' %}
            ${customer_success_manager.user_name}
          {% elsif parameters_cs.kpi_grouping_option._parameter_value == 'Company_Segment' %}
            ${organization.company_segment}
          {% elsif parameters_cs.kpi_grouping_option._parameter_value == 'Company_Size' %}
            ${organization.company_size}
          {% elsif parameters_cs.kpi_grouping_option._parameter_value == 'CS_Tier' %}
            ${organization.csm_tier}
          {% elsif parameters_cs.kpi_grouping_option._parameter_value == 'Region' %}
            ${org_country.deel_region}
          {% elsif parameters_cs.kpi_grouping_option._parameter_value == 'Sub_Region' %}
            ${org_country.subregion}
          {% elsif parameters_cs.kpi_grouping_option._parameter_value == 'None' %}
            'Aggregate'
          {% else %}
            NULL
          {% endif %} ;;
  }

# --------------------------------------------------------

  measure: kpi_value {
    group_label: "KPI Measures"
    label: "Parameter - KPI Value"
    label_from_parameter: parameters_cs.kpi_graph_type
    type: number
    sql:  {% if parameters_cs.kpi_graph_type._parameter_value == 'Logo_Retention' %}
            ${logo_retention_v2}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'Logo_Churn' %}
            ${logo_churn_v2}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'MRR_Retention' %}
            ${mrr_retention_v2}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'MRR_Churn' %}
            ${mrr_churn_v2}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'Net_Revenue_Retention' %}
            ${net_revenue_retention_v2}
          {% else %}
            NULL
          {% endif %} ;;
    drill_fields: [main_meta_drill*, analysed_month_date, mrr_at_the_beginning_v2, upsell_mrr_v2, downsell_mrr_v2, churn_risk_mrr_v2, churned_mrr_v2]
    html:
          {% if parameters_cs.kpi_graph_type._parameter_value == 'Logo_Retention' %}
              Logo Retention: {{ logo_retention_v2._rendered_value }} <br>
              Organizations: {{ orgs_at_the_beginning_v2._rendered_value }} <br>
              Retained: {{ retained_orgs_v2._rendered_value }}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'Logo_Churn' %}
              Logo Churn: {{ logo_churn_v2._rendered_value }} <br>
              Organizations: {{ orgs_at_the_beginning_v2._rendered_value }} <br>
              Churned: {{ churned_orgs_v2._rendered_value }}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'MRR_Retention' %}
              MRR Retention: {{ mrr_retention_v2._rendered_value }} <br>
              MRR (Adj): {{ mrr_at_the_beginning_v2_adjusted._rendered_value }} <br>
              Retained: {{ retained_mrr_v2._rendered_value }}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'MRR_Churn' %}
              MRR Churn: {{ mrr_churn_v2._rendered_value }} <br>
              MRR (Adj): {{ mrr_at_the_beginning_v2_adjusted._rendered_value }} <br>
              Churned: {{ churned_mrr_v2._rendered_value }}
          {% elsif parameters_cs.kpi_graph_type._parameter_value == 'Net_Revenue_Retention' %}
              Net Revenue Retention: {{ net_revenue_retention_v2._rendered_value }} <br>
              MRR (Adj): {{ mrr_at_the_beginning_v2_adjusted._rendered_value }} <br>
              Upsell: {{ upsell_mrr_v2._rendered_value }} <br>
              Downsell: {{ downsell_mrr_v2._rendered_value }} <br>
              Churned: {{ churned_mrr_v2._rendered_value }}
          {% else %}
              NULL
          {% endif %} ;;
    link: {
      label: "KPI fields by CSM"
      url: "{{ kpi_value_drill_csm._link }}&sorts=churn_and_retention_2mth.churned_mrr_v2+asc" }
    link: {
      label: "KPI fields by Org"
      url: "{{ kpi_value_drill_org._link }}&sorts=churn_and_retention_2mth.churned_mrr_v2+asc" }
    link: {
      label: "Revenue fields by CSM (Top 20 MRR)"
      url: "
      {% assign vis_config = '{\"type\": \"looker_bar\", \"stacking\" : \"normal\"}' %}
    {{ kpi_drill_rev_csm._link }}&sorts=churn_and_retention_2mth.mrr_at_the_beginning_v2_adjusted+desc&vis_config={{ vis_config | encode_uri }}&toggle=dat,pik,vis&limit=20" }
    link: {
      label: "Revenue fields by Org (Top 20 MRR)"
      url: "
      {% assign vis_config = '{\"type\": \"looker_bar\", \"stacking\" : \"normal\"}' %}
    {{ kpi_drill_rev_org._link }}&sorts=churn_and_retention_2mth.mrr_at_the_beginning_v2_adjusted+desc&vis_config={{ vis_config | encode_uri }}&toggle=dat,pik,vis&limit=20" }
  }

  measure: kpi_value_drill_csm {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${kpi_value} ;;
    drill_fields: [cs_agg_csm_grouping*, churned_mrr_v2, logo_retention_v2, logo_churn_v2, mrr_retention_v2, mrr_churn_v2, net_revenue_retention_v2]
  }

  measure: kpi_value_drill_org {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${kpi_value} ;;
    drill_fields: [cs_agg_org*, churned_mrr_v2, logo_retention_v2, logo_churn_v2, mrr_retention_v2, mrr_churn_v2, net_revenue_retention_v2]
  }

  measure: kpi_drill_rev_csm {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${kpi_value} ;;
    drill_fields: [cs_agg_csm_grouping*, mrr_at_the_beginning_v2, upsell_mrr_v2, downsell_mrr_v2, churn_risk_mrr_v2, churned_mrr_v2]
  }

  measure: kpi_drill_rev_org {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${kpi_value} ;;
    drill_fields: [cs_agg_org*, mrr_at_the_beginning_v2, upsell_mrr_v2, downsell_mrr_v2, churn_risk_mrr_v2, churned_mrr_v2]
  }

# --------------------------------------------------------

  measure: cohort_field_numer {
    group_label: "Cohort Measures"
    label: "Parameter - Cohort Field Numer"
    label_from_parameter: parameters_cs.cohort_value_type
    type: sum
    sql:  {% if parameters_cs.cohort_value_type._parameter_value == 'Logo_Retention' %}
            ${TABLE}."ACTIVE_ORG"
          {% elsif parameters_cs.cohort_value_type._parameter_value == 'Revenue_Retention' %}
            ${TABLE}."CURRENT_REVENUE"
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }

  measure: cohort_field_denom {
    group_label: "Cohort Measures"
    label: "Parameter - Cohort Field Denom"
    label_from_parameter: parameters_cs.cohort_value_type
    type: sum
    sql:  {% if parameters_cs.cohort_value_type._parameter_value == 'Logo_Retention' %}
            ${TABLE}."NEW_ORGS_V2"
          {% elsif parameters_cs.cohort_value_type._parameter_value == 'Revenue_Retention' %}
            ${TABLE}."NEW_MRR_V2"
          {% else %}
            NULL
          {% endif %} ;;
    value_format: "0"
  }

  # --------------------------------------------------------

  dimension: monthly_ordering {
    hidden: yes
    type:  number
    label_from_parameter: parameters_cs.cohort_phase_type
    sql:
          {% if parameters_cs.cohort_phase_type._parameter_value == "'Monthly'" %}
            ${month_since_start}
          {% else %}
            NULL
          {% endif %} ;;
  }

  dimension: month_since_param {
    group_label: "Cohort Dimensions"
    label: "Parameter - Months Since"
    label_from_parameter: parameters_cs.cohort_phase_type
    sql:
          {% if parameters_cs.cohort_phase_type._parameter_value == "'Monthly'" %}
            ${month_since_start}
          {% elsif parameters_cs.cohort_phase_type._parameter_value == "'CS Phases'" %}
            ${month_since_start_groups}
          {% elsif parameters_cs.cohort_phase_type._parameter_value == "'Sales Phases'" %}
            ${month_since_start_groups_sales}
          {% else %}
            NULL
          {% endif %} ;;
    order_by_field: monthly_ordering
  }

# ---------------------------------------------------------

  measure: churn_final_value {
    group_label: "Churn/Return Measures"
    label: "Parameter - Churn Final Value"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'logo' %}
            ${churn_final_orgs_rate}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'mrr' %}
            ${churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
    drill_fields: [main_meta_drill*, analysed_month_date, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, orgs_at_the_beginning_v2, churn_final_orgs]
    html:
          {% if parameters_cs.churn_metric_param._parameter_value == 'logo' %}
            Logo Churn Final: {{ churn_final_orgs_rate._rendered_value }} <br>
            Orgs at beginning: {{ orgs_at_the_beginning_v2._rendered_value }} <br>
            Orgs Churn Final: {{ churn_final_orgs._rendered_value }} <br>
            Avg Months Till Final Churn: {{ avg_month_till_final_churn._rendered_value }}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'mrr' %}
            MRR Churn Final: {{ churn_final_mrr_rate._rendered_value }} <br>
            MRR at beginning (Adj): {{ mrr_at_the_beginning_v2_adjusted._rendered_value }} <br>
            MRR Churn Final: {{ churn_final_mrr._rendered_value }} <br>
            Avg Churn Final: {{ avg_churn_final_mrr._rendered_value }}
          {% else %}
            NULL
          {% endif %} ;;
    link: {
      label: "Churn final fields by CSM"
      url: "{{ churn_final_drill_csm._link }}&sorts=churn_and_retention_2mth.churn_final_mrr+asc"
    }
    link: {
      label: "Churn final fields by Org"
      url: "{{ churn_final_drill_org._link }}&sorts=churn_and_retention_2mth.churn_final_mrr+asc"
    }
  }

  measure: churn_final_drill_csm {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${churn_final_value} ;;
    drill_fields: [cs_agg_csm_grouping*, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, churn_final_mrr_rate, orgs_at_the_beginning_v2, churn_final_orgs, churn_final_orgs_rate]
  }

  measure: churn_final_drill_org {
    hidden:  yes
    type: number
    value_format: "0.00\%"
    sql: ${churn_final_value} ;;
    drill_fields: [cs_agg_org*, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, churn_final_mrr_rate, orgs_at_the_beginning_v2, churn_final_orgs, churn_final_orgs_rate]
  }

  # --------------------------------------------------------

  measure: churn_return_graph_logo_1 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph Logo 1"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'logo' %}
            ${logo_churn_v2}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'logomrr' %}
            ${logo_churn_v2}
          {% else %}
            NULL
          {% endif %} ;;
    drill_fields: [main_meta_drill*, analysed_month_date, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, orgs_at_the_beginning_v2, churn_final_orgs]
  }

  measure: churn_return_graph_logo_2 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph Logo 2"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'logo' %}
            ${prior_churn_final_logo_rate}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'logomrr' %}
            ${prior_churn_final_logo_rate}
          {% else %}
            NULL
          {% endif %} ;;
    drill_fields: [main_meta_drill*, analysed_month_date, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, orgs_at_the_beginning_v2, churn_final_orgs]
  }

  measure: churn_return_graph_logo_3 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph Logo 3"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'logo' %}
            ${forecast_churn_final_logo_rate}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'logomrr' %}
            ${forecast_churn_final_logo_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_months_1 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph Months 1"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'monthstillreturn' %}
            ${avg_month_return_2mth}
          {% else %}
            NULL
          {% endif %} ;;
  }

  measure: churn_return_graph_mrr_1 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph MRR 1"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'mrr' %}
            ${mrr_churn_v2}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'logomrr' %}
            ${mrr_churn_v2}
          {% else %}
            NULL
          {% endif %} ;;
    drill_fields: [main_meta_drill*, analysed_month_date, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, orgs_at_the_beginning_v2, churn_final_orgs]
  }

  measure: churn_return_graph_mrr_2 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph MRR 2"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'mrr' %}
            ${prior_churn_final_mrr_rate}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'logomrr' %}
            ${prior_churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
    drill_fields: [main_meta_drill*, analysed_month_date, mrr_at_the_beginning_v2_adjusted, churn_final_mrr, orgs_at_the_beginning_v2, churn_final_orgs]
  }

  measure: churn_return_graph_mrr_3 {
    group_label: "Churn/Return Measures - Forecast"
    label: "Parameter - Graph MRR 3"
    label_from_parameter: parameters_cs.churn_metric_param
    type: number
    value_format: "0.00%"
    sql:  {% if parameters_cs.churn_metric_param._parameter_value == 'mrr' %}
            ${forecast_churn_final_mrr_rate}
          {% elsif parameters_cs.churn_metric_param._parameter_value == 'logomrr' %}
            ${forecast_churn_final_mrr_rate}
          {% else %}
            NULL
          {% endif %} ;;
  }

# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------
# SETS - drill fields
# --------------------------------------------------------
# --------------------------------------------------------
# --------------------------------------------------------


  set: main_meta_drill{
    fields: [
      customer_success_manager.user_name,
      organization.company_name
    ]
  }

  set: main_meta_drill_with_month{
    fields: [
      main_meta_drill*,
      analysed_month_date,
      activity_type
    ]
  }

  set: main_count_drill{
    fields: [
      new_orgs_v2,
      orgs_at_the_beginning_v2,
      upsell_orgs_v2,
      downsell_orgs_v2,
      churn_risk_orgs_v2,
      churned_orgs_v2,
      retained_orgs_v2

    ]
  }

  set: main_rev_drill{
    fields: [
      new_mrr_v2,
      mrr_at_the_beginning_v2,
      upsell_mrr_v2,
      downsell_mrr_v2,
      retained_mrr_v2,
      churn_risk_mrr_v2,
      churned_mrr_v2
    ]
  }

  # parameter graphing sets

  set: cs_agg_csm_grouping{
    fields: [
      customer_success_manager.user_name,
      kpi_grouping
    ]
  }

  set: cs_agg_org{
    fields: [
      customer_success_manager.user_name,
      organization.company_name
    ]
  }

  # churn and return sets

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
