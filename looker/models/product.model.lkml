connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_product/*.view.lkml"
include: "../views/dbt_product/api/*/*.view.lkml"
include: "../views/dbt_product/integrations/*.view.lkml"
include: "../views/dbt_product/integrations/*/*.view.lkml"
include: "../views/dbt_product/tax_forms/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_emails/*.view.lkml"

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

explore: heap_events_monitor_test {}

explore: shield_msas {
  from: shield_msas
}

explore: approvals {
  join: fact_contracts {
    from: fact_contracts
    relationship: many_to_one
    sql_on: ${approvals.contract_id} = ${fact_contracts.contract_id} ;;
  }
}

explore: fact_external_api_logs {
  label: "API Usage"
  join: fact_organization_activity {
    type: full_outer
    relationship: many_to_one
    sql_on: ${fact_external_api_logs.response_month} = ${fact_organization_activity.activity_month}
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
    sql_on: ${fact_external_api_logs.contract_oid} = ${fact_contracts.contract_oid} ;;
  }
}

explore: integrations_activity {
  from: fact_integrations_activity
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${integrations_activity.organization_id};;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
}

explore: fact_organization_activity {
  label: "Integrations Contracts"
  join: fact_integrations_activity {
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_organization_activity.activity_month} = ${fact_integrations_activity.date_month}
        and ${fact_organization_activity.organization_id} = ${fact_integrations_activity.organization_id}
        and ${fact_integrations_activity.is_month_last_day_or_now} = true;;
  }

  join: fact_external_api_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_organization_activity.activity_month} = ${fact_external_api_org_activity.activity_month_month}
        and ${fact_organization_activity.organization_id} = ${fact_external_api_org_activity.organization_id} ;;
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
  label: "Integrations GMV"
  sql_always_where: ${is_parent_invoice} = true and ${status} = 'paid' and ${type} not in ('REFUND_STATEMENT', 'CREDIT_NOTE') ;;
  join: fact_integrations_activity {
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_invoices.organization_id} = ${fact_integrations_activity.organization_id}
      and ${fact_invoices.paid_month} = ${fact_integrations_activity.date_month};;
  }

  join: fact_external_api_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.organization_id} = ${fact_external_api_org_activity.organization_id}
      and ${fact_invoices.paid_month} = ${fact_external_api_org_activity.activity_month_month};;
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
  label: "Integrations Revenue"
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: fact_integrations_activity {
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_integrations_activity.organization_id} = ${revenues.organization_id}
      and ${fact_integrations_activity.date_month} = ${revenues.revenue_month} ;;
  }

  join: fact_external_api_org_activity {
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_external_api_org_activity.organization_id} = ${revenues.organization_id}
      and ${fact_external_api_org_activity.activity_month_month} = ${revenues.revenue_month} ;;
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

## deprecated, to delete
explore: integrations {
  label: "Integrations"
  join: fact_organization_activity {
    type: full_outer
    sql_on: ${fact_organization_activity.organization_id} = ${integrations.organization_id}
      and ${fact_organization_activity.activity_month} = ${integrations.day_month};;
    relationship: one_to_one
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ifnull(${fact_organization_activity.organization_id},${integrations.organization_id});; ### use ifnull for the full outer join
  }

  join: account_owner {
    from: dim_salesforce_user
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: client_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${client_country.alpha_2} ;;
  }

  join: churn_and_retention {
    from: churn_and_retention
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${churn_and_retention.organization_id} ;;
  }
}

## deprecated, to delete
explore: integrations_revenues {
  label: "Integrations Revenues"
  from: integrations
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${integrations_revenues.organization_id} = ${organization.id} ;;
  }

  join: revenues {
    from: revenues
    relationship: many_to_one
    sql_on: ${organization.id} = ${revenues.organization_id} ;;
  }

  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }
}

## deprecated, to delete
explore: integrations_invoices {
  label: "Integrations Invoices"
  from: derived_monthly_integrations_count
  join: fact_organization_activity {
    from: fact_organization_activity
    type: full_outer
    relationship: one_to_one
    sql_on: ${fact_organization_activity.organization_id} = ${integrations_invoices.organization_id}
      and ${fact_organization_activity.activity_month} = ${integrations_invoices.month_month};;
  }
}

explore: integrations_usage_expense_management {
  from: fact_resources_expense
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_expense_management.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_usage_bookkeeping {
  from: fact_resources_bookkeeping
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_bookkeeping.organization_id} = ${dim_organization.organization_id} ;;
  }
}


explore: integrations_usage_ats {
  from: fact_resources_ats
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_ats.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_usage_hris {
  from: fact_resources_hris
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${integrations_usage_hris.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: integrations_expense_hourly_report {
  from: fact_hourly_report_expense
}

explore: integrations_ats_draft_contracts {
  from: fact_draft_contracts_ats
}

explore: integrations_hris_time_offs {
  from: fact_time_offs_hris
}

explore: dim_custom_data_reports {
  label: "Custom Data Reports"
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

explore: 1099_legal_entities {
  label: "Tax 1099"
  join: 1099_tax_forms {
    from: 1099_tax_forms
    type: left_outer
    sql_on: ${1099_tax_forms.legal_entity_id} = ${1099_legal_entities.legal_entity_id} ;;
    relationship: one_to_many
  }
}

explore: dim_equities {
  label: "Equities"
  join: client {
    from: dim_profile
    type: left_outer
    sql_on: ${dim_equities.client_id} = ${client.profile_id} ;;
    relationship: many_to_one
  }

  join: contractor {
    from: dim_profile
    relationship: many_to_one
    sql_on: ${dim_equities.contractor_id} = ${contractor.profile_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id} ;;
  }


  join: fact_organization_activity {
    type: full_outer
    sql_on: ${fact_organization_activity.organization_id} = ${dim_equities.organization_id}
    and ${fact_organization_activity.activity_month} = ${dim_equities.created_month};;
    relationship: one_to_one
  }

  join: account_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: client_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${client_country.alpha_2} ;;
  }

  join: fact_contracts {
    from: fact_contracts
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_equities.contract_id} = ${fact_contracts.contract_id} ;;
  }
}

explore: fact_admin_tags {
  label: "Admin Tags"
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
