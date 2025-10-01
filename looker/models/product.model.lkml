connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/product/design_system_health_status_change.view.lkml"



# Specific other schemas includes, order alphabetically

include: "/looker/views/connectivity/*/*.view.lkml"
include: "/looker/views/connectivity/*/*/*.view.lkml"
include: "/looker/views/connectivity/platform_core/*/fact_custom_role_events.view.lkml"
include: "/looker/views/connectivity/platform_core/*/fact_legal_entity_calendar_events.view.lkml"
include: "/looker/views/connectivity/platform_core/*/fact_role_assignments.view.lkml"
include: "/looker/views/connectivity/gtm_tools/*/*fact_demo_account_events.view.lkml"
include: "/looker/views/connectivity/gtm_tools/*/*fact_mysales_users_daily.view.lkml"

include: "/looker/views/contracts/eor/documents/*/*i9_sections_1.view.lkml"
include: "/looker/views/contracts/eor/documents/*/*i9_sections_2.view.lkml"
include: "/looker/views/contracts/shield/*/*shield_msas.view.lkml"
include: "/looker/views/contracts/shield/*/*shield_msas.view.lkml"


include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*fact_contracts_activity.view.lkml"
include: "/looker/views/core/*/*fact_salary_insights.view.lkml"
include: "/looker/views/core/*/*fact_admin_csat_ratings.view.lkml"
include: "/looker/views/core/*/*fact_csat_ratings.view.lkml"
include: "/looker/views/core/*/*fact_user_activity.view.lkml"
include: "/looker/views/core/*/*fact_user_daily.view.lkml"
include: "/looker/views/core/*/*deel_pto_employee_status.view.lkml"
include: "/looker/views/core/*/*tax_form_summaries.view.lkml"
include: "/looker/views/core/*/*tax_forms.view.lkml"
include: "/looker/views/core/*/*tax_form_1099.view.lkml"
include: "/looker/views/core/*/*dim_csat_sub_flows.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_hris_profiles.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_organization_profiles.view.lkml"
include: "/looker/views/core/*/*dim_shareholders.view.lkml"
include: "/looker/views/core/*/*dim_team_profiles.view.lkml"
include: "/looker/views/core/*/*dim_user.view.lkml"
include: "/looker/views/onboarding/*/*metrics_onboarding__product_org_daily.view.lkml"
include: "/looker/views/core/*/*churn_and_retention.view.lkml"
include: "/looker/views/core/*/*fact_profile_events.view.lkml"

include: "/looker/views/core/emails/*/*fact_emails.view.lkml"
include: "/looker/views/core/emails/*/*fact_daily_digest_content.view.lkml"
include: "/looker/views/core/golden_deel/*/*golden_deel.view.lkml"
include: "/looker/views/core/golden_deel/*/*golden_deel_history.view.lkml"
include: "/looker/views/core/golden_deel/*/*golden_deel_max_adoption_per_org.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"
include: "/looker/views/core/utilities/*/*dim_date.view.lkml"



include: "/looker/views/deel_growth/analyses/base/*.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"

include: "/looker/views/deel_hr/*/*dim_custom_data_reports.view.lkml"

include: "/looker/views/machine_learning/*/*fact_deel_ai_wiki_sop_gaps_alerts.view.lkml"

include: "/looker/views/mobile_app/*/*mobile_app_metrics_daily.view.lkml"
include: "/looker/views/mobile_app/*/*mobile_app_ratings.view.lkml"

include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"
include: "/looker/views/ops/jira/*/*fact_jira_slas.view.lkml"
include: "/looker/views/ops/zendesk/*/*groups.view.lkml"
include: "/looker/views/ops/zendesk/*/*tickets.view.lkml"
include: "/looker/views/ops/zendesk/*/*users.view.lkml"
include: "/looker/views/ops/zendesk/*/*zendesk_support_deel__agent_ai_sat_score.view.lkml"

include: "/looker/views/payroll/global_payroll/*/*dim_gp_entities.view.lkml"
include: "/looker/views/payroll/global_payroll/*/*fact_gp_employments_activity.view.lkml"

include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"
include: "/looker/views/platform/*/*fact_role_tier_summary.view.lkml"
include: "/looker/views/platform/*/*total_org_and_team_roles.view.lkml"
include: "/looker/views/platform/*/*/*fact_push_notification_tokens.view.lkml"


include: "/looker/views/onboarding/*/*signup_and_onboarding.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_steps.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_organization_steps.view.lkml"
include: "/looker/views/onboarding/*/*fact_integration_survey_answers.view.lkml"
include: "/looker/views/onboarding/*/*weekly_onboarding_and_activation_metrics.view.lkml"
include: "/looker/views/onboarding/*/*total_products_per_organization.view.lkml"
include: "/looker/views/onboarding/*/*total_products_per_organization.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_organizations.view.lkml"
include: "/looker/views/onboarding/*/*dim_integration_survey_answer_items.view.lkml"
include: "/looker/views/onboarding/*/*dim_public_files.view.lkml"


include: "/looker/views/onboarding/documents/*/*deel_signed_ndas.view.lkml"
include: "/looker/views/onboarding/documents/*/*contractor_document_compliance.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_compliance_documents.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_compliance_documents.view.lkml"
include: "/looker/views/onboarding/documents/*/*contractor_document_requirements_and_uploads.view.lkml"
include: "/looker/views/onboarding/documents/*/*dim_profile_document_submissions.view.lkml"
include: "/looker/views/onboarding/documents/*/*dim_organization_document_status.view.lkml"
include: "/looker/views/onboarding/documents/*/*worker_document_requirements.view.lkml"
include: "/looker/views/onboarding/documents/*/*dim_worker_document_requirements_breakdown.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_secure_vault_files_tags.view.lkml"


include: "/looker/views/onboarding/verifications/*/*fact_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_aml_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd1_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd1_checks.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd2_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd2_checks.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd_core.view.lkml"
include: "/looker/views/onboarding/verifications/*/*onboarding_kyc_status.view.lkml"
include: "/looker/views/onboarding/verifications/*/*manual_screenings_per_active_contractor.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_background_checks.view.lkml"
include: "/looker/views/onboarding/verifications/*/*dim_background_check_retention.view.lkml"
include: "/looker/views/onboarding/verifications/*/*dim_background_check_retention.view.lkml"
include: "/looker/views/onboarding/verifications/*/*dim_background_check_accounts.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_combined_background_checks.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_background_check_settings.view.lkml"


include: "/looker/views/reporting/product/deel_public/*/*rpt_organization_document_summary.view.lkml"
include: "/looker/views/reporting/product/deel_hr/*/*deel_hr_activation.view.lkml"


include: "/looker/views/revenue/*/*dim_revenue_stream.view.lkml"
include: "/looker/views/revenue/*/*revenues.view.lkml"



################
#---EXPLORES---#
################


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

explore: fact_api_org_monthly_activity {
  label: "API Organization Monthly Activity"
  group_label: "Connectivity - API"
  view_label: "» Fact API Org Monthly Activity"
  description: "This table returns active months organizations using API. One row per organization_id per month. Active implies that organization is actively using Deel API or has a webhook subscription in a given month."
  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_api_org_monthly_activity.organization_id} = ${dim_organization.organization_id} ;;
  }


}

explore: fact_api_org_daily_activity {
  label: "API Organization Daily Activity"
  group_label: "Connectivity - API"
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
  group_label: "Connectivity - API"
  view_label: "» Fact Webhook Events"
  description: "This model returns webhook events, one row per event. Every webhook subscription by the client results in Deel sending events to the url in webhook subscription."

}

explore: fact_webhook_subscriptions_monthly {
  label: "Webhook subscriptions monthly"
  group_label: "Connectivity - API"
  view_label: "» Webhook subscriptions monthly"
  description: "This model returns active webhook subscriptions for each month, with one row per month and webhook."

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_webhook_subscriptions_monthly.organization_id};;
  }
}

explore: webhooks  {
  label: "Webhooks"
  group_label: "Connectivity - API"
  from: dim_webhooks
  join: organization {
    from: dim_organization
    relationship: one_to_many
    type: left_outer
    sql_on: ${organization.organization_id} = ${webhooks.organization_id}
      and ${webhooks.is_webhook_enabled} ;;
  }
}

explore: whitelabel_resellers_org  {
  label: "White Label / Reseller organizations"
  group_label: "Connectivity - White Label"
  from: dim_whitelabel_resellers
  view_label: "» White Label / Reseller organizations"
  join: organization {
    from: dim_organization
    relationship: one_to_many
    type: left_outer
    sql_on: ${organization.organization_id} = ${whitelabel_resellers_org.organization_id} ;;
  }
  join: custom_domain_settings {
    from: dim_organization_custom_domains
    relationship: one_to_one
    type: full_outer
    sql_on: ${whitelabel_resellers_org.organization_id} = ${custom_domain_settings.organization_id} ;;
  }
}

explore: fact_whitelabel_reseller_metrics  {
  label: "White Label / Reseller metrics"
  group_label: "Connectivity - White Label"
  view_label: "» White Label / Reseller metrics"
  join: organization {
    from: dim_organization
    relationship: one_to_many
    type: left_outer
    sql_on: ${organization.organization_id} = ${fact_whitelabel_reseller_metrics.organization_id} ;;
  }
}

explore: fact_organization_whitelabel_monthly  {
  label: "Monthly White Label activities"
  group_label: "Connectivity - White Label"
  view_label: "» Monthly White Label activities"
  join: organization {
    from: dim_organization
    relationship: one_to_many
    type: left_outer
    sql_on: ${organization.organization_id} = ${fact_organization_whitelabel_monthly.organization_id} ;;
  }
}

explore: fact_partner_portal_relationships {
  hidden: yes
  label: "Partner Portal Relationships"
  group_label: "Connectivity - Partner Portals"
  from: fact_partner_portal_relationships
  view_label: "» Partner Portal Relationships"

  join: partner_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Partner Organization Details"
    type: left_outer
    sql_on: ${partner_organization.organization_id} = ${fact_partner_portal_relationships.partner_organization_id} ;;
  }
  join: client_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Client Organization Details"
    type: left_outer
    sql_on: ${client_organization.organization_id} = ${fact_partner_portal_relationships.client_organization_id} ;;
  }

  join: dim_whitelabel_resellers {
    from: dim_whitelabel_resellers
    view_label: "Partner White Label Details"
    relationship: one_to_one
    type: full_outer
    sql_on: ${dim_whitelabel_resellers.organization_id} = ${fact_partner_portal_relationships.partner_organization_id} ;;
  }
}

explore: fact_partner_portal_agreements {
  label: "Partner Portal Agreements"
  group_label: "Connectivity - Partner Portals"
  from: fact_partner_portal_agreements
  view_label: "» Partner Portal Agreements"
  description: "This models shows Partner Portal agreements for Deel's partner organizations."

  join: partner_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Partner Organization Details"
    type: left_outer
    sql_on: ${partner_organization.organization_id} = ${fact_partner_portal_agreements.organization_id} ;;
  }
}

explore: fact_parent_child_organizations {
  label: "Parent Child Organization Relationships"
  group_label: "Connectivity - Partner Portals"
  from: fact_parent_child_organizations
  view_label: "» Parent Child Organization Relationships"
description: "This model returns parent-child relationships between organizations, one row per relationship."

  join: parent_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Parent Organization Details"
    type: left_outer
    sql_on: ${parent_organization.organization_id} = ${fact_parent_child_organizations.parent_organization_id} ;;
  }

  join: child_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Child Organization Details"
    type: left_outer
    sql_on: ${child_organization.organization_id} = ${fact_parent_child_organizations.child_organization_id} ;;
  }
}

explore: fact_partner_portal_referrals {
  label: "Partner Portal Referrals"
  group_label: "Connectivity - Partner Portals"
  from: fact_partner_portal_referrals
  view_label: "» Partner Portal Referrals"
  description: "This model returns partner portal referrals, one row per referral."

  join: partner_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Partner Organization Details"
    type: left_outer
    sql_on: ${partner_organization.organization_id} = ${fact_partner_portal_referrals.partner_organization_id} ;;
  }

  join: referral_organization {
    from: dim_organization
    relationship: one_to_many
    view_label: "Referral Organization Details"
    type: left_outer
    sql_on: ${referral_organization.organization_id} = ${fact_partner_portal_referrals.referral_organization_id} ;;
  }
}

explore: fact_partner_portal_users_activity {
  label: "Partner Portal Users Activity"
  group_label: "Connectivity - Partner Portals"
  view_label: "» Partner Portal Users Activity"
  description: "This model returns partner portal users activity, one row per user activity."

  join: organization {
    from: dim_organization
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_partner_portal_users_activity.organization_id} = ${organization.organization_id} ;;
  }

  join: profile {
    from: dim_profile
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_partner_portal_users_activity.profile_id} = ${profile.profile_id} ;;
  }

  join: fact_partner_portal_agreements {
    from: fact_partner_portal_agreements
    relationship: one_to_many
    type: left_outer
    sql_on: ${fact_partner_portal_users_activity.organization_id} = ${fact_partner_portal_agreements.organization_id} ;;

  }
}

explore: fact_api_requests {
  label: "API Activity"
  group_label: "Connectivity - API"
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

explore: fact_api_gmv {
  label: "GMV of Deel API"
  group_label: "Connectivity - API"
  view_label: "» Fact API GMV"
  description: "This model returns GMV of transactions handled by Deel API. It includes various transactions like the amount of off-cycle payments, invoice adjustments, task payments or contract adjustments etc."

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_api_gmv.organization_id};;
  }
}

explore: fact_connectivity_org_monthly_activity {
  label: "Connectivity Org Monthly Activity"
  view_label: "» Connectivity Monthly Metrics"
  group_label: "Connectivity"
  description: "This table returns active months of organizations using Connectivity products with one row per organization_id per month.
  One organization can have activity on multiple Connectivity product segments e.g. a Deel-built integration, partner-built integration or Deel API. They will be represented in a single row."
  from: fact_connectivity_org_monthly_activity
  join: organization {
    from: dim_organization
    view_label: "Connectivity Organization Info"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_connectivity_org_monthly_activity.organization_id} = ${organization.id};;
  }
  join: churn_and_retention {
    from: churn_and_retention
    view_label: "Monthly Churn Metrics (Join with 2 month lag)"
    type: full_outer
    relationship: one_to_one
    sql_on: ${churn_and_retention.organization_id} = ${fact_connectivity_org_monthly_activity.organization_id}
          AND ${churn_and_retention.analysed_month_raw} =  dateadd(month,2, ${fact_connectivity_org_monthly_activity.activity_month_raw}) --connectivity activity has to be before analysed month
          ;;
  }
  join: custom_domain_settings {
    from: dim_organization_custom_domains
    relationship: one_to_one
    view_label: "Org Custom domain dimensions"
    type: left_outer
    sql_on: ${fact_connectivity_org_monthly_activity.organization_id} = ${custom_domain_settings.organization_id} ;;
    }

  join: dim_whitelabel_resellers {
    from: dim_whitelabel_resellers
    view_label: "Org whitelabel resellers dimensions"
    relationship: one_to_one
    type: left_outer
    sql_on: ${fact_connectivity_org_monthly_activity.organization_id} = ${dim_whitelabel_resellers.organization_id} ;;
    }


  join: dim_organization {
    view_label: "Churn and Retention Organization Info"
    relationship: many_to_one
    sql_on: ${churn_and_retention.organization_id} = ${dim_organization.organization_id} ;;
  }

}

explore: fact_integrations {
  view_label: "» fact integrations"
  description: "This table returns integrations including both Deel-built and partner-built with one row per integration."
  group_label: "Connectivity - Integrations"
  from: fact_integrations
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integrations.organization_id};;
  }
}

explore: fact_integration_syncs {
  view_label: "» Integration sync attempts"
  group_label: "Connectivity - Integrations"
  description: "This table returns sync attempts of Accounting and HRIS integrations. One row per sync attempt."
  from: fact_integration_syncs
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integration_syncs.organization_id};;
  }
}

explore: fact_integration_syncs_daily {
  view_label: "» Integration sync attempts Daily"
  group_label: "Connectivity - Integrations"
  description: "This table returns integration sync events per day, designed to track outstanding errors and resolution time. Integration segment could be GP / Accounting."

  from: fact_integration_syncs_daily
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integration_syncs_daily.organization_id};;
  }
}

explore: fact_eod_gp_integration_errors_daily {
  view_label: "» Daily GP integration errors Eod"
  group_label: "Connectivity - Integrations"
  description: "This table returns the accumulative GP integration sync errors per day."
  from: dim_date
  always_filter: {
    filters:[date_time_month : "after 2023-07-01",
      date_time_date : "before today"
      ]}
  join: error_created {
    from: fact_integration_syncs_daily
    type: left_outer
    sql_where: ${error_resolved.integration_segment} = 'gp' ;;
    fields: [error_created.count_gp_errors,error_created.accumulative_count_gp_errors]
    relationship: many_to_one
    sql_on: ${error_created.sync_created_at_date} = ${fact_eod_gp_integration_errors_daily.date_time_date}
        and ${error_created.rank_error_group} = 1
        and ${error_created.is_outstanding} = 1;;
  }
  join: error_resolved {
    from: fact_integration_syncs_daily
    type: left_outer
    sql_where: ${error_resolved.integration_segment} = 'gp' ;;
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
  group_label: "Connectivity - Integrations"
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
}

explore: fact_org_integration_lifecycle_events {
  label: "Organization Integration Lifecycle"
  group_label: "Connectivity - Integrations"
  description: "This table returns organization lifecycle events on Deel-built integrations, with one row per organization per month. It classifies each month as one of `new`, `reactivation`, `retention`, `churn`, or `inactive`."

  from: fact_org_integration_lifecycle_events
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_org_integration_lifecycle_events.organization_id};;
  }

}

explore: fact_gp_integration_metrics {
  label: "GP Integration Metrics"
  group_label: "Connectivity - Integrations"
  description: "This table returns monthly GP integration revenue and GMV metrics for each organization.Note that this model includes only organizations with an active contract during the month and their associated revenue, hence, it doesn't include the entire revenue of GP."
  sql_always_where: ${activity_date} >= '2023-09-01' ;;

  from: fact_gp_integration_metrics
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_gp_integration_metrics.organization_id};;
  }

}

explore: fact_integration_status_events {
  label: "Integration Status Metrics"
  group_label: "Connectivity - Integrations"
  description: "This table provides integration status events, with each row representing a single status event, including additional measures and timestamps for analysis."

  from: fact_integration_status_events
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_integration_status_events.organization_id};;
  }

}

explore: dim_published_integrations {
  label: "Published Integrations"
  group_label: "Connectivity - Integrations published"
  description: "This model contains one row for each published integration on the AppStore."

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
}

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

  join: fact_admin_tags {
    view_label: "Organization Tag"
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${fact_admin_tags.organization_id}  ;;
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

  join: hris_profiles {
    from: dim_hris_profiles
    type: left_outer
    relationship: many_to_many
    sql_on: ${profiles.users_id} = ${hris_profiles.user_id} ;;
  }

  join: fact_admin_tags {
    relationship: one_to_many
    sql_on: ${signup_and_onboarding.profile_id} = ${fact_admin_tags.profile_id} ;;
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

explore: dim_signup_and_onboarding_organization_steps {
  label: "Signup and Onboarding Organizations"
  from: dim_signup_and_onboarding_organization_steps

  join: dim_signup_and_onboarding_organizations {
    from: dim_signup_and_onboarding_organizations
    type: inner
    sql_on: ${dim_signup_and_onboarding_organization_steps.organization_id} = ${dim_signup_and_onboarding_organizations.organization_id} ;;
    relationship: many_to_one
  }

  join: fact_admin_tags {
    from: fact_admin_tags
    type: left_outer
    sql_on: ${dim_organization.organization_id} = ${fact_admin_tags.organization_id} ;;
    relationship: one_to_many
  }

  join: dim_organization {
    from: dim_organization
    type: left_outer
    sql_on: ${dim_organization.organization_id} = ${dim_signup_and_onboarding_organization_steps.organization_id} ;;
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

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.contract_id} = ${fact_admin_tags.contract_id};;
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

####### NOTIFICATIONS #########

explore: fact_emails {
  from: fact_emails
  label: "Emails"

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.organization_id} = ${fact_emails.last_organization_id};;
  }

  join: fact_admin_tags {
    view_label: "Admin Organization Tags"
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${fact_admin_tags.organization_id} ;;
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

  join: dim_contracts {
    from: dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.contract_oid} = ${fact_emails.email_contract_oid};;
  }

  join: fact_daily_digest_content {
    from: fact_daily_digest_content
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_daily_digest_content.email_id}::varchar = ${fact_emails.email_id}::varchar;;
  }

}

explore: profile_push_optin {
  from: dim_profile
  label: "Push Notifications Opt-in"

  join: push_notification_tokens {
    from: fact_push_notification_tokens
    type: left_outer
    relationship: one_to_many
    sql_on: ${profile_push_optin.profile_id} = ${push_notification_tokens.profile_id} ;;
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
  join: dim_contracts {
    from: dim_contracts
    type: left_outer #left outer should suffice as this should be the explore for background checks only
    sql_on: ${fact_background_checks.contract_id} = ${dim_contracts.contract_id} ;;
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


explore: total_products_per_organization{
  description: "This explore shows the total products per organization comulatively.
  If an organization uses a product, e.g. EOR contracts, then this product will be counted in all other months following the creation of the product.
  The data shown is for Total products, not for active ones."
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

}

explore: deel_pto_jira_reassignments {
  from: deel_pto_employee_status
  join: deel_employee_profile {
    from: dim_profile
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_pto_jira_reassignments.profile_id} = ${deel_employee_profile.profile_id} ;;
  }

  join: jira_tickets {
    from: fact_jira_issues
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_employee_profile.name} = ${jira_tickets.assignee_name} ;;
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${jira_tickets.issue_id} = ${jira_slas.issue_id} ;;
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
    from: dim_contracts
    type: left_outer
    fields: [contracts.is_shielded, contracts.csm_name, contracts.csm_email]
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

explore: fact_application_survey_submissions {
  view_label: "» App Store Survey Results"
  description: "This model provides application requests submitted on the App Store, with one row per submitted app."
  group_label: "Connectivity - Integrations"
  from: fact_application_survey_submissions
  join: organizations {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_application_survey_submissions.organization_id} = ${organizations.organization_id};;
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
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${organizations.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: csm_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_success_manager.manager_id} = ${csm_manager.user_id} ;;
  }

  join: golden_deel_max_adoption_per_org {
    view_label: "Golden Deel History Stats per Org"
    from: golden_deel_max_adoption_per_org
    type: left_outer
    relationship: one_to_one
    fields: [deel_hr_first_adoption_date, deel_hr_first_adoption_week, deel_hr_first_adoption_month]
    sql_on: ${golden_deel.organization_id} = ${golden_deel_max_adoption_per_org.organization_id};;
  }

  join: deel_hr_activation {
    view_label: "Deel HR Setup - Requirements Details"
    from: deel_hr_activation
    type: left_outer
    relationship: one_to_one
    fields: [percentage_workers_on_deel,current_total_workforce,current_active_workers,has_used_hris_integration_l90d,has_gp_or_hris_active_workers]
    sql_on: ${golden_deel.organization_id} = ${deel_hr_activation.organization_id};;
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
    from: salesforce_users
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
  from: dim_contracts
  label: "Verification Team Explore"
  view_label: "SP Contracts"

  ######## Supporting Tables #########

  join: dim_organization {
    view_label: "SP Organization"
    type: full_outer
    relationship: many_to_one
    sql_on: ${contract.organization_id} = ${dim_organization.id};;
  }

  join: dim_legal_entity {
    view_label: "SP Legal Entity"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${dim_legal_entity.organization_id};;
  }

  join: dim_gp_entities {
    view_label: "SP GP Entities"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_gp_entities.payroll_legal_entity_id} = ${dim_legal_entity.legal_entity_id}  ;;
  }

    join: metrics_onboarding__product_org_daily {
      view_label: "SP Product Adoption"
      type:  left_outer
      relationship: one_to_many
      sql_on:  ${dim_organization.organization_id} = ${metrics_onboarding__product_org_daily.organization_id};;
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
      sql_on:  ${revenues.revenue_date} = ${fact_user_activity.reporting_date};;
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

    join: fact_cdd_core {
      view_label: "VER CDD Core"
      type: full_outer
      sql_on: ${dim_legal_entity.legal_entity_id} = ${fact_cdd_core.legal_entity_id};;
      relationship: one_to_one
    }

    join: fact_cdd_core_contractors {
      from: fact_cdd_core
      view_label: "VER Contractors CDD Core"
      type: left_outer
      sql_on: ${dim_profile.profile_id} = ${fact_cdd_core_contractors.contractor_id};;
      relationship: one_to_one
    }

    join: fact_aml_screenings {
      view_label: "VER AML Screenings"
      type: left_outer
      sql_on: ${dim_legal_entity.legal_entity_id} = ${fact_aml_screenings.entity_id};;
      relationship: one_to_many
    }

    join: fact_cdd1_screenings {
      view_label: "VER CDD1 Screenings"
      type: left_outer
      sql_on: ${dim_organization.organization_id} = ${fact_cdd1_screenings.organization_id} ;;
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
      sql_on: ${dim_organization.organization_id} = ${fact_cdd2_screenings.organization_id}  ;;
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

    join: fact_background_check_settings {
      view_label: "VER BGC Settings"
      type: left_outer
      sql_on: ${dim_organization.organization_id} = ${fact_background_check_settings.organization_id} ;;
      relationship: one_to_many
    }

    join: fact_combined_background_checks {
      view_label: "VER BGC Manual vs Product"
      type: full_outer
      sql_on: ${fact_background_checks.background_check_id} = ${fact_combined_background_checks.background_check_id} ;;
      relationship: one_to_one
    }
}

explore: mobile_app_metrics {
  from: mobile_app_metrics_daily
  view_label: "Daily Mobile App Metrics"
}

explore: mobile_app_ratings {
  from: mobile_app_ratings
  view_label: "Mobile App Ratings"
}


explore: users_activity {
  from: fact_user_daily
  view_label: "Users historical activity"
}

explore: contract_doc {
  from: dim_contracts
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

    join: fact_secure_vault_files_tags {
      view_label: "DOC File Tags"
      type:  left_outer
      sql_on: ${dim_public_files.file_id} = ${fact_secure_vault_files_tags.file_id} ;;
      relationship: one_to_many
    }

    join: file_uploader_profile {
      from:  dim_profile
      view_label: "DOC File Upload Profile"
      type:  full_outer
      relationship: many_to_many
      sql_on:  ${dim_public_files.uploader_id} = ${file_uploader_profile.profile_id};;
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
        sql_on: ${dim_public_files.organization_id} = ${fact_gp_employments_activity.payroll_organization_id} ;;
        relationship: one_to_many
      }

    join: worker_document_requirements {
      view_label: "DOC Custom Documents"
      type: full_outer
      sql_on: ${organization.organization_id} = ${worker_document_requirements.organization_id} ;;
      relationship: one_to_many
    }

    join: dim_worker_document_requirements_breakdown {
      view_label: "DOC Custom Documents Breakdown"
      type: left_outer
      sql_on: ${worker_document_requirements.worker_document_requirement_id} = ${dim_worker_document_requirements_breakdown.worker_document_requirement_id} ;;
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
    group_label: "Connectivity - Deel AI"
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
  group_label: "Connectivity - Deel AI"
  view_label: "» Deel AI conversations"
  description: "This view shows all deel ai conversations of all user types. Use to analyse cost per query, feedback score, etc. We are not surfacing user info due to the potential in leaking deel internal conversations"

  join: dim_organization {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_ai_conversations.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: dim_profile {
    view_label: "User Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_ai_conversations.profile_id} = ${dim_profile.profile_id} ;;
  }

  join: tickets {
    type: left_outer
    view_label: "Escalated Tickets Info"
    relationship: many_to_one
    sql_on: ${fact_deel_ai_conversations.ticket_ids}[0] = ${tickets.id} ;;
    fields: [tickets_view_pure_set*]
  }

  join: zendesk_support_deel__agent_ai_sat_score {
    view_label: "Ticket AISAT Score"
    relationship: one_to_one
    sql_on: ${tickets.id} = ${zendesk_support_deel__agent_ai_sat_score.ticket_id} ;;
  }
}

explore: fact_deel_ai_agent_conversations {
  from: fact_deel_ai_agent_conversations
  label: "Deel AI Agent conversations"
  group_label: "Connectivity - Deel AI"
  view_label: "Deel AI Agent conversations"
  description: "This provides details of agent conversations on Deel AI, with one row per message."
}

explore: fact_ai_copilot_responses {
  from: fact_ai_copilot_responses
  label: "Deel AI Copilot Responses"
  group_label: "Connectivity - Deel AI"
  view_label: "Deel AI Copilot Responses"
  description: "This table provides AI copilot suggested responses, with one row per suggested response."

  join: tickets {
    type: left_outer
    view_label: "Tickets Info"
    relationship: many_to_one
    sql_on: ${fact_ai_copilot_responses.conversation_id} = ${tickets.deel_ai_conversation_id} ;;
    fields: [tickets_view_pure_set*]
  }

  join: zendesk_support_deel__agent_ai_sat_score {
    view_label: "Ticket AISAT Score"
    relationship: one_to_one
    sql_on: ${tickets.id} = ${zendesk_support_deel__agent_ai_sat_score.ticket_id} ;;
  }

}

explore: fact_profile_events {
  label: "Profile Events"
  view_label: "» Profile Events"
  description: "Table of profile events, usually triggered on Deel admin."

  join: dim_profile {
    view_label: "Profile Type"
    relationship: many_to_one
    fields: [dim_profile.profile_type,dim_profile.is_employee]
    sql_on: ${fact_profile_events.profile_id} = ${dim_profile.profile_id} ;;
  }
}

explore: fact_deel_ai_wiki_sop_gaps_alerts {
  label: "Deel AI SOP Wiki Gap Alerts"
  view_label: "» Deel AI SOP Gap Alerts"
  join: fact_deel_ai_conversations {
    view_label: "Deel AI Conversations Details"
    type: left_outer
    sql_on: ${fact_deel_ai_wiki_sop_gaps_alerts.conversation_id} = ${fact_deel_ai_conversations.conversation_id};;
    relationship: one_to_one
  }
}

######## GTM Tools #########

explore: fact_demo_account_events {
  view_label: "Demo Account Events"
  description: "Data regarding demo account generation attempts"
  join: salesforce_opportunities {
    type: left_outer
    sql_on: ${fact_demo_account_events.salesforce_opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
    relationship: many_to_one
  }
}

explore: fact_mysales_users_daily {
  view_label: "MySales Users Daily"
  description: "Data regarding my sales usage by sales employees"
  from: fact_mysales_users_daily
}

######## DEEL PLATFORM CORE #########

explore: organization_2fa_enforcement_daily {
  view_label: "Organization 2FA Enforcement Daily"
  description: "This model provides organizations with 2FA enforced, with one row per day."
  from: fact_organization_2fa_enforcement_daily
}

explore: organization_2fa_enforcements {
  view_label: "Organization 2FA Enforcements"
  description: "This model provides the current 2FA status of organization roles."
  from: fact_organization_2fa_enforcements
}

explore: fact_user_daily {
  label: "User Daily"
  view_label: "User Daily"
  description: "Table that contains daily information about users."

  join: dim_profile {
    view_label: "Dim profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_user_daily.user_id} = ${dim_profile.users_id} ;;
  }
}

explore: dim_legal_entity {
  label: "Legal Entity Calendar Events"
  view_label: "» Dim Legal Entity"
  description: "Data about legal entity calendar events. Main table is dim_legal_entity to ensure all entities are present on the explore."

  join: fact_legal_entity_calendar_events {
    type: left_outer
    view_label: "Legal Entity Calendar Events"
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${fact_legal_entity_calendar_events.legal_entity_id} ;;
  }
}

explore: fact_custom_role_events {
  view_label: "Custom Role Events"
  description: "Data regarding custom role creation and assignment"
  from: fact_custom_role_events
}


explore: fact_role_assignments {
  view_label: "Role Assignments"
  description: "Data regarding roles assigned to profiles across different scopes such as teams, organizations, and entities"
  from: fact_role_assignments

  join: dim_profile {
    type: left_outer
    view_label: "Dim Profile"
    relationship: many_to_one
    sql_on: ${fact_role_assignments.profile_id} = ${dim_profile.profile_id} ;;
  }

  join: dim_organization {
    type: left_outer
    view_label: "Dim Organization"
    relationship: many_to_one
    sql_on: ${fact_role_assignments.organization_id} = ${dim_organization.organization_id} ;;
  }
}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: currency_value_format_2dec {
  value_format: "$0"
  # strict_value_format: yes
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
