connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_marketing/*/*.view.lkml"

# Specific includes, order alphabetically

include: "../views/dbt/dim_country.view.lkml"

include: "../views/dbt_postgres_rds/dim_user.view.lkml"

include: "../views/dbt_sales/dim_partnerships_manager.view.lkml"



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
}

explore: emails {
  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: ${emails.email_campaign_id} = ${marketing_campaigns.campaign_id}
      and ${marketing_campaigns.utm_medium} = 'email' ;;
  }
}

explore: existing_business_attribution {
  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: lower(${existing_business_attribution.utm_medium}) = lower(${marketing_campaigns.utm_medium})
          AND lower(${existing_business_attribution.utm_source}) = lower(${marketing_campaigns.utm_source})
          AND lower(${existing_business_attribution.utm_campaign}) = lower(${marketing_campaigns.campaign_join_key});;
  }

  join: salesforce_accounts {
    relationship: many_to_one
    fields: [salesforce_accounts.accounts_dimensions*]
    sql_on: ${existing_business_attribution.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: account_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner_current.user_id} ;;
  }

  join: salesforce_opportunities {
    relationship: many_to_one
    sql_on: ${existing_business_attribution.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
    fields: [
      salesforce_opportunities.opportunities_dimensions_attribution*
    ]
  }
}

explore: new_business_attribution {
  join: salesforce_accounts {
    relationship: many_to_one
    fields: [salesforce_accounts.accounts_dimensions*]
    sql_on: ${new_business_attribution.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: account_owner_current {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${account_owner_current.user_id} ;;
  }

  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: lower(${new_business_attribution.utm_medium}) = lower(${marketing_campaigns.utm_medium})
          AND lower(${new_business_attribution.utm_source}) = lower(${marketing_campaigns.utm_source})
          AND lower(${new_business_attribution.utm_campaign}) = lower(${marketing_campaigns.campaign_join_key});;
  }
}

explore: acquisition_marketing_performance_product_daily {
  label: "Acquisition Marketing Performance"
  view_label: "Acquisition Marketing Performance - by Date / Sub-Region / Segment / Product"
  join: acquisition_marketing_performance_daily {
    relationship: many_to_one
    sql_on: ${acquisition_marketing_performance_product_daily.unique_key_wo_product} = ${acquisition_marketing_performance_daily.unique_key};;
  }
  join: marketing_campaigns {
    relationship: many_to_one
    sql_on: lower(${acquisition_marketing_performance_product_daily.marketing_program}) = lower(${marketing_campaigns.marketing_program})
          AND lower(${acquisition_marketing_performance_product_daily.traffic_source}) = lower(${marketing_campaigns.utm_source})
          AND lower(${acquisition_marketing_performance_product_daily.campaign_join_key}) = lower(${marketing_campaigns.campaign_join_key})
          AND lower(${marketing_campaigns.marketing_program_and_source}) not in ('webinar / webinar','prospect_email / hs_email','paid_other / hrm','paid_other / -1','no_marketing_program_attributed / partner','no_marketing_program_attributed / -1','event / partnership','event / partner','event / event','customer_braze_communications / braze');;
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

  # join: partner_account {
  #   view_label: "Partner Account Name - Partner Relationship"
  #   from: salesforce_accounts
  #   relationship: many_to_one
  #   sql_on: ${account_partner_relationship.partner_account_id} = ${partner_account.account_id};;
  # }

  join: account_partner_owner_manager{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.partner_account_owner_manager_id} = ${account_partner_owner_manager.user_id};;
  }

  join: account_partner_owner{
    fields: [name]
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${account_partner_relationship.partner_account_owner_id} = ${account_partner_owner.user_id};;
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

}

explore: horseman_subregion_sqo_targets {
  view_label: "SQO vs Target Performance"
  join: salesforce_opportunities {
    relationship: one_to_many
    fields: [salesforce_opportunities.num_sales_qualified_opportunities,
      salesforce_opportunities.expected_mrr,
      salesforce_opportunities.sales_qualified_date,
      salesforce_opportunities.sales_qualified_day_of_month]
    sql_on: ${horseman_subregion_sqo_targets.region} = ${salesforce_opportunities.opportunity_owner_region}
      and ${horseman_subregion_sqo_targets.subregion} = ${salesforce_opportunities.opportunity_owner_sub_region}
      and ${horseman_subregion_sqo_targets.qualifying_source_category} = ${salesforce_opportunities.qualifying_source_category}
      and ${horseman_subregion_sqo_targets.target_month} = ${salesforce_opportunities.sales_qualified_month}
      and ${horseman_subregion_sqo_targets.segment} = ${salesforce_opportunities.opportunity_owner_segment}
      and ${salesforce_opportunities.opportunity_type} = 'New Business'
      and ${salesforce_opportunities.sales_qualified_date} < current_date ;;
  }
  join: salesforce_opportunity_line_items {
    relationship: one_to_many
    fields: [salesforce_opportunity_line_items.num_sqo,
      salesforce_opportunity_line_items.expected_mrr]
    sql_on: ${horseman_subregion_sqo_targets.region} = ${salesforce_opportunity_line_items.opportunity_owner_region}
          and ${horseman_subregion_sqo_targets.subregion} = ${salesforce_opportunity_line_items.opportunity_owner_sub_region}
          and ${horseman_subregion_sqo_targets.qualifying_source_category} = ${salesforce_opportunity_line_items.qualifying_source_category}
          and ${horseman_subregion_sqo_targets.target_month} = ${salesforce_opportunity_line_items.sales_qualified_month}
          and ${horseman_subregion_sqo_targets.segment} = ${salesforce_opportunity_line_items.opportunity_owner_segment}
          and ${horseman_subregion_sqo_targets.product} = ${salesforce_opportunity_line_items.product_code_grouped}
          and ${salesforce_opportunity_line_items.lifecycle_opportunity_line_item_type} = 'New Business'
          and ${salesforce_opportunity_line_items.sales_qualified_date} < current_date ;;
  }
}

explore: salesforce_prospects {
  label: "Salesforce Prospects"
  join: prospect_owner_current {
    view_label: "Users"
    from: salesforce_users_daily
    relationship: many_to_one
    sql_on: ${salesforce_prospects.prospect_owner_id} = ${prospect_owner_current.user_id}
      and ${salesforce_prospects.prospect_created_date} = ${prospect_owner_current.partition_date};;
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

}

explore: sales_activities_daily {
  hidden: yes
  join: salesforce_users_daily {
    view_label: "Owner"
    relationship: one_to_one
    sql_on: ${sales_activities_daily.owner_id} = ${salesforce_users_daily.user_id}
      and ${sales_activities_daily.activity_join_date} = ${salesforce_users_daily.partition_date} ;;
  }

  join: sales_attainment_quotas {
    relationship: one_to_one
    sql_on: ${sales_activities_daily.owner_id} = ${sales_attainment_quotas.user_id}
      and ${sales_activities_daily.activity_date} = ${sales_attainment_quotas.quota_date} ;;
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
    fields: [salesforce_opportunities.opportunity_owner_id, salesforce_opportunities.opportunity_type, salesforce_opportunities.lifecycle_opportunity_type,
      salesforce_opportunities.product_code_list]
    relationship: many_to_one
    sql_on: ${salesforce_quotes.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
  join: salesforce_users {
    view_label: "Opportunity Owner"
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${salesforce_users.user_id} ;;
  }
}

explore: search_keywords {}

explore: unsubscribe_list {}

explore: salesforce_activities {
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/dbt_marketing/base/explore_salesforce_activities.md"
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

  join: salesforce_opportunities {
    view_label: "Opportunities"
    fields: [salesforce_opportunities.opportunities_dimensions*]
    relationship: many_to_one
    sql_on: ${salesforce_activities.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }

  join: contact_sdr_owner {
    from: salesforce_users
    fields: [contact_sdr_owner.name]
    relationship: many_to_one
    sql_on: ${contacts.prospect_sdr_owner_id} = ${contact_sdr_owner.user_id} ;;
  }

  join: opportunity_owner {
    view_label: "Users"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }
}

explore: paid_channels_targets {
}

explore: paid_search_keywords {
  join: marketing_campaigns {
    relationship: many_to_one
    fields: [campaign_name, campaign_group, campaign_audience, campaign_country_code, campaign_details, campaign_region, campaign_tier, campaign_type, geo_info, funnel_stage, marketing_program]
    sql_on: lower(${paid_search_keywords.utm_medium}) = lower(${marketing_campaigns.utm_medium})
          and lower(${paid_search_keywords.utm_source}) = lower(${marketing_campaigns.utm_source})
          and lower(${paid_search_keywords.utm_campaign}) = lower(${marketing_campaigns.campaign_join_key});;
  }
  sql_always_where: ${paid_search_keywords.utm_source} in ('bing','google') ;;
}

explore: braze_performance {
  join: marketing_campaigns {
    relationship: many_to_one
    fields: [marketing_campaigns.campaign_name, marketing_campaigns.utm_medium]
    sql_on: (${braze_performance.campaign_id}) = (${marketing_campaigns.campaign_join_key})
            and (${marketing_campaigns.utm_source}) = 'braze'
            and (${marketing_campaigns.utm_medium}) in ('email','banner');;
  }

  join: braze_canvas_step_lookup {
    relationship: many_to_one
    fields: [braze_canvas_step_lookup.canvas_step_name]
    sql_on: (${braze_performance.canvas_step_id}) = (${braze_canvas_step_lookup.canvas_step_id});;
  }
}

explore: rpt_paid_marketing_abm_performance {
  view_label: "ABM Performance"
  hidden: yes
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

explore: paid_channels_subregion_sqo_targets {
}
