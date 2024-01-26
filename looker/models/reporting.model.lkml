connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/reporting/*.view.lkml"
include: "../views/reporting/base/*.view.lkml"
include: "../views/reporting/refined/*.view.lkml"


################
#---EXPLORES---#
################


explore: rpt_prm_workload {
  description: "This model is a generalised overview on the workload of our payroll managers from month to month"
  label: "PRM Workload"
}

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

  join: salesforce_users_daily {
    view_label: "Salesforce Users Properties"
    fields: [name, region, sub_region, segment, team, manager]
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${salesforce_users_daily.user_id}
      and ${salesforce_users_daily.partition_date} = ${salesforce_users_daily.max_partition_date};;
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
