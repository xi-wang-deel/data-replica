connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
include: "../views/dbt_zendesk/*/*.view.lkml"
include: "../views/dbt_jira/*/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_product/*.view.lkml"
include: "../views/dbt_product/api/*/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"
include: "../views/dbt_product/deel_ai/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_emails/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_product/base/*.view.lkml"
include: "../views/dbt_product/refined/*.view.lkml"
include: "../views/dbt_payroll/*/*/*.view.lkml"
include: "../views/dbt_contracts/base/*.view.lkml"
include: "../views/dbt_core/*/*.view.lkml"
include: "../views/dbt_core/*/*.view.lkml"



################
#---EXPLORES---#
################

explore: deel_premium {
  join: client {
    from: dim_profile
    relationship: many_to_one
    sql_on: ${deel_premium.client_profile_id} = ${client.profile_id} ;;
  }
}

explore: dim_user {
  label: "Product Users"
}

explore: clients {
  from: dim_profile
  sql_always_where: ${clients.profile_type} = 'client' ;;
  label: "Product Clients"
}

explore: shield_msas {
  from: shield_msas
}

explore: fact_external_api_logs {
  hidden: yes
  label: "API Usage"
  join: fact_organization_activity {
    type: full_outer
    relationship: many_to_one
    sql_on: ${fact_external_api_logs.requested_month} = ${fact_organization_activity.activity_month}
      and ${fact_external_api_logs.organization_id} = ${fact_organization_activity.organization_id};;
  }

  join: dim_organization {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_external_api_logs.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: fact_contracts {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_external_api_logs.resource_id} = ${fact_contracts.contract_oid}
        and ${fact_external_api_logs.resource} = 'contracts';;
  }

  join: fact_hourly_report {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_external_api_logs.resource_id} = ${fact_hourly_report.hourly_report_id}
      and ${fact_external_api_logs.resource} = 'timesheets';;
  }
}

explore: fact_api_org_monthly_activity {
  label: "API Organization Monthly Activity"
  view_label: "» Fact API Org Monthly Activity"
  description: "This table returns active months organizations using API. One row per organization_id per month. Active implies that organization is actively using Deel API or has a webhook subscription in a given month."
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_api_org_monthly_activity.organization_id} = ${dim_organization.organization_id} ;;
  }
  join:  fact_organization_monthly {
    from: fact_organization_monthly
    type: full_outer
    relationship: many_to_many
    sql_on: ${fact_api_org_monthly_activity.activity_month_month} = ${fact_organization_monthly.date_month}
      and ${fact_api_org_monthly_activity.organization_id} = ${fact_organization_monthly.organization_id};;
  }

}

explore: fact_api_org_daily_activity {
  label: "API Organization Daily Activity"
  view_label: "» Fact API Org Daily Activity"
  description: "This table returns active days organizations using API. One row per resource per organization_id per day. It shows the successful API requests made for the organization per resource "
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_api_org_daily_activity.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: fact_webhook_events {
  label: "Webhook Activity"
  view_label: "» Fact Webhook Events"
  description: "This model returns webhook events, one row per event. Every webhook subscription by the client results in Deel sending events to the url in webhook subscription."

}

explore: fact_api_requests {
  label: "API Activity"
  view_label: "» Fact API Requests"
  description: "This model returns API requests (calls) to Deel API, one row per request."

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_api_requests.organization_id};;
  }

  join: dim_profile {
    view_label: "Client Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_api_requests.profile_id} = ${dim_profile.profile_id} ;;
  }
}


explore: data_access_tokens_compliance  {
  hidden: yes
  label: "OAuth Usage"
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${data_access_tokens_compliance.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: data_clients_compliance {
    type: left_outer
    relationship: many_to_one
    sql_on: ${data_access_tokens_compliance.client_id} = ${data_clients_compliance.client_id};;
  }

  join: webhooks {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${webhooks.organization_id};;
  }
}

explore: integrations {
  hidden: yes
  from: fact_integrations
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${integrations.organization_id};;
  }
}

explore: integrations_activity {
  hidden: yes
  from: fact_integrations_activity
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${integrations_activity.organization_id};;
  }
  join: customer_success_manager {
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: fact_resources_slack {
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_resources_slack.integration_id} = ${integrations_activity.integration_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
  }

explore: integrations_churn_and_retention{
  hidden: yes
  from: fact_integrations_churn_and_retention
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${integrations_churn_and_retention.organization_id};;
  }
}


explore: fact_organization_activity {
  hidden: yes
  label: "Integrations Contracts"
  join: fact_integrations_activity {
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_organization_activity.activity_month} = ${fact_integrations_activity.date_month}
        and ${fact_organization_activity.organization_id} = ${fact_integrations_activity.organization_id}
        and ${fact_integrations_activity.is_month_last_day_or_now} = true;;
  }

  join: fact_integrations_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_organization_activity.activity_month} = ${fact_integrations_org_activity.activity_month_month}
      and ${fact_organization_activity.organization_id} = ${fact_integrations_org_activity.organization_id} ;;
  }

  join: fact_external_api_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_organization_activity.activity_month} = ${fact_external_api_org_activity.activity_month_month}
        and ${fact_organization_activity.organization_id} = ${fact_external_api_org_activity.organization_id} ;;
  }

  join: fact_connectivity_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_organization_activity.activity_month} = ${fact_connectivity_org_activity.activity_month_month}
      and ${fact_organization_activity.organization_id} = ${fact_connectivity_org_activity.organization_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id};;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
}

explore: fact_invoices {
  hidden: yes
  label: "Integrations GMV"
  sql_always_where: ${is_parent_invoice} = true and ${status} = 'paid' and ${type} not in ('REFUND_STATEMENT', 'CREDIT_NOTE') ;;

  join: fact_external_api_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.organization_id} = ${fact_external_api_org_activity.organization_id}
      and ${fact_invoices.paid_month} = ${fact_external_api_org_activity.activity_month_month};;
  }

  join: fact_integrations_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_integrations_org_activity.organization_id} = ${fact_invoices.organization_id}
      and ${fact_integrations_org_activity.activity_month_month} = ${fact_invoices.paid_month} ;;
  }

  join: fact_connectivity_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_connectivity_org_activity.organization_id} = ${fact_invoices.organization_id}
      and ${fact_connectivity_org_activity.activity_month_month} = ${fact_invoices.paid_month} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_invoices.organization_id};;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
}


explore: revenues {
  hidden: yes
  label: "Integrations Revenue"
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: fact_integrations_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_integrations_org_activity.organization_id} = ${revenues.organization_id}
      and ${fact_integrations_org_activity.activity_month_month} = ${revenues.revenue_month} ;;
  }

  join: fact_external_api_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_external_api_org_activity.organization_id} = ${revenues.organization_id}
      and ${fact_external_api_org_activity.activity_month_month} = ${revenues.revenue_month} ;;
  }

  join: fact_connectivity_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${revenues.revenue_month} = ${fact_connectivity_org_activity.activity_month_month}
      and ${revenues.organization_id} = ${fact_connectivity_org_activity.organization_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${revenues.organization_id};;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
}

# to be depreacted below this line ----------------
explore: integrations_usage_expense_management {
  hidden: yes
  from: fact_resources_expense
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_expense_management.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_usage_bookkeeping {
  hidden: yes
  from: fact_resources_bookkeeping
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_bookkeeping.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_usage_ats {
  hidden: yes
  from: fact_resources_ats
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_ats.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_usage_hris {
  hidden: yes
  from: fact_resources_hris
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_hris.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_expense_hourly_report {
  hidden: yes
  from: fact_hourly_report_expense
}

explore: integrations_ats_draft_contracts {
  hidden: yes
  from: fact_draft_contracts_ats
}

explore: integrations_hris_time_offs {
  hidden: yes
  from: fact_time_offs_hris
}

explore: fact_integration_sync_attempts {
  hidden: yes
  view_label: "Integration sync attempts (to deprecate - do not use)"
  description: "This table returns sync attempts of Accounting and HRIS integrations. One row per sync attempt."

  from: fact_integration_sync_attempts
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integration_sync_attempts.organization_id};;
  }
}

explore: fact_gp_integrations_sync_attempts {
  hidden: yes
  view_label: "Integration (Global Payroll) sync attempts  (to deprecate - do not use)"
  description: "This table returns sync attempts of integrations for global payroll (GP). One row per sync attempt."

  from: fact_gp_integrations_sync_attempts
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_gp_integrations_sync_attempts.organization_id};;
  }
}

# to be depreacted above this line ----------------

explore: fact_connectivity_org_monthly_activity {
  label: "Connectivity Org Monthly Activity"
  description: "This table returns active months of organizations using Connectivity products with one row per organization_id per month.
  One organization can have activity on multiple Connectivity product segments e.g. a Deel-built integration, partner-built integration or Deel API. They will be represented in a single row."
  from: fact_connectivity_org_monthly_activity
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_organization_monthly.organization_id} = ${organization.id};;
  }
  join:  fact_organization_monthly {
    from: fact_organization_monthly
    type: full_outer
    relationship: many_to_many
    sql_on: ${fact_connectivity_org_monthly_activity.activity_month_month} = ${fact_organization_monthly.date_month}
      and ${fact_connectivity_org_monthly_activity.organization_id} = ${fact_organization_monthly.organization_id};;
  }

}

explore: tmp_fact_integrations {
  view_label: "» fact integrations"
  description: "This table returns integrations including both Deel-built and partner-built. One row per integration.
_tmp in the naming indicates temporary. Once the old model is deprecated, and downstream models will be updated by this model, the model will be renamed."

  from: tmp_fact_integrations
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${tmp_fact_integrations.organization_id};;
  }
}

explore: fact_integration_syncs {
  view_label: "» Integration sync attempts"
  description: "This table returns sync attempts of Accounting and HRIS integrations. One row per sync attempt."

  from: fact_integration_syncs
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integration_syncs.organization_id};;
  }
}

explore: fact_gp_integration_syncs {
  view_label: "» GP Integration sync attempts"
  description: "This table returns GP integration sync events per day per external employee.
It is designed to find GP sync errors of employees to report on outstanding (unresolved) errors over time."

  from: fact_gp_integration_syncs
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_gp_integration_syncs.organization_id};;
  }
}

explore: fact_eod_gp_integration_errors_daily {
  view_label: "» Daily GP integration errors Eod"
  description: "This table returns the accumulative GP integration sync errors per day."

  from: dim_date
  always_filter: {
    filters:[date_time_month : "after 2023-07-01",
      date_time_date : "before today"
      ]}
  join: error_created {
    from: fact_gp_integration_syncs
    type: left_outer
    fields: [error_created.count_gp_errors,error_created.accumulative_count_gp_errors]
    relationship: many_to_one
    sql_on: ${error_created.sync_created_at_date} = ${fact_eod_gp_integration_errors_daily.date_time_date}
        and ${error_created.rank_error_group} = 1
        and ${error_created.is_outstanding} = 1;;
  }
  join: error_resolved {
    from: fact_gp_integration_syncs
    type: left_outer
    fields: [error_resolved.count_gp_errors,error_resolved.accumulative_count_gp_errors]
    relationship: many_to_one
    sql_on: ${error_resolved.resolved_at_date} = ${fact_eod_gp_integration_errors_daily.date_time_date}
        and ${error_resolved.rank_error_group} = 1
        and ${error_resolved.is_outstanding} = 1
        and ${error_resolved.is_resolved} = 1 ;;

    }
}

explore: fact_integration_monthly_activity {
  label: "Integration Monthly Activity"
  description: "This table returns active months of integrations, with one row per integration per month.
For integrations syncing data, activity means a successful sync in a month. For integrations not syncing data, activity indicates the integration remains active (not deleted).
Active months span from when the integration was first activated until it is deleted or the current month."

  from: fact_integration_monthly_activity
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integration_monthly_activity.organization_id};;
  }
  join:  fact_organization_monthly {
    from: fact_organization_monthly
    type: full_outer
    relationship: many_to_many
    sql_on: ${fact_integration_monthly_activity.activity_month_month} = ${fact_organization_monthly.date_month}
      and ${fact_integration_monthly_activity.organization_id} = ${fact_organization_monthly.organization_id};;
  }
}

explore: fact_org_integration_lifecycle_events {
  label: "Organization Integration Lifecycle"
  description: "This table returns organization lifecycle events on Deel-built integrations, with one row per organization per month. It classifies each month as one of `new`, `reactivation`, `retention`, `churn`, or `inactive`."

  from: fact_org_integration_lifecycle_events
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_org_integration_lifecycle_events.organization_id};;
  }
  join:  fact_organization_monthly {
    from: fact_organization_monthly
    type: full_outer
    relationship: many_to_many
    sql_on: ${fact_org_integration_lifecycle_events.activity_month} = ${fact_organization_monthly.date_month}
      and ${fact_org_integration_lifecycle_events.organization_id} = ${fact_organization_monthly.organization_id};;
  }
}

explore: dim_custom_data_reports {
  label: "Custom Data Reports"
  join: dim_profile {
    view_label: "Client Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_custom_data_reports.client_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_profile.last_organization_id} = ${dim_organization.organization_id} ;;
  }
  }

explore: salary_insights {
  from: fact_salary_insights
  join: seniorities {
    from: dim_seniority
    type: left_outer
    relationship: many_to_one
    sql_on: ${seniorities.seniority_level} = ${salary_insights.seniority_level} ;;
  }
  join: country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${country.alpha_2} = ${salary_insights.country};;
  }
}

explore: fact_referral_invitations {
  join: revenues {
    from: revenues
    relationship: one_to_many
    sql_on: ${fact_referral_invitations.invitee_profile_id} = ${revenues.profile_id} ;;
  }

  join: revenue_stream {
    from: dim_revenue_stream
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: contracts {
    from: fact_contracts
    relationship: one_to_many
    sql_on: ${fact_referral_invitations.invitee_profile_id} = ${contracts.client_profile_id} ;;
  }

  join: invoices {
    from: fact_invoices
    relationship: one_to_many
    sql_on: ${contracts.contract_id} = ${invoices.contract_id} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoices.team_id} = ${team.team_id} ;;
  }
}

explore: fact_referral_emails {}

explore: fact_csat_ratings {
  join: dim_csat_sub_flows {
    from: dim_csat_sub_flows
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_csat_sub_flows.product_review_id} = ${fact_csat_ratings.review_id} ;;
  }

  join: profiles {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_csat_ratings.profile_id} = ${profiles.profile_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${profiles.last_organization_id} = ${organization.id} ;;
  }

}

explore: fact_admin_csat_ratings {
  label: "Admin CSAT Ratings"
  join: dim_user {
    from: dim_user
    view_label: "Users"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_admin_csat_ratings.user_id} = ${dim_user.user_id} ;;
  }
}

explore: signup_and_onboarding {
  label: "Signup and Onboarding"
  join: dim_signup_and_onboarding_steps {
    from: dim_signup_and_onboarding_steps
    type: left_outer
    sql_on: ${signup_and_onboarding.profile_id} = ${dim_signup_and_onboarding_steps.profile_id} ;;
    relationship: one_to_many
  }

  join: profiles {
    from: dim_profile
    relationship: many_to_one
    sql_on: ${signup_and_onboarding.profile_id} = ${profiles.profile_id} ;;
  }

  join: csat_ratings {
    from: fact_csat_ratings
    type: left_outer
    relationship: one_to_many
    sql_on: ${signup_and_onboarding.profile_id} = ${csat_ratings.profile_id} ;;
  }

  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${profiles.last_organization_id} = ${organizations.organization_id} ;;
  }

  join: fact_gp_employments_activity {
    view_label: "GP Employments Activity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.contractor_profile_id} = ${signup_and_onboarding.profile_id} ;;
  }

  join: dim_gp_entities {
    view_label: "GP Entities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_gp_employments_activity.payroll_legal_entity_id} = ${dim_gp_entities.payroll_legal_entity_id} ;;
  }
}

explore: dim_signup_and_onbaording_steps_organizations {
  label: "Signup and Onboarding Organizations"
  from: dim_signup_and_onboarding_steps_organizations

  join: fact_signup_and_onboarding_organizations {
    from: fact_signup_and_onboarding_organizations
    type: inner
    sql_on: ${dim_signup_and_onbaording_steps_organizations.organization_id} = ${fact_signup_and_onboarding_organizations.organization_id} ;;
    relationship: many_to_one
  }

  join: dim_organization {
    from: dim_organization
    type: left_outer
    sql_on: ${dim_organization.organization_id} = ${dim_signup_and_onbaording_steps_organizations.organization_id} ;;
    relationship: one_to_one
  }

}


explore: fact_admin_tags {
  label: "Admin Tags"

  join: dim_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.organization_id} = ${fact_admin_tags.organization_id} ;;
  }

  join: dim_legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_legal_entity.organization_id} = ${fact_admin_tags.organization_id} ;;
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_id} = ${fact_admin_tags.contract_id};;
  }
}


explore: upselling_deel_premium {
  label: "Upselling Deel Premium"
}

explore: upselling_deel_shield {
  label: "Upselling Deel Shield"
}

explore: upselling_deel_advance {
  label: "Upselling Deel Advance"
}

explore: upselling_deel_card {
  label: "Upselling Deel Card"
}

explore: upselling_global_payroll {
  label: "Upselling Global Payroll"
}

explore: upselling_deel_premium_new {
  from: upselling_deel_premium
  label: "Growth Upselling Tools"

  join: upselling_deel_advance {
    from: upselling_deel_advance
    type: full_outer
    relationship: one_to_one
    sql_on: ${upselling_deel_premium_new.date_date} = ${upselling_deel_advance.date_date};;
  }

  join: upselling_deel_card {
    from: upselling_deel_card
    type: full_outer
    relationship: one_to_one
    sql_on: ${upselling_deel_premium_new.date_date} = ${upselling_deel_card.date_date};;
  }

  join: upselling_global_payroll {
    from: upselling_global_payroll
    type: full_outer
    relationship: one_to_one
    sql_on: ${upselling_deel_premium_new.date_date} = ${upselling_global_payroll.date_date};;
  }

  join: upselling_roots {
    from: upselling_roots
    type: full_outer
    relationship: one_to_one
    sql_on: ${upselling_deel_premium_new.date_date} = ${upselling_roots.date_date};;
  }

  join: upselling_background_checks {
    from: upselling_background_checks
    type: full_outer
    relationship: one_to_one
    sql_on: ${upselling_background_checks.date_date} = ${upselling_roots.date_date};;
  }
}

explore: fact_emails {
  from: fact_emails
  label: "Emails"

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.organization_id} = ${fact_emails.last_organization_id};;
  }

  join: dim_profile {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${fact_emails.last_profile_id} ;;
  }

  join: team_roles {
    from: dim_team_profiles
    type: left_outer
    relationship: many_to_many
    sql_on: ${team_roles.profile_id} = ${fact_emails.last_profile_id} ;;
  }

  join: organization_roles {
    from: dim_organization_profiles
    type: left_outer
    relationship: many_to_many
    sql_on: ${organization_roles.organization_id} = ${fact_emails.last_organization_id};;
  }

  join: fact_contracts {
    from: fact_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_oid} = ${fact_emails.email_contract_oid};;
  }

  join: fact_daily_digest_content {
    from: fact_daily_digest_content
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_daily_digest_content.email_id}::varchar = ${fact_emails.email_id}::varchar;;
  }

}

explore: growth_tools_events {
  from: growth_tools_events
  label: "Global Hiring Tools events"

  join: profiles {
    from: dim_profile
    relationship: many_to_one
    sql_on: ${growth_tools_events.global_parameter_profile_id} = ${profiles.profile_id} ;;
  }
}

explore: growth_tools_pageviews {
  from: growth_tools_pageviews
  label: "Global Hiring Tools pageviews"
}

explore: onboarding_kyc_status {
  from: onboarding_kyc_status
  label: "Profile KYC verification"
}

explore: growth_demos_booked {
  from: growth_demos_booked
  label: "Growth Product - Demos booked"
}

explore: manual_screenings_per_active_contractor {
  label: "Manual screenings per active contractor and EOR"
}

explore : website_metrics {
  label: "Growth Product - Website metrics"
}

explore: fact_background_checks {
  label: "Background checks"
  from: fact_background_checks
  join: dim_background_check_accounts {
    from: dim_background_check_accounts
    type: full_outer #full outer because we might have accounts which were rejected, so we have them in accounts, but not in backfround checks
    sql_on: ${fact_background_checks.background_check_account_id} = ${dim_background_check_accounts.background_check_account_id} ;;
    relationship: many_to_one
  }

  join: dim_organization {
    from: dim_organization
    type: left_outer
    sql_on: ${dim_background_check_accounts.organization_id} = ${dim_organization.organization_id} ;;
    relationship: many_to_one
  }

  # added to get the contract type
  join: fact_contracts {
    from: fact_contracts
    type: left_outer #left outer should suffice as this should be the explore for background checks only
    sql_on: ${fact_background_checks.contract_id} = ${fact_contracts.contract_id} ;;
    # keeping many_to_one in case it will be allowed at some point to have multiple background checks for a single contract
    relationship: many_to_one
  }

  join: fact_combined_background_checks {
    from: fact_combined_background_checks
    type: full_outer
    sql_on:  ${fact_background_checks.background_check_id} = ${fact_combined_background_checks.background_check_id};;
    relationship: one_to_one
  }
}

explore: dim_background_check_retention {
label: "Background Checks Retention"
}

explore : fact_integration_survey_answers {
label: "SuperCharge - Integration survey"
   join: dim_integration_survey_answer_items {
      from: dim_integration_survey_answer_items
      type: left_outer #full outer because we might have accounts which were rejected, so we have them in accounts, but not in backfround checks
      sql_on: ${fact_integration_survey_answers.answer_id} = ${dim_integration_survey_answer_items.answer_id} ;;
      relationship: one_to_one
    }

   join: organization {
      from: dim_organization
      type: left_outer
      relationship: one_to_many
      sql_on: ${organization.id} = ${fact_integration_survey_answers.organization_id};; ### use ifnull for the full outer join
    }

   join: profiles {
      from: dim_profile
      type: left_outer
      relationship: many_to_one
      sql_on: ${profiles.profile_id} = ${fact_integration_survey_answers.answered_by_id};; ### use ifnull for the full outer join
    }

   join: users {
      from: dim_user
      type: left_outer
      relationship: many_to_one
      sql_on: ${profiles.users_id} = ${users.user_id};; ### use ifnull for the full outer join
    }
  }

explore: weekly_onboarding_and_activation_metrics {
  label: "Weekly Onboarding and Activation metrics"
}

explore: design_system_health_status_change{}

explore: hris_upselling_heap_events{
  label: "HRIS Upselling Heap Metrics"
}

explore: fact_heap_events {
  label: "Heap Events (All)"
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_heap_events.parameter_organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_profile {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_heap_events.global_parameter_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_heap_events.parameter_contract_oid} = ${fact_contracts.contract_oid} ;;
  }

  join: msa_contracts {
    from: fact_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.shield_msa_contract_id} = ${msa_contracts.contract_id};;
  }

  join: ip_ct {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_heap_events.heap_user_id} = ${ip_ct.heap_user_id};;
  }
}

explore: total_products_per_organization{
  description: "This explore shows the total products per organization comulatively.
  If an organization uses a product, e.g. EOR contracts, then this product will be counted in all other months following the creation of the product.
  The data shown is for Total products, not for active ones."
}

explore: mobility_wait_list_subscriptions{
  description: "This explore shows the number of events coming from the mobility wait list. Every record shows the answers the users give when they fill the
  form for mobility/immigration feature in the app."
}

explore: deel_signed_ndas{
  description: "This explore shows the status of the Deel NDAs that every employee and contractor at Deel had to sign."
}

explore: contractor_document_compliance {
  description: "This explore shows Contractor Compliance with documentation requirements in the onboarding process compared against key milestones like onboarding completion
  and first contractor withdrawal date."

  join: contractor_document_requirements_and_uploads {
    type: left_outer
    relationship: one_to_many
    sql_on: ${contractor_document_compliance.contractor_profile_id} = ${contractor_document_requirements_and_uploads.profile_id} ;;
  }

  join: dim_country {
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor_document_compliance.country} = ${dim_country.alpha_2} ;;
  }

  join: dim_profile {
    type: left_outer
    relationship: one_to_one
    sql_on: ${contractor_document_compliance.contractor_profile_id} = ${dim_profile.profile_id} ;;
  }
}

explore: fact_role_tier_summary{
  description: "This explore shows if an organization is using a new role from the new feature that Platform Team created. Its a custom data mart for an OKR for Q2.2023"
}

explore: total_org_and_team_roles{
  description: "This explore shows if the total roles (team and organization) with their respective org and profile count and total orgs. This explore will be used for Platform team OKRs for Q2.2023"
}

explore: fact_user_activity{
  description: "This explore shows the number of active and blocked users over time in Deel"
}

explore: deel_pto_zendesk_assignments {
  from: deel_pto_employee_status
  join: zendesk_users {
    from: users
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_pto_zendesk_assignments.employee_deel_email} = ${zendesk_users.email} ;;
  }

 #join: dim_deel_org_chart_relationships {
 #  view_label: "Deel Pto Zendesk Assignments"
 #  from: dim_deel_org_chart_relationships
 #  type: left_outer
 #  sql_on: ${deel_pto_zendesk_assignments.employee_deel_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
 #  relationship: many_to_one
 #  fields: [dim_deel_org_chart_relationships.ops_view_pure_set*]
 #}

  join: tickets {
    type: left_outer
    relationship: many_to_one
    sql_on: ${tickets.assignee_id} = ${zendesk_users.id} ;;
    fields: [tickets_view_pure_set*]
  }

  join: groups {
    type: left_outer
    sql_on: ${tickets.group_id} = ${groups.id} ;;
    relationship: many_to_one
  }

  join: employee_country {
    from: dim_country
    type: left_outer
    sql_on: ${tickets.standardised_custom_employee_country} = ${employee_country.country} ;;
    relationship: many_to_one
  }

  join: tickets_comment {
    type: left_outer
    sql_on: ${tickets.id} = ${tickets_comment.ticket_id} ;;
    relationship: one_to_many
  }

}

explore: deel_pto_jira_reassignments {
  from: deel_pto_employee_status
  join: deel_employee_profile {
    from: dim_profile
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_pto_jira_reassignments.profile_id} = ${deel_employee_profile.profile_id} ;;
  }

 #join: dim_deel_org_chart_relationships {
 #  view_label: "Deel Pto Jira Reassignments"
 #  from: dim_deel_org_chart_relationships
 #  type: left_outer
 #  sql_on: ${deel_pto_jira_reassignments.employee_deel_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
 #  relationship: many_to_one
 #  fields: [dim_deel_org_chart_relationships.ops_view_pure_set*]
 #}

  join: jira_tickets {
    from: fact_jira_issues
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_employee_profile.name} = ${jira_tickets.assignee} ;;
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${jira_tickets.id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }
}


explore: tax_form_summaries {
  from: tax_form_summaries

  join: tax_forms {
    from: tax_forms
    type: left_outer
    relationship: many_to_many
    sql_on: ${tax_forms.contractor_id} = ${tax_form_summaries.contractor_id}
          and ${tax_forms.legal_entity_id} = ${tax_form_summaries.legal_entity_id}
          and ${tax_forms.deleted_raw} is null;;
  }

  join: tax_form_1099 {
    from: tax_form_1099
    type: left_outer
    relationship: many_to_many
    sql_on: ${tax_form_1099.tax_form_id} = ${tax_forms.tax_form_id}
            and ${tax_form_1099.tax_year} = ${tax_form_summaries.year}
            and ${tax_form_1099.deleted_raw} is null;;
  }

  join: legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${legal_entity_id} = ${legal_entity.legal_entity_id};;
  }

  join: contracts {
    from: fact_contracts
    type: left_outer
    fields: [contracts.is_shielded, contracts.csm, contracts.csm_email]
    relationship: many_to_one
    sql_on: ${tax_form_summaries.contractor_id} = ${contracts.worker_profile_id};;
  }

  join: profiles {
    from: dim_profile
    type: left_outer
    fields: [profiles.tax_residence_country, profiles.citizen_country, profiles.company_type, profiles.profile_type]
    relationship: many_to_one
    sql_on: ${contracts.worker_profile_id} = ${profiles.profile_id};;
  }
}

explore: application_survey_submissions {
  from: application_survey_submissions
  label: "App Store Survey Results"

  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${application_survey_submissions.organization_id} = ${organizations.organization_id};;
  }
}

explore: golden_deel {
  from:  golden_deel
  view_label: "» Golden Deel"

  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${golden_deel.organization_id} = ${organizations.organization_id};;
  }

  join: customer_success_manager {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organizations.csm_id} = ${customer_success_manager.user_id} ;;
  }
}

explore: golden_deel_history {
  from:  golden_deel_history
  view_label: "» Golden Deel history"

  join: golden_deel_max_adoption_per_org {
    from: golden_deel_max_adoption_per_org
    type: left_outer
    relationship: one_to_one
    sql_on: ${golden_deel_history.organization_id} = ${golden_deel_max_adoption_per_org.organization_id};;
  }

  join: golden_deel {
    from: golden_deel
    type: left_outer
    relationship: one_to_one
    sql_on: ${golden_deel_max_adoption_per_org.organization_id} = ${golden_deel.organization_id};;
  }

  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${golden_deel_history.organization_id} = ${organizations.organization_id};;
  }

  join: customer_success_manager {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organizations.csm_id} = ${customer_success_manager.user_id} ;;
  }
}


explore: fact_compliance_documents {
  from: fact_compliance_documents
  view_label: "Compliance Documents"
}


explore: contract {
  from: fact_contracts
  label: "Verification Team Explore"
  view_label: "SP Contracts"

  ######## Supporting Tables #########

  join: dim_organization {
    from: dim_organization
    view_label: "SP Organization"
    type: full_outer
    relationship: many_to_one
    sql_on: ${contract.organization_id} = ${dim_organization.id};;
  }

    join: salesforce_model {
      view_label: "SP Salesforce Model"
      type:  left_outer
      relationship: one_to_many
      sql_on:  ${dim_organization.account_id} = ${salesforce_model.account_id};;
    }

    join: rpt_platform_product_adoption {
      view_label: "SP Product Adoption"
      type:  left_outer
      relationship: one_to_many
      sql_on:  ${dim_organization.organization_id} = ${rpt_platform_product_adoption.organization_id};;
    }

  join: dim_profile {
    view_label: "SP Profile"
    type:  full_outer
    relationship: many_to_many
    sql_on:  ${contract.worker_profile_id} = ${dim_profile.profile_id};;
  }

  join: signup_and_onboarding {
    view_label: "SP Signup and Onboarding"
    type:  left_outer
    relationship: one_to_one
    sql_on:  ${signup_and_onboarding.profile_id} = ${dim_profile.profile_id};;
    fields: [signup_and_onboarding.is_onboarding_completed, signup_and_onboarding.onboarding_completed_datetime_date]
  }

    join: dim_user {
      view_label: "SP User"
      type:  full_outer
      relationship: many_to_one
      sql_on:  ${dim_profile.users_id} = ${dim_user.user_id};;
    }

    join: dim_shareholders {
      view_label: "SP Shareholders"
      type:  full_outer
      relationship: many_to_one
      sql_on:  ${dim_profile.profile_id} = ${dim_shareholders.profile_id};;
    }

  join: fact_contracts_activity {
    view_label: "SP Contracts Activity"
    type:  left_outer
    relationship: one_to_many
    sql_on:  ${contract.contract_id} = ${fact_contracts_activity.contract_id};;
  }

  ######## REVENUES #########

  join: revenues {
    view_label: "REV Contract Revenues"
    type: left_outer
    relationship: one_to_many
    sql_on: ${contract.contract_id} = ${revenues.contract_id} ;;
  }

    join: revenue_stream {
      view_label: "REV Contract Revenue Streams"
      from: dim_revenue_stream
      type: full_outer
      relationship: many_to_one
      sql_on: ${revenue_stream.revenue_stream_id} = ${revenues.revenue_stream_id} ;;
    }

  ######## VERIFICATION #########

    join: fact_user_activity {
      view_label: "VER User Activity"
      type:  left_outer
      relationship: many_to_one
      sql_on:  ${revenues.revenue_date} = ${fact_user_activity.date_date};;
    }

    join: manual_screenings_per_active_contractor {
      view_label: "VER Manual Screenings per Active Contractor"
      type:  left_outer
      relationship: many_to_one
      sql_on:  ${revenues.revenue_date} = ${manual_screenings_per_active_contractor.month_date};;
    }

    join: dim_background_check_retention {
      view_label: "VER BGC Retention"
      type:  left_outer
      relationship: many_to_many
      sql_on:  ${revenues.revenue_date} = ${dim_background_check_retention.first_month_date};;
    }

  join: i9_sections_1 {
    view_label: "VER I9 section 1"
    type: left_outer
    sql_on: ${contract.contract_id} = ${i9_sections_1.contract_id} ;;
    relationship: one_to_many
  }

  join: i9_sections_2 {
    view_label: "VER I9 section 2"
    type: left_outer
    sql_on: ${contract.contract_id} = ${i9_sections_2.contract_id} ;;
    relationship: one_to_many
  }

    join: fact_screenings {
      view_label: "VER Screenings"
      type: left_outer
      sql_on: ${dim_profile.profile_id} = ${fact_screenings.entity_id} ;;
      relationship: one_to_many
    }

    join: fact_cdd1_screenings {
      view_label: "VER CDD1 Screenings"
      type: left_outer
      sql_on: ${dim_profile.profile_id} = ${fact_cdd1_screenings.profile_id} ;;
      relationship: one_to_many
    }

      join: fact_cdd1_checks {
        view_label: "VER CDD1 Checks"
        type: left_outer
        sql_on: ${fact_cdd1_screenings.screening_id} = ${fact_cdd1_checks.screening_id};;
        relationship: one_to_many
      }

    join: fact_cdd2_screenings {
      view_label: "VER CDD2 Screenings"
      type: left_outer
      sql_on: ${dim_profile.profile_id} = ${fact_cdd2_screenings.profile_id} ;;
      relationship: one_to_many
    }

      join: fact_cdd2_checks {
        view_label: "VER CDD2 Checks"
        type: left_outer
        sql_on: ${fact_cdd2_screenings.screening_id} = ${fact_cdd2_checks.screening_id};;
        relationship: one_to_many
      }

    join: onboarding_kyc_status {
      view_label: "VER Onboarding KYC Status"
      type: left_outer
      sql_on: ${dim_profile.profile_id} = ${onboarding_kyc_status.signup_profile_id} ;;
      relationship: one_to_one
    }

  join: fact_background_checks {
    view_label: "VER BGC"
    type: full_outer
    sql_on: ${contract.contract_id} = ${fact_background_checks.contract_id} ;;
    relationship: one_to_one
  }

    join: dim_background_check_accounts {
      view_label: "VER BGC Accounts"
      type: left_outer
      sql_on: ${fact_background_checks.background_check_account_id} = ${dim_background_check_accounts.background_check_account_id} ;;
      relationship: one_to_one
    }

    join: fact_combined_background_checks {
      view_label: "VER BGC Manual vs Product"
      type: full_outer
      sql_on: ${fact_background_checks.background_check_id} = ${fact_combined_background_checks.background_check_id} ;;
      relationship: one_to_one
    }
}

explore: users_activity {
  from: fact_user_daily
  view_label: "Users historical activity"
}

explore: contract_doc {
  from: fact_contracts
  label: "Documents Team Explore"
  view_label: "SP Contracts"

  ######## Supporting Tables #########

  join: organization {
    from: dim_organization
    view_label: "SP Organization"
    type: full_outer
    relationship: many_to_one
    sql_on: ${contract_doc.organization_id} = ${organization.id};;
  }

    join: dim_legal_entity {
      view_label: "SP Legal Entity"
      from: dim_legal_entity
      type: left_outer
      relationship: many_to_one
      sql_on: ${organization.id} = ${dim_legal_entity.organization_id} ;;
    }

    join: salesforce_model {
      view_label: "SP Salesforce Model"
      type:  left_outer
      relationship: one_to_many
      sql_on:  ${organization.account_id} = ${salesforce_model.account_id};;
    }

  join: dim_profile {
    view_label: "SP Profile"
    type:  full_outer
    relationship: many_to_many
    sql_on:  ${contract_doc.worker_profile_id} = ${dim_profile.profile_id};;
  }

    join: dim_user {
      view_label: "SP User"
      type:  full_outer
      relationship: many_to_one
      sql_on:  ${dim_profile.users_id} = ${dim_user.user_id};;
    }

  join: fact_contracts_activity {
    view_label: "SP Contracts Activity"
    type:  left_outer
    relationship: one_to_many
    sql_on:  ${contract_doc.contract_id} = ${fact_contracts_activity.contract_id};;
  }

  ######## DOCUMENTS #########

  join: contractor_document_compliance {
    view_label: "DOC Contractor Document Compliance"
    type:  left_outer
    relationship: many_to_one
    sql_on:  ${contract_doc.worker_profile_id} = ${contractor_document_compliance.contractor_profile_id};;
  }

  join: contractor_document_requirements_and_uploads {
    view_label: "DOC Contractor Documents Requirement & Uploads"
    type: left_outer
    relationship: one_to_many
    sql_on: ${contractor_document_compliance.contractor_profile_id} = ${contractor_document_requirements_and_uploads.profile_id} ;;
  }

    join: dim_public_files {
      view_label: "DOC Uploaded Files"
      type: full_outer
      sql_on: ${organization.organization_id} = ${dim_public_files.organization_id} ;;
      relationship: one_to_many
    }

    join: dim_profile_document_submissions {
      view_label: "DOC Profile Submissions"
      type: left_outer
      sql_on: ${dim_profile.profile_id} = ${dim_profile_document_submissions.profile_id} ;;
      relationship: one_to_many
    }

      join: fact_gp_employments_activity {
        view_label: "DOC GP Employments Activity"
        type: left_outer
        sql_on: ${dim_public_files.organization_id} = ${fact_gp_employments_activity.organization_id} ;;
        relationship: one_to_many
      }

    join: worker_document_requirements {
      view_label: "DOC Custom Documents"
      type: left_outer
      sql_on: ${organization.organization_id} = ${worker_document_requirements.organization_id} ;;
      relationship: one_to_many
    }

    join: rpt_organization_document_summary {
      view_label: "DOC Entity Documents Summary"
      type: left_outer
      sql_on: ${organization.organization_id} = ${rpt_organization_document_summary.organization_id};;
      relationship: one_to_one
    }

    join: dim_organization_document_status {
      view_label: "DOC Entity Documents"
      type: left_outer
      sql_on: ${organization.organization_id} = ${dim_organization_document_status.organization_id};;
      relationship: one_to_many
    }

}

######## DEEL AI #########
explore: fact_deel_ai_users_activity {
    from: fact_deel_ai_users_activity
    label: "Deel AI Users Activity"
    view_label: "Deel AI Users Activity"
    always_filter: {filters:[user_category: "client"]}

  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_ai_users_activity.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: fact_deel_ai_conversations {
  label: "Deel AI conversations"
  view_label: "Deel AI conversations"
  description: "This view shows all deel ai conversations of all user types. Use to analyse cost per query, feedback score, etc. We are not surfacing user info due to the potential in leaking deel internal conversations"

  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_ai_conversations.organization_id} = ${dim_organization.organization_id} ;;
  }
}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}

named_value_format: integer {
  value_format: "0"
}
