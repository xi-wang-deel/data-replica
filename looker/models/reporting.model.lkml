connection: "snowflake_analytics"

# Source schema includes

include: "../views/_deprecated_views/*/*/*rpt_large_adhoc_payments.view.lkml"

include: "../views/reporting/*/*/*rpt_avg_us_salaries_by_state.view.lkml"
include: "../views/reporting/*/*/*rpt_currency_balance_daily.view.lkml"
include: "../views/reporting/*/*/*rpt_deel_user_conversations.view.lkml"
include: "../views/reporting/*/*/*rpt_high_salary_contracts.view.lkml"
include: "../views/reporting/*/*/*rpt_pending_revenue_forecast.view.lkml"
include: "../views/reporting/*/*/*rpt_pending_revenue_forecast.view.lkml"
include: "../views/reporting/*/*/*rpt_product_pipeline_sales_forecast.view.lkml"
include: "../views/reporting/*/*/*rpt_product_pipeline_onboardings_forecast.view.lkml"
include: "../views/reporting/*/*/*rpt_product_pipeline_stage_analysis.view.lkml"
include: "../views/reporting/onboarding/*/*rpt_onboarding_contract_attribution.view.lkml"
include: "../views/reporting/ops/refined/rpt_gsc_workbench_coverage.view.lkml"
include: "../views/reporting/payments/base/rpt_us_clients.view.lkml"
include: "../views/reporting/payments/base/rpt_usc_contractors.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"

include: "/looker/views/payroll/global_payroll/*/*dim_gp_entities.view.lkml"

include: "/looker/views/revenue/*/*dim_revenue_stream.view.lkml"
include: "/looker/views/revenue/*/*revenues.view.lkml"

include: "/looker/views/success/*/*cs_onboarding.view.lkml"

################
#---EXPLORES---#
################

explore: rpt_avg_us_salaries_by_state {
  label: "Average US Salaries by State"
  description: "Average and Median salaries by US State"
}

explore: rpt_currency_balance_daily {
  label: "Daily Currency Balance"
  description: "The main goal of this table is to calculate projected balance revenue to assess Pay-Ins 2024 Q1 O1KR2."
}

explore: rpt_deel_user_conversations {
  label: "Deel IQ User Conversations"
  view_label: "Deel IQ User Conversations"
  join: salesforce_accounts {
    view_label: "Salesforce Accounts"
    fields: [account_owner_id_current]
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${salesforce_accounts.organization_id} = cast(${rpt_deel_user_conversations.organization_id} as varchar)
    ;;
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

explore: rpt_gsc_workbench_coverage {
  label: "GSC Workbench Coverage Analysis"
  view_label: "» GSC Workbench Coverage"
  description: "Analysis of agent schedule coverage vs workbench task assignments with SLA tracking and performance metrics for ops teams."
}

explore: rpt_high_salary_contracts {
  description: "Contracts with salaries with more than $300k USD annual salary."
  label: "High Salary Contracts (> $300k USD)"
}

explore: rpt_large_adhoc_payments {
  description: "One-off payments greater than $40k USD"
  label: "Large Ad Hoc Payments (> $40k USD)"
}

explore: rpt_onboarding_contract_attribution {
  label: "Onboarding Contract Attribution"
  view_label: ">> 1.0. Onboarding Contract Attribution"
  join: dim_organization {
    view_label: "1.1. Dim Organization"
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${rpt_onboarding_contract_attribution.organization_id} = ${dim_organization.organization_id}
    ;;
  }
  join: dim_contracts {
    view_label: "1.2. Dim Contracts"
    type: full_outer
    relationship: one_to_one
    fields: [
      dim_contracts.primary_product_code,
      dim_contracts.contract_id,
      dim_contracts.contract_oid,
      dim_contracts.organization_id,
      dim_contracts.created_at_date,
      dim_contracts.created_at_month,
      dim_contracts.msa_created_at_time,
      dim_contracts.activated_at_date,
      dim_contracts.activated_at_date,
      dim_contracts.start_date,
      dim_contracts.first_revenue_date,
      dim_contracts.first_payment_at_date,
      dim_contracts.end_date,
      dim_contracts.termination_created_at_date,
      dim_contracts.termination_end_date_date
    ]
    sql_on:
      ${rpt_onboarding_contract_attribution.contract_id} = ${dim_contracts.contract_id}
    ;;
  }
  join: cs_onboarding {
    view_label: "1.3. CS Onboarding (Success Plan)"
    type: full_outer
    relationship: many_to_one
    sql_on:
      ${rpt_onboarding_contract_attribution.attributed_success_plan_id} = ${cs_onboarding.success_plan_id}
    ;;
  }
  join: salesforce_opportunities {
    view_label: "1.4. Salesforce Opportunities"
    type: full_outer
    relationship: many_to_one
    sql_on:
      ${rpt_onboarding_contract_attribution.attributed_opportunity_id} = ${salesforce_opportunities.opportunity_id}
    ;;
  }
  join: revenues {
    view_label: "1.5. Revenues"
    type: full_outer
    relationship: one_to_many
    sql_on:
      ${rpt_onboarding_contract_attribution.contract_id} = ${revenues.contract_id}
    ;;
  }
  join: revenue_stream {
    from: dim_revenue_stream
    view_label: "1.6. Revenue Stream"
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id}
    ;;
  }
}

explore: rpt_pending_revenue_forecast {
  description: "Predicts the monthly revenue that will be paid based on historic payments in order to know when we’re really behind vs when payments are just lagging."
  label: "Revenue paid vs Predicted to be paid"
}

explore: rpt_product_pipeline_joined_forecast {
  label: "Product Pipeline Joined Forecast"
  description: "Used to QA Salesforce -> Gainsight"
  view_name: rpt_product_pipeline_sales_forecast
  view_label: "» Product Pipeline Sales Forecast"
  join: cs_onboarding {
    view_label: "CS Onboarding"
    type: left_outer
    relationship: one_to_many
    sql_on: ${rpt_product_pipeline_sales_forecast.opportunity_id} = ${cs_onboarding.sf_opportunity_id} ;;
  }
  join: rpt_product_pipeline_onboardings_forecast {
    view_label: "Product Pipeline Onboarding Forecast"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_product_pipeline_onboardings_forecast.cs_onboarding_key} = ${cs_onboarding.unique_key} ;;
  }
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_product_pipeline_sales_forecast.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: salesforce_opportunities {
    from: salesforce_opportunities
    view_label: "Salesforce Opportunities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_product_pipeline_sales_forecast.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
  join: salesforce_accounts {
    view_label: "Salesforce Accounts"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_id} = ${rpt_product_pipeline_sales_forecast.account_id} ;;
  }
  join: dim_gp_entities {
    view_label: "Global Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${rpt_product_pipeline_onboardings_forecast.entity_id} ;;
  }
  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_product_pipeline_onboardings_forecast.entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: rpt_product_pipeline_onboardings_forecast {
  label: "Product Pipeline Onboarding Forecast"
  view_label: "» Product Pipeline Onboarding Forecast"
  description: "Product-wise forecast of onboardings at Gainsight stage and new mrr per month"
  join: cs_onboarding {
    view_label: "CS Onboarding"
    type: left_outer
    relationship: one_to_one
    sql_on: ${rpt_product_pipeline_onboardings_forecast.cs_onboarding_key} = ${cs_onboarding.unique_key} ;;
  }
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_gp_entities {
    view_label: "Global Payroll Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${cs_onboarding.entity_id} ;;
  }
  join: dim_legal_entity {
    view_label: "Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cs_onboarding.entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
  join: salesforce_accounts {
    view_label: "Salesforce Accounts"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_id} = ${dim_organization.account_id} ;;
  }
}

explore: rpt_product_pipeline_sales_forecast {
  label: "Product Pipeline Sales Forecast"
  view_label: "» Product Pipeline Sales Forecast"
  description: "Product-wise forecast of onboardings at Salesforce stage and new mrr per month"
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_product_pipeline_sales_forecast.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: salesforce_opportunities {
    from: salesforce_opportunities
    view_label: "Salesforce Opportunities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_product_pipeline_sales_forecast.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
  join: salesforce_accounts {
    view_label: "Salesforce Accounts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_id} = ${rpt_product_pipeline_sales_forecast.account_id} ;;
  }
}

explore: rpt_product_pipeline_stage_analysis {
  label: "Product Pipeline Stage Analysis"
  view_label: "» Product Pipeline Stage Analysis"
  description: "Product winrates and estimated time to onboarding by segment and Salesforce opportunity stage"
}

explore: rpt_us_clients {
  label: "USC Clients"
  description: "Reporting model about US clients and their contractors, related to payments and wallets."
}

explore: rpt_usc_contractors {
  label: "US Contractors"
  description: "Reporting model about US contractors, related to payments and wallets."
}
