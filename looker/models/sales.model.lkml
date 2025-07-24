connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/salesforce/*/dim_partnerships_manager.view.lkml"

include: "/looker/views/deel_growth/sales/*/*.view.lkml"
include: "/looker/views/deel_growth/sales/*/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"


include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/*/*fact_saas_fees.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"


include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunity_line_items.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users_daily.view.lkml"
include: "/looker/views/deel_growth/revops/*/*dim_sales_quotas.view.lkml"
include: "/looker/views/deel_growth/revops/*/*fact_quotas_attainment.view.lkml"
include: "/looker/views/deel_growth/revops/*/*revops_comission_calculation.view.lkml"
include: "/looker/views/deel_growth/sales/*/*sales_crediting_arr.view.lkml"

include: "/looker/views/fintech/payments/*/*prepaid_billing_client_contracts.view.lkml"
include: "/looker/views/fintech/payments/*/*prepaid_billing_periods.view.lkml"

include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"

include: "/looker/views/reporting/commissions/*/*sales_crediting_bookings.view.lkml"
include: "/looker/views/reporting/commissions/*/*rpt_sales_users_comp_by_day.view.lkml"
include: "/looker/views/reporting/order_forms/*/*rpt_order_form_line_items.view.lkml"
include: "/looker/views/reporting/order_forms/*/*order_form_line_items_monthly.view.lkml"
include: "/looker/views/reporting/order_forms/*/*order_form_revenue_comparison_monthly.view.lkml"
include: "/looker/views/reporting/order_forms/*/*order_form_opportunity_product_country_monthly.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_big_dot_gtm_pipeline.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_eor_termination_fact_jira.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_ic_eor_offboardings.view.lkml"
include: "/looker/views/reporting/success/*/*rpt_gainsight_disengaged_clients.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_treasury_financial_accounts.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_false_positive_reconciliations.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_false_positive_reconciliations.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_reconciliation_metric.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_financial_account_missing_balances_backlog.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_fx_monthly_activity.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_client_balance_prefunding_daily_balance.view.lkml"

include: "/looker/views/revenue/*/*dim_revenue_stream.view.lkml"
include: "/looker/views/revenue/*/*fact_eor_revenues.view.lkml"
include: "/looker/views/revenue/*/*fact_eor_benefit_revenues_extend.view.lkml"
include: "/looker/views/revenue/*/*revenues.view.lkml"

##############
#---ACCESS---#
##############

access_grant: can_access_crediting_data {
  user_attribute: can_access_crediting_data
  allowed_values: ["yes"]
}

################
#---EXPLORES---#
################

explore: revops_comission_calculation {}


# explore: base_sales_reporting {
#   required_access_grants: [can_access_crediting_data]
#   join: saas_fees_details {
#     from: fact_saas_fees
#     type: left_outer
#     relationship: many_to_one
#     sql_on: ${base_sales_reporting.team_id} = ${saas_fees_details.team_id} ;;
#   }
# }


explore: fact_quotas_attainment {
  required_access_grants: [can_access_crediting_data]
}

explore: outreach_emails {
  view_label: ">> 1.0.Outreach Email"
  join: salesforce_users {
    view_label: "1.1.Sales Email User"
    from: salesforce_users
    type:  left_outer
    relationship: many_to_one
    sql_on: ${outreach_emails.user_id} = ${salesforce_users.user_id} ;;
  }

  join: dim_organization {
    view_label: "1.2.Organization"
    from: dim_organization
    type:  left_outer
    relationship: many_to_one
    sql_on: ${outreach_emails.salesforce_account_id} = ${dim_organization.account_id} ;;
  }

}


explore: outreach_calls {
  view_label: ">> 1.0.Outreach Calls"

  join: salesforce_users {
    view_label: "1.1.Sales Call User"
    from: salesforce_users
    type:  left_outer
    relationship: many_to_one
    sql_on: ${outreach_calls.salesforce_user_id} = ${salesforce_users.user_id} ;;
  }

  join: dim_organization {
    view_label: "1.2.Organization"
    from: dim_organization
    type:  left_outer
    relationship: many_to_one
    sql_on: ${outreach_calls.salesforce_account_id} = ${dim_organization.account_id} ;;
}
}

explore: enrichment_data {
  label: "Enrichment Data"
  view_label: ">> 1.0.Salesforce Accounts"
  from: salesforce_accounts

  join: dim_account_enriched {
    view_label: "1.1. Account Enrichment"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_account_enriched.account_id} = ${enrichment_data.account_id} ;;
  }
  join: dim_account_country_enriched {
    view_label: "1.2. Account Country Enrichment"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_account_enriched.account_id} = ${dim_account_country_enriched.account_id} ;;
  }
  join: dim_account_user_enriched {
    view_label: "2.1. Contact Enrichment"
    type: full_outer
    relationship: one_to_many
    sql_on: ${dim_account_enriched.account_id} = ${dim_account_user_enriched.account_id}
    and ${dim_account_country_enriched.country_name} = ${dim_account_user_enriched.country_enriched} ;;
  }
  }

# explore: dim_crediting_multipliers {
#   required_access_grants: [can_access_crediting_data]
# }

explore: dim_sales_quotas {
  required_access_grants: [can_access_crediting_data]
}

explore: gong_calls {
  view_label: ">> 1.0.Gong Calls"

  join: sales_user{
    view_label: "1.1.Sales Call User"
    from: salesforce_users
    type:  full_outer
    relationship: many_to_one
    sql_on: ${gong_calls.primary_sales_user_email_address} = ${sales_user.email} ;;
  }

  join: non_sales_user{
    view_label: "1.2.Non Sales Call User"
    from: salesforce_users
    type:  left_outer
    relationship: many_to_one
    sql_on: ${gong_calls.primary_non_sales_user_email_address} = ${non_sales_user.email} ;;
  }

  join: salesforce_opportunities {
    view_label: "2.0.Gong Call Opportunity"
    from: salesforce_opportunities
    type:  left_outer
    relationship: many_to_one
    sql_on: ${gong_calls.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }

  join: current_opp_owner{
    view_label: "2.1.Current Opportunity Owner"
    from: salesforce_users
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${current_opp_owner.user_id} ;;
  }

  join: salesforce_accounts {
    view_label: "3.0.Salesforce Account"
    from: salesforce_accounts
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.account_id} = ${salesforce_accounts.account_id} ;;
  }

  join: current_account_owner{
    view_label: "3.1.Current Account Owner"
    from: salesforce_users
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_owner_id_current} = ${current_opp_owner.user_id} ;;
  }

  join: dim_organization {
    view_label: "4.0.Organization"
    from: dim_organization
    type:  left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_id} = ${dim_organization.account_id} ;;
  }

}

explore: sales_crediting_bookings {
  view_label: "> 1. Sales Crediting Bookings"
  view_name: sales_crediting_bookings
  from: sales_crediting_bookings {
  }


  join: salesforce_user {
    view_label: "2.1 Credited User"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_crediting_bookings.credited_owner_id} = ${salesforce_user.user_id};;
  }

  join: organization {
    view_label: "2.2 Organization"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_crediting_bookings.organization_id} = ${organization.organization_id} ;;
  }

    join: salesforce_opportunities {
    view_label: "2.3. Opportunity"
    from: salesforce_opportunities
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_crediting_bookings.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
}


explore: sales_crediting_arr {
  view_label: "> 1. Sales Crediting ARR"
  view_name: sales_crediting_arr
  from: sales_crediting_arr {
  }

  join: salesforce_user {
    view_label: "2.1 Credited User"
    from: salesforce_users_daily
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_crediting_arr.credited_owner_id} = ${salesforce_user.user_id}
            and ${sales_crediting_arr.credited_date} = ${salesforce_user.partition_date} ;;
  }

  join: organization {
    view_label: "2.2 Organization"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_crediting_arr.organization_id} = ${organization.organization_id} ;;
  }

  join: revenue_stream {
    view_label: "2.3 Credited Product"
    from: dim_revenue_stream
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_crediting_arr.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }
}

explore: sales_crediting_partners_arr {
  label: "Sales Crediting Partners ARR"
  view_name: sales_crediting_partners_arr
  view_label: "» Sales Crediting Partners ARR"
}

explore: sales_user_comp_daily {
  view_label: "> 1. Sales Compensation ARR"
  view_name: sales_user_comp_daily
  from: rpt_sales_users_comp_by_day {
  }

  join: salesforce_user {
    view_label: "2.1 Credited User"
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_user_comp_daily.sales_rep_user_id} = ${salesforce_user.user_id};;
  }

  join: organization {
    view_label: "2.2 Organization"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${sales_user_comp_daily.organization_id} = ${organization.organization_id} ;;
  }


}




###############################
## - Dev Ops KPI Data Pack - ##
## - Leads                 - ##
###############################


###############################
## - Dev Ops KPI Data Pack - ##
## - Revenue               - ##
###############################

explore: RevOps_DP_rev {
  view_name: revenues
  join: revenue_stream {
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: organization {
    from: dim_organization
    relationship: many_to_one
    sql_on: ${organization.id} = ${revenues.organization_id} ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: org_country {
    from:  dim_country
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.account_owner_id} = ${account_owner.user_id} ;;
  }
  join: eor_revenue_details {
    from: fact_eor_revenues
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_revenue_details.invoice_id} ;;
    sql_where: ${revenue_stream.revenue_stream_id} = 9 ;;
  }

  join: eor_benefit_revenue_details {
    from: fact_eor_benefit_revenues_extend
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_benefit_revenue_details.invoice_id} ;;
    sql_where: ${revenue_stream.revenue_stream_id} = 10 ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [dim_eor_contracts.health_plan_enrolled_at_month, dim_eor_contracts.health_insurance_plan_status, dim_eor_contracts.end_month]
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_benefit_revenue_details.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }

  join: contracts {
    from: dim_contracts
    fields: [contracts.status, contracts.is_active_now, contracts.contract_type, contracts.contract_type_group]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${contracts.contract_id} ;;
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.team_id} = ${saas_fees_details.team_id} ;;
  }

}





###################
#---ORDER FORMS---#
###################

explore: order_form_line_items {

  from: rpt_order_form_line_items
  view_label: "» 1.0 Order Form Line Items"

  join: dim_organization {
    view_label: "» 2.0 Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_opportunities {
    view_label: "» 3.0 Salesforce Opportunities"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }

  join: salesforce_opportunity_line_items {
    view_label: "» 4.0 Salesforce Opportunity Line Items"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items.line_item_id} = ${salesforce_opportunity_line_items.line_item_id} ;;
  }

  join: prepaid_billing_client_contracts {
    view_label: "» 5.0 Prepaid Billing Client Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items.prepaid_contract_id} = ${prepaid_billing_client_contracts.prepaid_billing_client_contract_id} ;;
  }

  join: prepaid_billing_periods {
    view_label: "» 6.0 Prepaid Billing Periods"
    relationship: one_to_many
    type: left_outer
    sql_on: ${prepaid_billing_client_contracts.prepaid_billing_client_contract_id} = ${prepaid_billing_periods.prepaid_billing_client_contract_id} ;;
  }

  join: fact_invoices {
    from: dim_child_invoices
    view_label: "» 7.0 Invoices"
    relationship: one_to_one
    type: left_outer
    sql_on: ${prepaid_billing_periods.invoice_id} = ${fact_invoices.invoice_id} ;;
  }

}

explore: order_form_line_items_monthly {
  from: rpt_order_form_line_items_monthly
  view_label: "» Order Form Line Items Monthly"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_opportunities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items_monthly.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }

  join: salesforce_opportunity_line_items {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_line_items_monthly.line_item_id} = ${salesforce_opportunity_line_items.line_item_id};;
  }
}

explore: order_form_opportunity_product_country_monthly {
  from: rpt_order_form_opportunity_product_country_monthly
  view_label: "» Order Form Opportunity Product Country Monthly"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_opportunity_product_country_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_opportunities {
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_opportunity_product_country_monthly.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
}

explore: order_form_revenue_comparison_monthly {
  from: rpt_order_form_revenue_comparison_monthly
  view_label: "» Order Form Revenue Comparison Monthly"

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${order_form_revenue_comparison_monthly.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: salesforce_opportunities {
    view_label: "Salesforce Opportunity (Approximate)"
    relationship: many_to_one
    sql_on: ${order_form_revenue_comparison_monthly.opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
    fields: [salesforce_opportunities.opportunities_dimensions*]
  }
}


explore: sales_survey_typeform {}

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
