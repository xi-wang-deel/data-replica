view: rpt_fintech_revenue_monthly_org_contract {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_finance.rpt_fintech_revenue_monthly_org_contract
   -- if prod -- analytics.dbt_finance.rpt_fintech_revenue_monthly_org_contract
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:09/04/24;;
## Updated date:09/04/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: join_type {
    type: string
    sql: ${TABLE}.join_type ;;
    description: "ref + revious, only previous month or only ref month.
    Checks if unique key exists in the reference month and previous month"
  }

  dimension: contract_aggregation {
    type: string
    sql: coalesce(${TABLE}.contract_aggregation, 'others') ;;
    description: "EOR, GP or IC. Logic from revenue looker dashboard"
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "Categorization of account, eg:
    - Prospect
    - Customer
    - Partner"
  }

  dimension: revenue_type {
    type: string
    sql: ${TABLE}.revenue_type ;;
    description: "Checks if FX spread revenue comes from a New Org or Churn"
  }

  dimension: gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.gmv_usd ;;
    description: "Sum of invoice amount, in USD"
  }

  dimension: fx_payin_spread_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_payin_spread_usd ;;
    description: "Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
  }

  dimension: fx_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_gmv_usd ;;
    description: "Sum of child invoice amount where the currency <> gmv_currency"
  }

  dimension: ratio_fx_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.ratio_fx_gmv_usd ;;
    description: "Reference month GMV / FX GMV"
  }

  dimension: ratio_fx_revenue_fx_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.ratio_fx_revenue_fx_gmv _usd ;;
    description: "Reference month 'FX GMV / FX Spread revenue'"
  }

  dimension: previous_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_gmv_usd ;;
    description: "Previous month GMV, in USD"
  }

  dimension: previous_fx_payin_spread_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_fx_payin_spread_usd ;;
    description: "Previous month FX pay-in spread, in USD"
  }

  dimension: previous_fx_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_fx_gmv_usd ;;
    description: "Previous month FX GMV, in USD"
  }

  dimension: previous_ratio_fx_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_ratio_fx_gmv_usd ;;
    description: "Previous month 'FX GMV / GMV'"
  }

  dimension: previous_ratio_fx_revenue_fx_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_ratio_fx_revenue_fx_gmv_usd ;;
    description: "Previous month 'FX GMV / FX Spread revenue'"
  }

  dimension: fx_revenue_diff_usd {
    type: number
    group_label: " FX Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_revenue_diff_usd ;;
    description: "FX spread revenue MoM difference"
  }

  dimension: hypothetical_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.hypothetical_gmv_usd ;;
    description: "Reference month GMV, if it had the same FX GMV and FX spread as the previous month"
  }

  dimension: fx_impact_gmv_usd {
    type: number
    group_label: " FX Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_impact_gmv_usd ;;
    description: "Impact on revenue if the reference month had previous month GMV"
  }

  dimension: fx_impact_fx_gmv_usd {
    type: number
    group_label: " FX Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_impact_fx_gmv_ratio_usd ;;
    description: "Impact on revenue if the reference month had previous month 'FX GMV / GMV'"
  }

  dimension: fx_impact_fx_revenue_usd {
    type: number
    group_label: " FX Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_impact_revenue_fx_ratio_usd ;;
    description: "Impact on revenue if the reference month had previous month 'FX GMV / FX Spread revenue'"
  }

  dimension: fx_residual_usd {
    type: number
    group_label: " FX Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_residual_usd ;;
    description: "Difference due of 'revenue_diff + impact_gmv + impact_fx_gmv_ratio + impact_revenue_fx_ratio'"
  }

  dimension: is_churn {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_churn ;;
    description: "True/False - if the the last payment for this organization was made more than 2 month ago then it is considered churned"
  }

  dimension_group: ref {
    type: time
    timeframes: [month]
    sql: ${TABLE}.month ;;
    description: "Month of reference"
  }

  dimension_group: previous {
    type: time
    timeframes: [month]
    sql: ${TABLE}.previous_month ;;
    description: "Previous month"
  }

  dimension_group: max_churn {
    type: time
    timeframes: [month]
    sql: ${TABLE}.max_churn_month ;;
    description: "Month that most recent churn event was recorded. This does not include the current incomplete month."
  }

  dimension_group: first_due {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_due_date ;;
    description: "First due date of the invoice"
  }

  dimension_group: first_payment {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_payment_date ;;
    description: "Date of the first paid invoice per organization (only consider type PAYMENT)"
  }

  dimension_group: last_saas_revenue {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_saas_revenue_date ;;
    description: "Most recent timestamp of SaaS revenue recorded in the revenue tables.
    * Notes:
    * This only includes values where revenue is attributed to a contract ID.
    * This only includes revenue streams where is_saas = true."
  }

#}

}
