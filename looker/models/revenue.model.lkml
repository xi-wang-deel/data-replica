connection: "snowflake_analytics"


# Source schema includes

include: "/looker/views/_deprecated_views/salesforce/*/*dim_partnerships_manager.view.lkml"
include: "/looker/views/_deprecated_views/salesforce/*/*salesforce_model.view.lkml"

include: "/looker/views/revenue/*/*/*.view.lkml"
include: "/looker/views/revenue/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/data/*/*dim_deel_org_chart_relationships.view.lkml"
include: "/looker/views/data/*/*master_country_teams.view.lkml"

include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"

include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*fact_saas_fees.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/invoices/*/*fact_hourly_report.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/contracts/contractors/base/dim_ic_contracts.view.lkml"
include: "/looker/views/core/*/*fact_contracts_activity.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"

include: "/looker/views/fintech/payments/*/*fact_payment_statement_fx_fees_comparisons.view.lkml"

include: "/looker/views/onboarding/*/*dim_public_files.view.lkml"

include: "/looker/views/mobility/mobility_cases/*/*dim_mobility_revenue_breakdown.view.lkml"

include: "/looker/views/reporting/revenue_reconciliation/*/*netsuite_transaction_lines.view.lkml"
include: "/looker/views/reporting/revenue_reconciliation/*/*revenue_reconciliation.view.lkml"




################
#---EXPLORES---#
################

explore: revenues {
  fields: [ALL_FIELDS*,
    -fact_invoices.days_paid_after_issue_and_review_cutoff
  ]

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

  join: dim_deel_org_chart_relationships {
    view_label: "Org Account Owner - Direct Manager"
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.account_owner_email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
    fields: [dim_deel_org_chart_relationships.parent_profile_work_email]
  }

  join: salesforce_model {
    from: salesforce_model
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.account_id} = ${organization.account_id} ;;
  }

  join: salesforce_accounts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.account_id} = ${organization.account_id} ;;
  }

  join: gp_order_forms {
    from: dim_public_files
    type: left_outer
    fields: [gp_order_forms.created_date,gp_order_forms.created_month, gp_order_forms.process_type]
    relationship: many_to_one
    sql_on: ${revenues.organization_id} = ${gp_order_forms.organization_id} ;;
    sql_where: ${gp_order_forms.process_type} = 'msa' ;;
  }

  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.partner_ref_code} = ${partner_pricebook.partner_ref_code} and ${partner_pricebook.account_record_type} = 'Partner/Alliance';;
    fields: [
      partner_pricebook.account_id,
      partner_pricebook.account_name,
      partner_pricebook.account_type,
      partner_pricebook.account_record_type,
      partner_pricebook.partner_channel,
      partner_pricebook.partner_ref_code,
      partner_pricebook.partner_type,
      partner_pricebook.partnerships_manager
    ]
    sql_where: ${partner_pricebook.partner_ref_code} is not null
      ;;
  }

  join: opportunity_team_partnership_manager {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.account_id} = ${opportunity_team_partnership_manager.account_id} ;;
    fields: [
      opportunity_team_partnership_manager.account_id,
      opportunity_team_partnership_manager.account_name,
      opportunity_team_partnership_manager.account_type,
      opportunity_team_partnership_manager.partner_channel,
      opportunity_team_partnership_manager.partner_ref_code,
      opportunity_team_partnership_manager.partner_type,
      opportunity_team_partnership_manager.opportunity_team_partnership_manager,
      opportunity_team_partnership_manager.partnership_team_opportunity_id
    ]
  }

  join: customer_accounts_partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_accounts_partner_pricebook.partner_ref_code} = ${partner_pricebook.partner_ref_code} and ${customer_accounts_partner_pricebook.account_record_type} = 'Customer';;
    fields: [
      customer_accounts_partner_pricebook.account_id,
      customer_accounts_partner_pricebook.account_name,
      customer_accounts_partner_pricebook.account_type,
      customer_accounts_partner_pricebook.partner_channel,
      customer_accounts_partner_pricebook.partner_ref_code,
      customer_accounts_partner_pricebook.partner_type,
      customer_accounts_partner_pricebook.partnerships_manager
    ]
    sql_where: ${customer_accounts_partner_pricebook.partner_ref_code} is not null
      ;;
  }


  join: org_country {
    from:  dim_country
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }

  join: employment_country {
    from:  dim_country
    type: full_outer
    view_label: "EOR Employment Country"
    relationship: many_to_one
    sql_on: ${dim_eor_contracts.eor_country_code} = ${employment_country.alpha_2} ;;
  }

  join: master_country_teams {
    from: master_country_teams
    type: left_outer
    sql_on: ${employment_country.alpha_2} = ${master_country_teams.country_code}::text ;;
    relationship: many_to_one
  }

  join: account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: previous_account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.previous_account_owner_id} = ${previous_account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: eor_revenue_details {
    from: fact_eor_revenues
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_revenue_details.invoice_id} AND ${revenue_stream.revenue_stream_id} in (9, 38);;
  }

  join: eor_benefit_revenue_details {
    from: fact_eor_benefit_revenues_extend
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${eor_benefit_revenue_details.invoice_id} and ${revenue_stream.revenue_stream_id} = 10 ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [dim_eor_contracts.health_plan_enrolled_at_month, dim_eor_contracts.health_insurance_plan_status,
              dim_eor_contracts.end_month, dim_eor_contracts.has_mobility_revenue, dim_eor_contracts.has_mobility_management_fee_revenue, dim_eor_contracts.eor_type]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }
  join: revenue_contracts {
    from: dim_contracts
    fields: [
      revenue_contracts.status,
      revenue_contracts.count,
      revenue_contracts.contract_type_group,
      revenue_contracts.client_legal_entity_id,
      revenue_contracts.is_hourly_compensation,
      revenue_contracts.compensation_currency,
      revenue_contracts.worker_tax_residence_country,
      revenue_contracts.created_at_date,
      revenue_contracts.created_at_month,
      revenue_contracts.created_at_time,
      revenue_contracts.created_at_year,
      revenue_contracts.is_contract_created_via_deel_talent
      ]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${revenue_contracts.contract_id} ;;
  }

  join: revenue_cor_contracts {
    from: dim_ic_contracts
    fields: [
      revenue_cor_contracts.is_shielded,
      revenue_cor_contracts.is_cor_lite
      ]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${revenue_cor_contracts.contract_id} ;;
  }

  join: contract_legal_entity {
    from: dim_legal_entity
    view_label: "Contract Legal Entity"
    relationship: many_to_one
    sql_on: ${revenue_contracts.client_legal_entity_id} = ${contract_legal_entity.legal_entity_id};;
    fields: [contract_legal_entity.legal_entity_id, contract_legal_entity.legal_entity_name]
  }

  join: contracts {
    from: dim_contracts
    fields: [contracts.status, contracts.is_shielded, contracts.ic_is_premium_active, contracts.contract_type, contracts.admin_dash_link, contracts.worker_profile_id, contracts.job_title_group]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${contracts.contract_id} ;;
  }

  join: contracts_activity {
    from: fact_contracts_activity
    fields: [contracts_activity.ic_is_contract_payable_current_month]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.contract_id} = ${contracts_activity.contract_id} ;;
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.team_id} = ${saas_fees_details.team_id} ;;
  }

  join: fact_invoices {
    view_label: "Invoices"
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${fact_invoices.invoice_id} ;;
  }

  join: invoice_recipient_legal_entity {
    from: dim_legal_entity
    view_label: "Invoice Recipient Legal Entity"
    relationship: many_to_one
    sql_on: ${fact_invoices.recipient_legal_entity_id} = ${invoice_recipient_legal_entity.legal_entity_id} ;;
  }

  join: profiles {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.profile_id} = ${profiles.profile_id} ;;
  }

  join: fact_hourly_report {
    type: left_outer
    relationship: one_to_many
    sql_on: ${eor_revenue_details.invoice_id} = ${fact_hourly_report.invoice_id} ;;
  }

  join: fx_fees_comparison {
    from: fact_payment_statement_fx_fees_comparisons
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${fx_fees_comparison.invoice_id}
            and ${fx_fees_comparison.standard_exchange_fee} > 0
            and ${revenue_stream.revenue_category} = 'Fintech invoice'
            and ${revenue_stream.revenue_stream} = 'fxPayinSpread';;
  }

  join: dim_mobility_revenue_breakdown {
    view_label: "Immigration Revenue Breakdown"
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenues.invoice_id} = ${dim_mobility_revenue_breakdown.invoice_id} ;;
  }
}

explore: bod_revenues {}

explore: saas_driver_tree {
  join: contracts {
    from: dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${saas_driver_tree.contract_id} = ${contracts.contract_id} ;;
    sql_where: ${contracts.contract_type_group} != 'eor' ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${contracts.organization_id} ;;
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
    sql_on: ${account_owner.user_id} = ${contracts.account_owner_id};;
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_success_manager.user_id} = ${organization.csm_id};;
  }
}

explore: shield_driver_tree {
  join: contracts {
    from: dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${shield_driver_tree.contract_id} = ${contracts.contract_id} ;;
    sql_where: ${contracts.contract_type_group} != 'eor' ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${contracts.organization_id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${account_owner.user_id} = ${contracts.account_owner_id};;
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_success_manager.user_id} = ${organization.csm_id};;
  }
}

explore: fintech_driver_tree {

  join: profile {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${profile.profile_id} = ${fintech_driver_tree.profile_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${profile.last_organization_id} = ${organization.organization_id} ;;
  }

  join: org_country {
    from:  dim_country
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${org_country.alpha_2} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_success_manager.user_id} = ${organization.csm_id};;
  }
}

explore: eor_driver_tree {
  join: contracts {
    from: dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${eor_driver_tree.contract_id} = ${contracts.contract_id} ;;
    sql_where: ${contracts.contract_type_group} = 'eor' ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${contracts.organization_id} ;;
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
    sql_on: ${account_owner.user_id} = ${contracts.account_owner_id};;
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_success_manager.user_id} = ${organization.csm_id};;
  }
}

explore: revenue_summary {
  view_label: "» Revenue Summary"
  description: "https://deel.cloud.looker.com/projects/deel/files/looker/views/revenue/_MD_docs/explore_revenue_summary.md"
  fields: [ALL_FIELDS*,
    -dim_revenue_stream.count
  ]

  join: dim_revenue_stream {
    view_label: "Revenue Stream"
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenue_summary.revenue_stream} = ${dim_revenue_stream.revenue_stream} ;;
  }
}

explore: fact_revenue_landing  {
  label: "Revenue Landing"
  view_label: "» Revenue Landing"

  join: dim_contracts {
    view_label: "Contract"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_revenue_landing.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_organization {
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${dim_organization.organization_id} ;;
  }
}


explore: netsuite_transaction_lines {
  fields: [ALL_FIELDS*,
    -fact_invoices.days_paid_after_issue_and_review_cutoff
  ]
  from: rpt_netsuite_transaction_lines
  view_label: "» NetSuite Transaction Lines"
  sql_always_where: left(${account_number}, 3) = '400' ;;

  join: fact_invoices {
    view_label: "Invoices"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${netsuite_transaction_lines.invoice_id} = ${fact_invoices.invoice_id} ;;
  }
}

explore: revenue_reconciliation {
  fields: [ALL_FIELDS*,
    -fact_invoices.days_paid_after_issue_and_review_cutoff
  ]
  from: rpt_revenue_reconciliation
  view_label: "» Revenue Reconciliation"

  join: fact_invoices {
    view_label: "Invoices"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${revenue_reconciliation.invoice_id} = ${fact_invoices.invoice_id} ;;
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
