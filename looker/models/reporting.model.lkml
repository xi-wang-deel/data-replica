connection: "snowflake_analytics"

# Source schema includes

include: "../views/reporting/*/rpt_pending_revenue_forecast.view.lkml"
include: "../views/reporting/*/*rpt_currency_balance_daily.view.lkml"
include: "../views/reporting/rpt_high_salary_contracts.view.lkml"
include: "../views/reporting/rpt_large_adhoc_payments.view.lkml"
include: "../views/reporting/rpt_avg_us_salaries_by_state.view.lkml"
include: "../views/reporting/rpt_deel_user_conversations.view.lkml"
include: "../views/reporting/rpt_product_pipeline_forecast.view.lkml"
include: "../views/reporting/rpt_product_pipeline_stage_analysis.view.lkml"

# Specific other schemas includes, order alphabetically

include: "../views/dbt_marketing/salesforce_accounts.view.lkml"
include: "../views/dbt_marketing/*/salesforce_users.view.lkml"

include: "../views/dbt_postgres_rds/dim_organization.view.lkml"


################
#---EXPLORES---#
################


explore: rpt_high_salary_contracts {
  description: "Contracts with salaries with more than $300k USD annual salary."
  label: "High Salary Contracts (> $300k USD)"
}

explore: rpt_large_adhoc_payments {
  description: "One-off payments greater than $40k USD"
  label: "Large Ad Hoc Payments (> $40k USD)"
}

explore: rpt_pending_revenue_forecast {
  description: "Predicts the monthly revenue that will be paid based on historic payments in order to know when we’re really behind vs when payments are just lagging."
  label: "Revenue paid vs Predicted to be paid"
}

explore: rpt_avg_us_salaries_by_state {
  label: "Average US Salaries by State"
  description: "Average and Median salaries by US State"
}

explore: rpt_deel_user_conversations {
  label: "Deel IQ User Conversations"
  view_label: "Deel IQ User Conversations"
  join: salesforce_accounts {
    view_label: "Salesforce Accounts"
    fields: [account_owner_id_current]
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.organization_id} = cast(${rpt_deel_user_conversations.organization_id} as varchar) ;;
  }

  join: salesforce_users {
    view_label: "Salesforce Users Properties"
    fields: [name, region, sub_region, segment, team, manager]
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${salesforce_users.user_id};;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_deel_user_conversations.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: rpt_currency_balance_daily {
  label: "Daily Currency Balance"
  description: "The main goal of this table is to calculate projected balance revenue to assess Pay-Ins 2024 Q1 O1KR2."
}

explore: rpt_product_pipeline_forecast {
  label: "Product Pipeline Forecast"
  view_label: "» Product Pipeline Forecast"
  description: "Product-wise forecast of onboardings and new mrr per month"
}

explore: rpt_product_pipeline_stage_analysis {
  label: "Product Pipeline Stage Analysis"
  view_label: "» Product Pipeline Stage Analysis"
  description: "Product winrates and estimated time to onboarding by segment and Salesforce opportunity stage"
}
