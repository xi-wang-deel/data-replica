connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/salesforce/*/*dim_partnerships_manager.view.lkml"

include: "/looker/views/deel_growth/*/*/*.view.lkml"
include: "/looker/views/deel_growth/*/*/*/*.view.lkml"

# Specific includes, order alphabetically

include: "/looker/views/core/*/*dim_user.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/reporting/paid_marketing/paid_abm_reporting/base/rpt_paid_marketing_abm_performance.view.lkml"
include: "/looker/views/reporting/paid_marketing/paid_abm_reporting/base/rpt_d_abm_target_accounts.view.lkml"
include: "/looker/views/reporting/benefit_referrals/base/benefit_referrals.view.lkml"

include: "/looker/views/connectivity/growth/*/*fact_referral_invitations.view.lkml"
include: "/looker/views/connectivity/growth/*/*fact_growth_leads.view.lkml"
include: "/looker/views/connectivity/growth/*/*fact_compliance_newsletter_subscriptions.view.lkml"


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

  join: prospect_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${attribution.prospect_owner_id} = ${prospect_owner_current.user_id} ;;
  }

  join: prospect_sdr_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${attribution.prospect_sdr_owner_id} = ${prospect_sdr_owner_current.user_id} ;;
  }

  join: opportunity_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${attribution.opportunity_owner_id} = ${opportunity_owner_current.user_id} ;;
  }

  join: salesforce_accounts {
    relationship: many_to_one
    fields: [account_billing_country_name, account_company_size_segment]
    sql_on: ${attribution.account_id} = ${salesforce_accounts.account_id} ;;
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

  join: marketing_ads {
    fields: [marketing_ads.ad_primary_product_code]
    relationship: many_to_one
    sql_on: ${paid_marketing_performance.utm_source} = ${marketing_ads.utm_source}
          AND ${paid_marketing_performance.utm_campaign} = ${marketing_ads.campaign_join_key}
          AND lower(${paid_marketing_performance.utm_content}) = ${marketing_ads.ad_name};;
  }
}

explore: emails {
  join: tmp_marketing_campaigns {
    relationship: many_to_one
    sql_on: ${emails.email_campaign_id} = ${tmp_marketing_campaigns.campaign_id}
      and ${tmp_marketing_campaigns.marketing_program} = 'prospect_email' ;;
  }
}

explore: new_business_attribution {
  join: salesforce_accounts {
    relationship: many_to_one
    fields: [salesforce_accounts.accounts_dimensions*]
    sql_on: ${new_business_attribution.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: dim_account_enriched {
    view_label: "Enrichment: Account"
    relationship: many_to_one
    sql_on: ${new_business_attribution.account_id} = ${dim_account_enriched.account_id} ;;
  }

  join: account_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner_current.user_id} ;;
  }

  join: tmp_marketing_campaigns {
    relationship: many_to_one
    sql_on: ${new_business_attribution.utm_source} = ${tmp_marketing_campaigns.utm_source}
          AND ${new_business_attribution.utm_campaign} = ${tmp_marketing_campaigns.campaign_join_key};;
  }

  join: marketing_ads {
    relationship: many_to_one
    sql_on: ${new_business_attribution.utm_source} = ${marketing_ads.utm_source}
          AND ${new_business_attribution.utm_campaign} = ${marketing_ads.campaign_join_key}
          AND lower(${new_business_attribution.utm_content}) = ${marketing_ads.ad_name};;
  }

  join: dim_country {
    view_label: "Account HQ Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_account_enriched.hq_country_iso_2_enriched} = ${dim_country.alpha_2} ;;
  }
}

explore: acquisition_marketing_performance_product_daily {
  label: "Acquisition Marketing Performance"
  view_label: "Acquisition Marketing Performance"
  join: acquisition_marketing_performance_daily {
    relationship: many_to_one
    sql_on: ${acquisition_marketing_performance_product_daily.unique_key_wo_product} = ${acquisition_marketing_performance_daily.unique_key};;
  }
}

explore: lifecycle_marketing_performance_product_daily {
  label: "Lifecycle Marketing Performance"
  view_label: "Lifecycle Marketing Performance"

  join: lifecycle_marketing_performance_daily {
    relationship: many_to_one
    sql_on: ${lifecycle_marketing_performance_product_daily.unique_key_wo_product} = ${lifecycle_marketing_performance_daily.unique_key};;
  }

  join: tmp_marketing_campaigns {
    relationship: many_to_one
    sql_on: ${lifecycle_marketing_performance_product_daily.traffic_source} = ${tmp_marketing_campaigns.utm_source}
          AND ${lifecycle_marketing_performance_product_daily.campaign_join_key} = ${tmp_marketing_campaigns.campaign_join_key};;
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
    from: salesforce_users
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

  join: opportunity_owner_opportunity_creation {
    view_label: "Users"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id_opportunity_creation} = ${opportunity_owner_opportunity_creation.user_id}
      and ${salesforce_opportunities.opportunity_created_date} = ${opportunity_owner_opportunity_creation.partition_date} ;;
  }

  join: salesforce_accounts {
    relationship: many_to_one
    type: full_outer
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: dim_country {
    view_label: "Billing Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_billing_country_name} = ${dim_country.country} ;;
  }

  join: account_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner_current.user_id} ;;
  }

  join: account_owner_account_creation {
    view_label: "Users"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_account_creation} = ${account_owner_account_creation.user_id}
      and ${salesforce_accounts.account_created_date} = ${account_owner_account_creation.partition_date} ;;
  }

  join: account_onboarding_manager {
    fields: []
    view_label: "Users"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_onboarding_manager_id} = ${account_onboarding_manager.user_id}
      and ${salesforce_accounts.account_created_date} = ${account_onboarding_manager.partition_date} ;;
  }

  join: account_peo_onboarding_manager {
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.peo_obm_id} = ${account_peo_onboarding_manager.user_id} ;;
  }

  join: opportunity_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner_current.user_id} ;;
  }

  join: opportunity_sdr_owner_opportunity_creation {
    fields: []
    view_label: "Users"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_sdr_owner_id_opportunity_creation} = ${opportunity_sdr_owner_opportunity_creation.user_id}
      and ${salesforce_opportunities.opportunity_created_date} = ${opportunity_sdr_owner_opportunity_creation.partition_date} ;;
  }

  join: opportunity_main_contact_opportunity_creation {
    fields: []
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_main_contact_id_opportunity_creation} = ${opportunity_main_contact_opportunity_creation.user_id}
      and ${salesforce_opportunities.opportunity_created_date} = ${opportunity_main_contact_opportunity_creation.partition_date} ;;
  }

  join: account_partner_relationship {
    # fields: [partner_priority, partner_lead_source, qualifying_source_category, partner_type, type, partner_sub_channel, is_partner_qualifying_source, partner_attribution_value, partner_manager_attribution_value]
    view_label: "Partner Relationship"
    from: salesforce_partner_relationship
    relationship: many_to_one
    sql_on: ${account_partner_relationship.opportunity_id} = ${salesforce_opportunities.opportunity_id};;
  }

  join: account_partner_owner{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.partner_account_owner_id} = ${account_partner_owner.user_id};;
  }

  join: account_partner_owner_manager{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.partner_account_owner_manager_id} = ${account_partner_owner_manager.user_id};;
  }

  join: account_sdr_owner{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.sdr_owner_id} = ${account_sdr_owner.user_id};;
  }

  join: opportunity_partner_owner{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.opportunity_partner_owner_id} = ${opportunity_partner_owner.user_id};;
  }

  join: bdr_account_owner {
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.bdr_account_owner_id} = ${bdr_account_owner.user_id} ;;
  }

  join: sdr_opportunity_owner {
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_sdr_owner_id} = ${sdr_opportunity_owner.user_id} ;;
  }

  join: csm {
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.csm_id} = ${csm.user_id} ;;
  }

  join: global_payroll_account_owner {
    fields: [name]
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.global_payroll_account_owner_id} = ${global_payroll_account_owner.user_id} ;;
  }

  join: opportunity_hr_solutions_consultant {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_hr_solutions_consultant_id} = ${opportunity_hr_solutions_consultant.user_id} ;;
  }

  join: opportunity_peo_solutions_consultant {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_peo_solutions_consultant_id} = ${opportunity_peo_solutions_consultant.user_id} ;;
  }

  join: account_mobility_solutions_consultant {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_mobility_solutions_consultant_id} = ${account_mobility_solutions_consultant.user_id} ;;
  }

  join: opportunity_mobility_solutions_consultant_id {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_mobility_solutions_consultant_id} = ${opportunity_mobility_solutions_consultant_id.user_id} ;;
  }

  join: dim_account_enriched {
    view_label: "Enrichment: Account"
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_id} = ${dim_account_enriched.account_id} ;;
  }

   join: account_deel_it_solutions_consultant {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.deel_it_solutions_consultant_id} = ${account_deel_it_solutions_consultant.user_id} ;;
  }

  join: account_hris_solutions_consultant {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.hris_solutions_consultant_id} = ${account_hris_solutions_consultant.user_id} ;;
  }

}

explore: horseman_subregion_sqo_targets {
  sql_always_where: ${is_selected_product_row} ;;
  view_label: "SQO vs Target Performance"
  join: actuals_horseman_region_segment_daily {
    relationship: one_to_one
    sql_on: ${horseman_subregion_sqo_targets.unique_key} = ${actuals_horseman_region_segment_daily.unique_key} ;;
  }
}

explore: lifecycle_evergreen_targets {
  view_label: "Lifecycle Evergreen Targets"
  join: lifecycle_evergreen_actuals {
    relationship: one_to_one
    sql_on: ${lifecycle_evergreen_targets.reporting_date_date} = ${lifecycle_evergreen_actuals.reporting_date_date}
      and ${lifecycle_evergreen_targets.campaign_id} = ${lifecycle_evergreen_actuals.campaign_id} ;;
  }
}

explore: salesforce_prospects {
  label: "Salesforce Prospects"
  join: prospect_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_owner_id} = ${prospect_owner_current.user_id};;
  }

  join: prospect_sdr_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_sdr_owner_id} = ${prospect_sdr_owner.user_id} ;;
  }

  join: prospect_qualifying_sdr {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_qualifying_sdr_id} = ${prospect_qualifying_sdr.user_id} ;;
  }

  join: prospect_owner_geo {
    view_label: "Prospect Owner Geo"
    from: dim_country
    relationship: many_to_one
    sql_on: ${prospect_owner_current.country} = ${prospect_owner_geo.country} ;;
  }

  join: dim_country {
    view_label: "Prospect Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_country_name} = ${dim_country.country} ;;
  }

  join: salesforce_accounts {
    relationship: many_to_one
    fields: [salesforce_accounts.accounts_dimensions*]
    sql_on: ${salesforce_prospects.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: prospect_account_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${prospect_account_owner_current.user_id} ;;
  }

   join: tmp_marketing_campaigns {
    relationship: many_to_one
    sql_on: ${salesforce_prospects.utm_source} = ${tmp_marketing_campaigns.utm_source}
          and ${salesforce_prospects.utm_campaign} = ${tmp_marketing_campaigns.campaign_join_key};;
  }

  join: dim_account_user_enriched {
    relationship: one_to_one
    sql_on: coalesce(${salesforce_prospects.lead_id},${salesforce_prospects.contact_id}) = coalesce(${dim_account_user_enriched.lead_id},${dim_account_user_enriched.contact_id})
          and coalesce(${salesforce_prospects.account_id},'no_account') = coalesce(${dim_account_user_enriched.account_id},'no_account');;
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
  join: dim_country {
    view_label: "Billing Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_billing_country_name} = ${dim_country.country} ;;
  }

  join: account_partner_relationship {
    # fields: [partner_priority, partner_lead_source, qualifying_source_category, partner_type, type, partner_sub_channel, is_partner_qualifying_source, partner_attribution_value, partner_manager_attribution_value]
    view_label: "Partner Relationship"
    from: salesforce_partner_relationship
    relationship: many_to_one
    sql_on: ${account_partner_relationship.opportunity_id} = ${salesforce_opportunities.opportunity_id};;
  }

  join: account_partner_owner{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.partner_account_owner_id} = ${account_partner_owner.user_id};;
  }

  join: account_partner_owner_manager{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.partner_account_owner_manager_id} = ${account_partner_owner_manager.user_id};;
  }

  join: account_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner_current.user_id} ;;
  }
  join: opportunity_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner_current.user_id};;
  }
  join: global_payroll_account_owner {
    fields: [name]
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.global_payroll_account_owner_id} = ${global_payroll_account_owner.user_id} ;;
  }
  join: sdr_opportunity_owner {
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_sdr_owner_id} = ${sdr_opportunity_owner.user_id} ;;
  }
  join: hr_solutions_consultant {
    fields: [name]
    view_label: "Users"
    from:  salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_hr_solutions_consultant_id} = ${hr_solutions_consultant.user_id} ;;
  }
  join: opportunity_peo_solutions_consultant {
    view_label: "Users"
    fields: [name]
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_peo_solutions_consultant_id} = ${opportunity_peo_solutions_consultant.user_id} ;;
  }
  join: account_peo_onboarding_manager {
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.peo_obm_id} = ${account_peo_onboarding_manager.user_id} ;;
  }

  join: account_customer_success_manager {
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.csm_id} = ${account_customer_success_manager.user_id} ;;
  }
}

explore: account_user_marketing_qualification {
  label: "Account User"
  view_label: "MQL Detail"
  join: first_activity_owner {
    from: salesforce_users
    view_label: "Users"
    relationship: many_to_one
    sql_on: ${account_user_marketing_qualification.first_activity_owner_id} = ${first_activity_owner.user_id} ;;
  }
  join: prospect_owner {
    from: salesforce_users
    view_label: "Users"
    relationship: many_to_one
    sql_on: ${account_user_marketing_qualification.owner_id} = ${prospect_owner.user_id} ;;
  }
  join: dim_account_user_enriched {
    view_label: "Enrichment: Account Users"
    relationship: many_to_one
    sql_on: ${account_user_marketing_qualification.account_user_id} = ${dim_account_user_enriched.account_user_id} ;;
  }
  join: dim_account_enriched {
    view_label: "Enrichment: Account"
    relationship: many_to_one
    sql_on: ${dim_account_user_enriched.account_id} = ${dim_account_enriched.account_id} ;;
  }
}

explore: sales_activities_daily {
  hidden: yes
  join: salesforce_users_daily {
    view_label: "Owner"
    relationship: one_to_one
    sql_on: ${sales_activities_daily.owner_id} = ${salesforce_users_daily.user_id}
      and ${sales_activities_daily.activity_join_date} = ${salesforce_users_daily.partition_date} ;;
  }

}

explore: salesforce_referrals {
  join: current_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_referrals.owner_id} = ${current_owner.user_id} ;;
  }
  join: csm_owner_referral_creation {
    view_label: "Users"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_referrals.csm_id} = ${csm_owner_referral_creation.user_id}
      and ${salesforce_referrals.referral_created_at_date} = ${csm_owner_referral_creation.partition_date} ;;
  }
  join: salesforce_accounts {
    relationship: many_to_one
    sql_on: ${salesforce_referrals.account_id} = ${salesforce_accounts.account_id} ;;
  }
  join: salesforce_opportunities {
    relationship: many_to_one
    sql_on: ${salesforce_referrals.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
  join: account_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner.user_id} ;;
  }
}

explore: mailing_list {
  join: dim_country {
    relationship: many_to_one
    sql_on: ${mailing_list.country_code_iso2} = ${dim_country.alpha_2} ;;
  }
}

explore: salesforce_account_products {
  join: salesforce_accounts {
    relationship: many_to_one
    sql_on: ${salesforce_account_products.account_id} = ${salesforce_accounts.account_id} ;;
  }
}

explore: salesforce_quotes {
  join: salesforce_opportunities {
    fields: [salesforce_opportunities.opportunities_dimensions*]
    relationship: many_to_one
    sql_on: ${salesforce_quotes.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
  join: salesforce_users {
    view_label: "Opportunity Owner"
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${salesforce_users.user_id} ;;
  }
  join: salesforce_accounts {
    relationship: many_to_one
    fields: [is_opted_out_of_client_testimonial]
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;

  }
}

explore: search_keywords {}

explore: unsubscribe_list {}

explore: salesforce_activities {
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/deel_growth/_MD_docs/explore_salesforce_activities.md"
  join: salesforce_accounts {
    type: full_outer
    relationship: many_to_one
    sql_on: ${salesforce_activities.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: activity_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_activities.activity_owner_id} = ${activity_owner.user_id} ;;
  }

  join: account_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner.user_id} ;;
  }

  join: sdr_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.sdr_owner_id} = ${sdr_owner.user_id} ;;
  }

  join: activity_creator {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_activities.activity_creator_id} = ${activity_creator.user_id} ;;
  }

  join: contacts {
    view_label: "Contacts"
    fields: [contacts.prospect_dims*]
    from: salesforce_prospects
    relationship: many_to_one
    sql_on: ${salesforce_activities.contact_id} = ${contacts.contact_id} ;;
  }

  join: leads {
    view_label: "Leads"
    fields: [leads.prospect_dims*]
    from: salesforce_prospects
    relationship: many_to_one
    sql_on: ${salesforce_activities.lead_id} = ${leads.lead_id}
            and ${leads.contact_id} is null;;
  }

  join: salesforce_opportunities {
    view_label: "Opportunities"
    fields: [salesforce_opportunities.opportunities_dimensions*]
    relationship: many_to_one
    sql_on: ${salesforce_activities.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }

  join: contacts_sdr_owner {
    from: salesforce_users
    fields: [contacts_sdr_owner.name]
    relationship: many_to_one
    sql_on: ${contacts.prospect_sdr_owner_id} = ${contacts_sdr_owner.user_id} ;;
  }

  join: leads_sdr_owner {
    from: salesforce_users
    fields: [leads_sdr_owner.name]
    relationship: many_to_one
    sql_on: ${leads.prospect_sdr_owner_id} = ${leads_sdr_owner.user_id} ;;
  }

  join: opportunity_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

  join: opportunity_sdr_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_sdr_owner_id} = ${opportunity_sdr_owner.user_id} ;;
  }
}

explore: paid_channels_targets {
}

explore: paid_search_keywords {
  join: marketing_campaigns {
    relationship: many_to_one
    fields: [campaign_name, campaign_group, campaign_audience, campaign_country_code, campaign_details, campaign_region, campaign_tier, campaign_type, geo_info, funnel_stage, marketing_program, flag_evergreen_campaigns]
    sql_on: lower(${paid_search_keywords.utm_medium}) = lower(${marketing_campaigns.utm_medium})
          and lower(${paid_search_keywords.utm_source}) = lower(${marketing_campaigns.utm_source})
          and lower(${paid_search_keywords.utm_campaign}) = lower(${marketing_campaigns.campaign_join_key});;
  }
  sql_always_where: ${paid_search_keywords.utm_source} in ('bing','google') ;;
}

explore: tmp_paid_search_keywords {
  join: tmp_marketing_campaigns {
    relationship: many_to_one
    fields: [campaign_name, campaign_group, campaign_audience, campaign_country_code, campaign_details, campaign_region, campaign_tier, campaign_type, geo_info, funnel_stage, campaign_region_tier]
    sql_on: ${tmp_paid_search_keywords.traffic_source} = ${tmp_marketing_campaigns.utm_source}
          and ${tmp_paid_search_keywords.utm_campaign} = ${tmp_marketing_campaigns.campaign_join_key};;
  }
  sql_always_where: ${tmp_paid_search_keywords.traffic_source} in ('bing','google') ;;
}

explore: braze_performance {
  join: tmp_marketing_campaigns {
    relationship: many_to_one
    fields: [tmp_marketing_campaigns.campaign_name]
    sql_on: ${braze_performance.campaign_id} = ${tmp_marketing_campaigns.campaign_join_key}
            and ${tmp_marketing_campaigns.utm_source} = 'braze';;
  }

  join: braze_canvas_step_lookup {
    relationship: many_to_one
    fields: [braze_canvas_step_lookup.canvas_step_name]
    sql_on: (${braze_performance.canvas_step_id}) = (${braze_canvas_step_lookup.canvas_step_id});;
  }
}

explore: rpt_paid_marketing_abm_performance {
  view_label: "ABM Performance"
  join: rpt_d_abm_target_accounts {
    view_label: "ABM Performance"
    type: full_outer
    relationship: many_to_one
    sql_on: ${rpt_paid_marketing_abm_performance.company_name} = ${rpt_d_abm_target_accounts.account_name} ;;
  }
  join: salesforce_accounts {
    view_label: "ABM Performance"
    type: left_outer
    relationship: many_to_one
    fields: []
    sql_on: ${rpt_d_abm_target_accounts.account_id} = ${salesforce_accounts.account_id} ;;
  }
  join: salesforce_users {
    view_label: "ABM Performance"
    type: left_outer
    relationship: many_to_one
    fields: []
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${salesforce_users.user_id};;
  }
}

explore: account_user_lead_scoring_events {
  view_label: "Account User Events"
  join: dim_account_user_enriched {
    view_label: "Enrichment: Account Users"
    relationship: many_to_one
    sql_on: ${account_user_lead_scoring_events.account_user_id} = ${dim_account_user_enriched.account_user_id} ;;
  }
  join: account_user_marketing_qualification {
    view_label: "MQLs"
    relationship: many_to_one
    sql_on: ${account_user_lead_scoring_events.account_user_id} = ${account_user_marketing_qualification.account_user_id}
      and datediff(days, ${account_user_lead_scoring_events.event_raw}::date, ${account_user_marketing_qualification.marketing_qualified_raw}::date) between 0 and 90 ;;
  }
}

explore: social_marketing_platforms_performance {
}

explore: paid_channels_subregion_sqo_targets {
}

explore: rpt_benefit_referrals {}

explore: paid_marketing_performance_daily {
  join: tmp_marketing_campaigns {
    relationship: many_to_one
    sql_on: ${paid_marketing_performance_daily.traffic_source} = ${tmp_marketing_campaigns.utm_source}
          AND ${paid_marketing_performance_daily.campaign_join_key} = ${tmp_marketing_campaigns.campaign_join_key};;
  }
  join: marketing_ads {
    relationship: many_to_one
    sql_on: ${paid_marketing_performance_daily.traffic_source} = ${marketing_ads.utm_source}
      AND ${paid_marketing_performance_daily.campaign_join_key} = ${marketing_ads.campaign_join_key}
      AND lower(${paid_marketing_performance_daily.ad_name}) = ${marketing_ads.ad_name};;
  }
  join: dim_country {
    relationship: many_to_one
    sql_on: ${paid_marketing_performance_daily.country_code} = ${dim_country.alpha_2} ;;
  }
  always_filter: {
    filters: [tmp_marketing_campaigns.marketing_team: "paid"]
  }
}

#---Product Growth---#

explore: fact_referral_invitations {
  label: "Referral Invitations"
  description: "Explore for analyzing referral invitations data"
  view_label: "Referral Invitations"
}

explore: fact_compliance_newsletter_subscriptions {
  label: "Compliance Newsletter Subscription"
  description: "Explore for analyzing compliance newsletter subscriptions"
  view_label: "Compliance Newsletter Subscriptions"
}

explore: fact_growth_leads {
  label: "Growth Leads"
  description: "Explore to analyse growth leads funnel"
  view_label: "Growth Leads"

  join: salesforce_prospects {
    type: left_outer
    sql_on: ${fact_growth_leads.hubspot_contact_id} = ${salesforce_prospects.hubspot_id} ;;
    relationship: many_to_many
  }

  join: salesforce_opportunities {
    type: left_outer
    sql_on: ${salesforce_prospects.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
    relationship: many_to_many
  }

  join: dim_country {
    type: left_outer
    sql_on: ${salesforce_prospects.prospect_country_name} = ${dim_country.country} ;;
    relationship: many_to_one
  }
}
