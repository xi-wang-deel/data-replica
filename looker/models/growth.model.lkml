connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_revops/*.view.lkml"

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
    sql_on: ${attribution.utm_medium} = ${marketing_campaigns.utm_medium}
          AND ${attribution.utm_source} = ${marketing_campaigns.utm_source}
          AND ${attribution.utm_campaign} = ${marketing_campaigns.campaign_join_key};;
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
    sql_on: ${paid_marketing_performance.utm_medium} = ${marketing_campaigns.utm_medium}
          AND ${paid_marketing_performance.utm_source} = ${marketing_campaigns.utm_source}
          AND ${paid_marketing_performance.utm_campaign} = ${marketing_campaigns.campaign_join_key};;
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

explore: outbound_leads {
  join: lead_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${outbound_leads.country_code} = ${lead_country.alpha_2} ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${outbound_leads.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${outbound_leads.owner_id} = ${lead_owner.user_id} ;;
  }
}

explore: salesforce_opportunities {
  label: "Salesforce Opportunities"
  join: revops_new_logo_targets {
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_created_month} = ${revops_new_logo_targets.target_month}
      and ${salesforce_opportunities.opportunity_owner_region} = ${revops_new_logo_targets.region}
      and ${salesforce_opportunities.opportunity_owner_sub_region} = ${revops_new_logo_targets.sub_region}
      and ${salesforce_opportunities.opportunity_owner_segment} = ${revops_new_logo_targets.segment};;
  }

  join: dim_country {
    view_label: "Opportunity Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.account_billing_country_name} = ${dim_country.country} ;;
  }
}

explore: salesforce_prospects {
  label: "Salesforce Prospects"
  join: opportunity_owner_geo {
    from: dim_country
    relationship: many_to_one
    sql_on: ${salesforce_prospects.opportunity_owner_country} = ${opportunity_owner_geo.alpha_2} ;;
  }

  join: sdr_owner_geo {
    from: dim_country
    relationship: many_to_one
    sql_on: ${salesforce_prospects.opportunity_owner_country} = ${opportunity_owner_geo.alpha_2} ;;
  }

  join: dim_country {
    view_label: "Prospect Geo"
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_prospects.country_name} = ${dim_country.country} ;;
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

explore: multi_channel_overview_dashboard {}

explore: multi_channel_overview_country_dashboard {}

explore: paid_ads_performance {}

explore: paid_performance {}

explore: paid_performance_with_countries {}

explore: paid_performance_summary {
  from: paid_performance
  sql_always_where: ${paid_performance_summary.day_of_campaign} = ${paid_performance_summary.latest_day_of_campaign} ;;
  join: inbound_leads {
    type: left_outer
    relationship: one_to_many
    sql_on: ${paid_performance_summary.channel} = ${inbound_leads.channel}
      and ${paid_performance_summary.campaign} = ${inbound_leads.campaign};;
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${inbound_leads.account_id} = ${organization.account_id} ;;
  }
  join: organization_clv {
    from: org_with_clv
    type: left_outer
    relationship: one_to_one
    sql_on: ${organization.organization_id} = ${organization_clv.organization_id} ;;
  }
  join: customer_lifetime_value {
    from: dim_customer_lifetime_value
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.company_size} = ${customer_lifetime_value.company_size_segment} ;;
  }
  join: revenues {
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${revenues.organization_id} ;;
  }
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }
}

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

explore: organization_monthly_growth_revenue {}

explore: search_keywords {}

explore: hubspot_email_campaigns {}

explore: unsubscribe_list {}

explore: salesforce_campaigns {}

explore: deel_hr_demos_w_mkt_touchpoints {}

explore: resource_downloads {}
#   join: orders {
#     relationship: many_to_one
#     sql_on: ${orders.id} = ${order_items.order_id} ;;
#   }
#
#   join: users {
#     relationship: many_to_one
#     sql_on: ${users.id} = ${orders.user_id} ;;
#   }
# }
