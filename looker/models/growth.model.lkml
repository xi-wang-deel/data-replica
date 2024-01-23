connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/dim_country.view.lkml"
include: "../views/dbt_postgres_rds/dim_user.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_marketing/base/*.view.lkml"
include: "../views/dbt_marketing/refined/*.view.lkml"
include: "../views/dbt_sales/dim_salesforce_user.view.lkml"
include: "../views/dbt_sales/dim_partnerships_manager.view.lkml"

include: "../views/dbt_revenue/organization_monthly_growth_revenue.view.lkml"
include: "../views/dbt_revops/revops_sales_targets.view.lkml"
include: "../views/dbt_revops/revops_new_logo_targets.view.lkml"

################
#---EXPLORES---#
################

explore: attribution {
join: dim_country {
    view_label: "Prospect Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${attribution.prospect_country_name} = ${dim_country.country} ;;
  }

  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: lower(${attribution.utm_medium}) = lower(${marketing_campaigns.utm_medium})
          AND lower(${attribution.utm_source}) = lower(${marketing_campaigns.utm_source})
          AND lower(${attribution.utm_campaign}) = lower(${marketing_campaigns.campaign_join_key});;
  }
}

explore: paid_marketing_performance {
  join: dim_country {
    view_label: "Campaign Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${paid_marketing_performance.iso_country_code_2} = ${dim_country.alpha_2} ;;
  }

  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: lower(${paid_marketing_performance.utm_medium}) = lower(${marketing_campaigns.utm_medium})
          AND lower(${paid_marketing_performance.utm_source}) = lower(${marketing_campaigns.utm_source})
          AND lower(${paid_marketing_performance.utm_campaign}) = lower(${marketing_campaigns.campaign_join_key});;
  }
}

explore: emails {
  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: ${emails.email_campaign_id} = ${marketing_campaigns.campaign_id}
      and ${marketing_campaigns.utm_medium} = 'email' ;;
  }
}

explore: inbound_leads {
  join: lead_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${inbound_leads.country_code} = ${lead_country.alpha_2} ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.owner_id} = ${lead_owner.user_id} ;;
  }

  join: aug2022_signup_test_users {
    from: dim_user
    type: left_outer
    relationship: one_to_one
    sql_on: ${inbound_leads.email} = ${aug2022_signup_test_users.email}
     and ${aug2022_signup_test_users.source} = 'website-self-signup';;
  }
}

explore: salesforce_opportunities {
  label: "Salesforce Opportunities"

  join: opportunity_owner_opportunity_creation {
    view_label: "User: Opportunity Owner - Opportunity Creation"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id_opportunity_creation} = ${opportunity_owner_opportunity_creation.user_id}
      and ${salesforce_opportunities.opportunity_created_date} = ${opportunity_owner_opportunity_creation.partition_date} ;;
  }

  join: revops_new_logo_targets {
    view_label: "Sales Targets"
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_created_month} = ${revops_new_logo_targets.target_month}
      and ${opportunity_owner_opportunity_creation.region} = ${revops_new_logo_targets.region}
      and ${opportunity_owner_opportunity_creation.sub_region} = ${revops_new_logo_targets.sub_region}
      and ${opportunity_owner_opportunity_creation.segment} = ${revops_new_logo_targets.segment};;
  }

  join: salesforce_accounts {
    relationship: many_to_one
    type: full_outer
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: dim_country {
    view_label: "Billing Geo Info"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_billing_country_name} = ${dim_country.country} ;;
  }

  join: account_owner_id_current {
    view_label: "User: Account Owner - Current"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner_id_current.user_id}
              and ${account_owner_id_current.partition_date} = ${account_owner_id_current.max_partition_date};;
  }

  join: account_owner_account_creation {
    view_label: "User: Account Owner - Account Creation"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_account_creation} = ${account_owner_account_creation.user_id}
            and ${salesforce_accounts.account_created_date} = ${account_owner_account_creation.partition_date} ;;
  }

  join: account_onboarding_manager {
    view_label: "User: Account Onboarding Manager"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_onboarding_manager_id} = ${account_onboarding_manager.user_id}
            and ${salesforce_accounts.account_created_date} = ${account_onboarding_manager.partition_date} ;;
  }

  join: opportunity_owner_current {
    view_label: "User: Opportunity Owner - Current"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner_current.user_id}
          and ${opportunity_owner_current.partition_date} = ${opportunity_owner_current.max_partition_date} ;;
  }

  join: opportunity_sdr_owner_opportunity_creation {
    view_label: "User: Opportunity SDR Owner - Opportunity Creation"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_sdr_owner_id_opportunity_creation} = ${opportunity_sdr_owner_opportunity_creation.user_id}
      and ${salesforce_opportunities.opportunity_created_date} = ${opportunity_sdr_owner_opportunity_creation.partition_date} ;;
  }

  join: opportunity_main_contact_opportunity_creation {
    view_label: "User: Opportunity Main Contact - Opportunity Creation"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_main_contact_id_opportunity_creation} = ${opportunity_main_contact_opportunity_creation.user_id}
      and ${salesforce_opportunities.opportunity_created_date} = ${opportunity_main_contact_opportunity_creation.partition_date} ;;
  }

  join: partnership_manager {
    view_label: "User: Partner Managers"
    from: salesforce_users_daily
    relationship: many_to_one
    fields: [partnership_manager.name]
    sql_on: ${salesforce_accounts.partnership_manager_id} = ${partnership_manager.user_id}
      and ${partnership_manager.partition_date} = ${partnership_manager.max_partition_date};;
  }

  join: opportunity_team_partnership_manager {
    view_label: "User: Partner Managers"
    from:  salesforce_users_daily
    fields: [opportunity_team_partnership_manager.name]
    relationship: many_to_one
    sql_on: ${salesforce_accounts.opportunity_team_partnership_manager_id} = ${opportunity_team_partnership_manager.user_id}
      and ${opportunity_team_partnership_manager.partition_date} = ${opportunity_team_partnership_manager.max_partition_date} ;;
  }

  join: account_team_partnership_manager {
    view_label: "User: Partner Managers"
    from:  salesforce_users_daily
    fields: [account_team_partnership_manager.name]
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_team_partnership_manager_id} = ${account_team_partnership_manager.user_id}
      and ${account_team_partnership_manager.partition_date} = ${account_team_partnership_manager.max_partition_date} ;;
  }

  join: true_partner_manager {
    view_label: "User: Partner Managers"
    from:  salesforce_users_daily
    fields: [true_partner_manager.name]
    relationship: many_to_one
    sql_on: ${salesforce_accounts.true_partner_manager_id} = ${true_partner_manager.user_id}
      and ${true_partner_manager.partition_date} = ${true_partner_manager.max_partition_date} ;;
  }

  join: bdr_account_owner {
    view_label: "User: BDR Account Owner"
    from:  salesforce_users_daily
    fields: [bdr_account_owner.name]
    relationship: many_to_one
    sql_on: ${salesforce_accounts.bdr_account_owner_id} = ${bdr_account_owner.user_id}
      and ${bdr_account_owner.partition_date} = ${bdr_account_owner.max_partition_date} ;;
  }

  join: sdr_account_owner {
    view_label: "User: SDR Account Owner"
    from:  salesforce_users_daily
    fields: [sdr_account_owner.name]
    relationship: many_to_one
    sql_on: ${salesforce_accounts.sdr_owner_id} = ${sdr_account_owner.user_id}
      and ${sdr_account_owner.partition_date} = ${sdr_account_owner.max_partition_date} ;;
  }

  join: csm {
    view_label: "User: Account CSM"
    from:  salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.csm_id} = ${csm.user_id}
      and ${csm.partition_date} = ${csm.max_partition_date} ;;
  }
}

explore: salesforce_prospects {
  label: "Salesforce Prospects"
  join: prospect_owner {
    view_label: "Users: Prospect Owner - Current"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_owner_id} = ${prospect_owner.user_id}
            and ${salesforce_prospects.prospect_created_date} = ${prospect_owner.partition_date};;
  }

  join: prospect_owner_geo {
    view_label: "Prospect Owner Geo"
    from: dim_country
    relationship: many_to_one
    sql_on: ${prospect_owner.country} = ${prospect_owner_geo.country} ;;
  }

  join: dim_country {
    view_label: "Prospect Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_country_name} = ${dim_country.country} ;;
  }
}

explore: salesforce_opportunity_line_items {
  join: salesforce_opportunities {
  relationship: many_to_one
  sql_on: ${salesforce_opportunity_line_items.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  fields: [
      salesforce_opportunities.opportunities_dimensions*
    ]
  }
  join: salesforce_accounts {
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;
  }
  join: opportunity_owner_current {
    view_label: "User: Opportunity Owner - Current"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner_current.user_id}
      and ${opportunity_owner_current.partition_date} = ${opportunity_owner_current.max_partition_date};;
  }
}

explore: sales_activities_daily {
  hidden: yes
  join: salesforce_users_daily {
    view_label: "Owner"
    relationship: one_to_one
    sql_on: ${sales_activities_daily.owner_id} = ${salesforce_users_daily.user_id}
      and ${sales_activities_daily.activity_date} = ${salesforce_users_daily.partition_date} ;;
  }
  join: sales_attainment_quotas {
    relationship: one_to_one
    sql_on: ${sales_activities_daily.owner_id} = ${sales_attainment_quotas.user_id}
      and ${sales_activities_daily.activity_date} = ${sales_attainment_quotas.quota_date} ;;
  }
}

explore: gtm_funnel_action_date {
  join: dim_client_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${gtm_funnel_action_date.country_code} = ${dim_client_country.alpha_2} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${gtm_funnel_action_date.owner_id} = ${lead_owner.user_id} ;;
  }
}

explore: salesforce_referrals {
  join: current_owner {
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_referrals.owner_id} = ${current_owner.user_id}
      and ${current_owner.partition_date} = ${current_owner.max_partition_date} ;;
  }
  join: csm_owner_referral_creation {
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_referrals.csm_id} = ${csm_owner_referral_creation.user_id}
      and ${csm_owner_referral_creation.partition_date} = ${csm_owner_referral_creation.max_partition_date} ;;
  }
  join: salesforce_accounts {
    relationship: many_to_one
    sql_on: ${salesforce_referrals.account_id} = ${salesforce_accounts.account_id} ;;
  }
  join: salesforce_opportunities {
    relationship: many_to_one
    sql_on: ${salesforce_referrals.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
}

explore: multi_channel_overview_country_dashboard {}

explore: paid_ads_performance {}

explore: paid_performance {}

explore: mailing_list {
  join: dim_country {
    relationship: many_to_one
    sql_on: ${mailing_list.country_code_iso2} = ${dim_country.alpha_2} ;;
  }
}

explore: heap_website_sessions {
    join: session_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${heap_website_sessions.country} = ${session_country.country}  ;;
  }
}

explore: revops_sales_targets {}

explore: organization_monthly_growth_revenue {}

explore: search_keywords {}

explore: hubspot_email_campaigns {}

explore: unsubscribe_list {}

explore: salesforce_campaigns {}

explore: resource_downloads {}

explore: tmp_salesforce_activities {
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/dbt_marketing/base/explore_salesforce_activities.md"
  join: salesforce_accounts {
    type: full_outer
    relationship: many_to_one
    sql_on: ${tmp_salesforce_activities.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: activity_owner {
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${tmp_salesforce_activities.activity_owner_id} = ${activity_owner.user_id}
      and ${activity_owner.partition_date} = ${activity_owner.max_partition_date};;
  }

  join: account_owner {
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner.user_id}
      and ${account_owner.partition_date} = ${account_owner.max_partition_date};;
  }

  join: sdr_owner {
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.sdr_owner_id} = ${sdr_owner.user_id}
      and ${sdr_owner.partition_date} = ${sdr_owner.max_partition_date} ;;
  }
}

explore: paid_channels_targets {
}
