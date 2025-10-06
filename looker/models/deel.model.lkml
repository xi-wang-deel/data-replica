connection: "snowflake_analytics"

# Source schema includes



# Specific other schemas includes, order alphabetically


include: "/looker/views/connectivity/ops_workbench/*/*fact_ops_workbench_tasks.view.lkml"

include: "/looker/views/contracts/*/*deel_service_reports.view.lkml"
include: "/looker/views/contracts/*/*hris_and_gp_contract_amendments.view.lkml"
include: "/looker/views/contracts/benefits/*/*ba_benefit_enrollment_history.view.lkml"
include: "/looker/views/contracts/benefits/*/*fact_ba_change_report.view.lkml"
include: "/looker/views/contracts/extra/*/*provided_equipments.view.lkml"
include: "/looker/views/contracts/extra/*/*dim_equities.view.lkml"
include: "/looker/views/contracts/extra/*/*equipment_activity.view.lkml"
include: "/looker/views/contracts/extra/*/*equity_organization_agreements.view.lkml"
include: "/looker/views/contracts/extra/*/*contractor_file_requirements_and_uploads.view.lkml"
include: "/looker/views/contracts/extra/*/*dpa_activity.view.lkml"
include: "/looker/views/contracts/extra/*/*travel_insurances.view.lkml"
include: "/looker/views/contracts/extra/*/*travel_insurance_activity.view.lkml"
include: "/looker/views/contracts/extra/*/*nda_activity.view.lkml"
include: "/looker/views/contracts/extra/*/*hofy_equipments.view.lkml"
include: "/looker/views/contracts/extra/*/*wework_accesses.view.lkml"
include: "/looker/views/contracts/extra/*/*wework_activity.view.lkml"
include: "/looker/views/contracts/extra/*/*contract_requirements.view.lkml"
include: "/looker/views/contracts/extra/base/dim_partner_settings.view.lkml"
include: "/looker/views/contracts/eor/documents/*/*i9_sections_2.view.lkml"
include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"
include: "/looker/views/contracts/eor/countries/*/*dim_core_ops_country_owner.view.lkml"
include: "/looker/views/contracts/eor/documents/*/*i9_sections_1.view.lkml"
include: "/looker/views/contracts/eor/payroll/*/*fact_eor_off_cycles.view.lkml"
include: "/looker/views/contracts/framework/*/*scope_of_work.view.lkml"
include: "/looker/views/contracts/framework/*/*document_templates.view.lkml"
include: "/looker/views/contracts/peo/*/*peo_pricing.view.lkml"
include: "/looker/views/contracts/shield/*/*shielded_contract_refund_methods.view.lkml"
include: "/looker/views/contracts/shield/*/*shield_deposit_refunds.view.lkml"
include: "/looker/views/contracts/shield/*/*cor_compliance_risks.view.lkml"


include: "/looker/views/core/*/*dim_hris_profiles.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*compensation_report.view.lkml"
include: "/looker/views/core/*/*contract_personal_information.view.lkml"
include: "/looker/views/core/*/*contract_terminations.view.lkml"
include: "/looker/views/core/*/*+contract_terminations.view.lkml"
include: "/looker/views/core/invoices/*/*fact_hourly_report.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_invoice_attributes.view.lkml"
include: "/looker/views/core/*/*fact_saas_fees.view.lkml"
include: "/looker/views/core/*/*fact_work_statements.view.lkml"
include: "/looker/views/core/*/*running_active_clients.view.lkml"
include: "/looker/views/core/*/*fact_profile_events.view.lkml"
include: "/looker/views/core/*/*dim_automation_rule.view.lkml"
include: "/looker/views/core/invoices/*/*dim_credit_notes.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_organization_profiles.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/*/*dim_team_profiles.view.lkml"
include: "/looker/views/core/*/*dim_shareholders.view.lkml"
include: "/looker/views/core/*/*dim_user.view.lkml"
include: "/looker/views/core/*/*dim_feedbacks.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_payment_statements.view.lkml"
include: "/looker/views/core/invoices/*/*dim_refund_statements.view.lkml"
include: "/looker/views/core/invoices/*/*dim_credit_notes.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoice_line_item.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"
include: "/looker/views/core/utilities/*/*dim_date.view.lkml"


include: "/looker/views/data/*/*dbt_monitoring_alerts.view.lkml"
include: "/looker/views/data/*/*dim_deel_org_chart_relationships.view.lkml"
include: "/looker/views/data/*/*dim_looker_users.view.lkml"
include: "/looker/views/data/*/*fact_dbt_model_executions.view.lkml"
include: "/looker/views/data/*/*fact_cursor_daily_usage.view.lkml"
include: "/looker/views/data/github/*/*fact_github_copilot_daily_usage.view.lkml"
include: "/looker/views/data/github/refined/+fact_github_pull_requests.view.lkml"
include: "/looker/views/data/github/base/dim_github_user.view.lkml"
include: "/looker/views/data/github/base/dim_github_repository.view.lkml"


include: "/looker/views/deel_growth/sales/*/*.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"



include: "/looker/views/deel_hr/deel_hr_core/*/*dim_hris_profile_demographics.view.lkml"


include: "/looker/views/machine_learning/*/*fincrime_risk_scoring_contractor.view.lkml"


include: "/looker/views/fintech/finance/*/*contract_deposits.view.lkml"
include: "/looker/views/fintech/finance/*/*contractor_balances.view.lkml"
include: "/looker/views/fintech/finance/*/*fintech__margin_payin.view.lkml"
include: "/looker/views/fintech/payments/*/*client_balance_transactions.view.lkml"
include: "/looker/views/fintech/payments/*/*payments_method_validations.view.lkml"
include: "/looker/views/fintech/payments/*/*prepaid_billing_client_contracts.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_requests.view.lkml"
include: "/looker/views/fintech/payments/*/*peo_packages_funding.view.lkml"
include: "/looker/views/fintech/payments/*/*prepaid_billing_periods.view.lkml"
include: "/looker/views/fintech/payments/*/*auto_billing_configurations.view.lkml"
include: "/looker/views/fintech/payments/wallets/*/*client_wallets.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_bts_payment_requests.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_transactions.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payments_transaction_allocations.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_pro_rata_payments.view.lkml"
include: "/looker/views/fintech/payments/*/*payment_issues.view.lkml"
include: "/looker/views/fintech/payments/*/*payments.view.lkml"
include: "/looker/views/fintech/payments/*/*dim_payments_method.view.lkml"
include: "/looker/views/fintech/payments/*/*payment_requests_joined.view.lkml"
include: "/looker/views/fintech/payments/*/*payout_packages.view.lkml"
include: "/looker/views/fintech/payments/*/*share_authorizations.view.lkml"
include: "/looker/views/fintech/payments/wallets/*/*wallets.view.lkml"
include: "/looker/views/fintech/payments/wallets/*/*wallet_transactions.view.lkml"
include: "/looker/views/fintech/payments/wallets/*/*dim_wallets.view.lkml"
include: "/looker/views/fintech/payments/wallets/*/*dim_wallets_accounts.view.lkml"
include: "/looker/views/fintech/payments/wallets/*/*dim_wallets_provider_accounts.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawal_notifications.view.lkml"
include: "/looker/views/fintech/payments/invoices/*/*dim_invoicing_service_invoices.view.lkml"
include: "/looker/views/fintech/payments/*/*dim_client_method.view.lkml"
include: "/looker/views/fintech/payments/invoices/*/*fact_invoices_payment_cycles.view.lkml"
include: "/looker/views/fintech/payments/invoices/*/*fact_invoice_payments_transactions.view.lkml"
include: "/looker/views/fintech/payments/invoices/*/*fact_paygroup_invoices.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_cycle.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_methods.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_transactions.view.lkml"
include: "/looker/views/fintech/payments/*/*credit_control_organization_documents.view.lkml"
include: "/looker/views/fintech/payments/*/*running_30_d_active_contractors.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawals.view.lkml"
include: "/looker/views/fintech/payments/deel_cards/*/*dim_card_user.view.lkml"
include: "/looker/views/fintech/payments/deel_cards/*/*fact_cards.view.lkml"
include: "/looker/views/fintech/treasury/*/*fact_treasury_reconciliations.view.lkml"
include: "/looker/views/fintech/treasury/*/*fact_treasury_transactions.view.lkml"
include: "/looker/views/fintech/treasury/*/*sardine_transaction_logs.view.lkml"
include: "/looker/views/fintech/treasury/*/*dim_treasury_account.view.lkml"

include: "/looker/views/fintech/payments/*/*dim_payment_automations.view.lkml"
include: "/looker/views/fintech/payments/*/*dim_payment_beneficiaries.view.lkml"

include: "/looker/views/fintech/payments/*/*dim_payment_request_activity_logs.view.lkml"

include: "../views/ops/admin/*/*dim_country_assignments.view.lkml"
include: "../views/ops/admin/*/*dim_entity_assignments.view.lkml"


include: "/looker/views/payroll/payroll/derived/*derived_prms_capacity.view.lkml"
include: "/looker/views/payroll/payroll/*/*dim_payroll_employments.view.lkml"
include: "/looker/views/payroll/global_payroll/*/*dim_gp_entities.view.lkml"
include: "/looker/views/payroll/global_payroll/*/*fact_gp_employments_activity.view.lkml"
include: "/looker/views/payroll/payroll/*/*fact_payroll_cycles.view.lkml"
include: "/looker/views/payroll/payroll/*/*dim_payroll_entities.view.lkml"


include: "/looker/views/platform/*/*fact_admin_role_requests.view.lkml"
include: "/looker/views/platform/*/*fact_admin_role_approvals.view.lkml"
include: "/looker/views/platform/*/*fact_trusted_devices.view.lkml"
include: "/looker/views/platform/notifications/*/*dim_email_notification_settings.view.lkml"
include: "/looker/views/platform/notifications/*/*dim_notifications.view.lkml"
include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"


include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_entities.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_entity_steps.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_organizations.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_organization_steps.view.lkml"
include: "/looker/views/onboarding/*/*fact_organization_post_onboarding.view.lkml"
include: "/looker/views/onboarding/*/*dim_organization_onboarding_info.view.lkml"
include: "/looker/views/onboarding/*/*dim_custom_termination_reasons.view.lkml"
include: "/looker/views/onboarding/*/*dim_products_of_interests.view.lkml"
include: "/looker/views/onboarding/*/*first_contract_type_per_country.view.lkml"
include: "/looker/views/onboarding/*/*first_contract_type_per_organization.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_contracts.view.lkml"
include: "/looker/views/onboarding/*/*dim_signup_and_onboarding_contract_steps.view.lkml"
include: "/looker/views/onboarding/*/*dim_public_files.view.lkml"
include: "/looker/views/onboarding/documents/*/*worker_document_requirements.view.lkml"
include: "/looker/views/onboarding/documents/*/*dim_worker_document_requirements_breakdown.view.lkml"
include: "/looker/views/onboarding/documents/*/*dim_organization_document_status.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_poa_documents.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_ndas.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_secure_vault_files_tags.view.lkml"
include: "/looker/views/onboarding/documents/*/*fact_legal_entity_document_requests.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd1_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd2_screenings.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd1_checks.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_cdd2_checks.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_poa_verifications.view.lkml"
include: "/looker/views/onboarding/verifications/*/*fact_screenings.view.lkml"
include: "/looker/views/onboarding/home/*/*dim_custom_widgets.view.lkml"
include: "/looker/views/onboarding/home/*/*fact_custom_widgets.view.lkml"

include: "/looker/views/ops/jira/refined/+fact_jira_issues.view.lkml"
include: "/looker/views/ops/jira/refined/+fact_jira_slas.view.lkml"

include: "/looker/views/reporting/product/onboarding/*/*rpt_product_adoption_date.view.lkml"
include: "/looker/views/reporting/product/onboarding/*/**/*rpt_product_recommendation_ab_test.view.lkml"
include: "/looker/views/reporting/product/deel_public/*/**/*rpt_organization_document_summary.view.lkml"






################
#---EXPLORES---#
################


explore: active_contractors_30d { #new explore for merge queries
  label: "Contractors Activity"
  description: "This explore contains running number of active contractors (last 30 days) measure for specific OKR-related data models."
}

explore: active_clients { #new explore for merge queries
  label: "Organizations Activity"
  description: "This explore returns one row per day on running 30, 14, 7 days of unique active clients"
}

explore: cor_compliance_risks {
  description: "This model shows the product recommendation cycles and adoption status to track the success of recommendations made through various channels"
  label: "COR Compliance Risks"
  view_label: "» COR Compliance Risks"
}



explore: dim_date {
}

explore: dim_country {
  label: "Country"
  description: "This explore just contains country details from 'dim_country' and can be used in merged queries"
}

explore: compensation_report {
  view_label: "» Compensation Report"

# default to having internal deel eors excluded.
# Exclude outliers with earnings below 1k USD and above 500k USD. Also exlude outliers with annualized_earnings_usd_last_365d_ago with earnings below 1k USD and above 500k USD.
  sql_always_where: (${compensation_report.eor_is_internal} is null or ${compensation_report.eor_is_internal} = false)
                    and ${compensation_report.annualized_earnings_usd} between 1000 and 500000
                    and ((${compensation_report.annualized_earnings_usd_365d_ago} between 1000 and 500000) or ${compensation_report.annualized_earnings_usd_365d_ago} is null ) ;;
  from: compensation_report
  always_filter: {
    filters: [compensation_report.annualized_earnings_usd: "NOT NULL", compensation_report.is_active_on_date: "yes"]
  }
  join: contract_personal_information {
    from: contract_personal_information
    view_label: "Contract Personal Information"
    type: left_outer
    sql_on: ${compensation_report.contract_id} = ${contract_personal_information.contract_id} ;;
    relationship: many_to_one
    fields: [gender]
  }
}

explore: contractor_balances {
  view_label: "» Contractor Balances"
  join: dim_profile {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${contractor_balances.profile_id} ;;
  }
  join: organization {
    view_label: "Profile Organization"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.last_organization_id} = ${organization.id} ;;
  }
}

explore: child_invoices {
  from: dim_child_invoices
  view_label: "» Child Invoices"
  join: parent_invoices {
    from: dim_payment_statements
    type: full_outer
    relationship: many_to_one
    sql_on: ${child_invoices.parent_invoice_id} = ${parent_invoices.invoice_id} ;;
  }

  join: child_invoice_attributes {
    from:  dim_invoice_attributes
    view_label: "Invoice Attributes Child"
    type: left_outer
    relationship: one_to_one
    sql_on: ${child_invoices.invoice_id} = ${child_invoice_attributes.invoice_id} ;;
  }

  join: parent_invoice_attributes {
    from:  dim_invoice_attributes
    view_label: "Invoice Attributes Parents"
    type: left_outer
    relationship: one_to_one
    sql_on: ${parent_invoices.invoice_id} = ${parent_invoice_attributes.invoice_id} ;;
  }


  join: shield_msa_invoices {
    from: dim_child_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${parent_invoices.shield_msa_invoice_id} = ${shield_msa_invoices.invoice_id} ;;
    sql_where: ${shield_msa_invoices.contract_type} = 'shield_msa' ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.team_id} = ${team.team_id} ;;
  }

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: shield_deposit_refunds {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_contracts.contract_id} = ${shield_deposit_refunds.contract_id} ;;
  }

  join: shielded_contract_refund_methods {
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_contracts.contract_id} = ${shielded_contract_refund_methods.contract_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.organization_id} = ${organization.id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${parent_invoices.profile_id} = ${client.profile_id} ;;
  }

  join: child_client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoice_attributes.transformed_client_profile_id} = ${child_client.profile_id} ;;
  }

  join: child_contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoice_attributes.transformed_contractor_profile_id} = ${child_contractor.profile_id} ;;
  }

  join: automation_rules {
    from: dim_automation_rule
    type: left_outer
    relationship: many_to_one
    sql_on: ${parent_invoices.automation_rule_id} = ${automation_rules.automation_rule_id} ;;
  }

  join: fact_transactions {
    from: fact_transactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_transactions.transaction_id} = ${child_invoices.transaction_id} ;;
  }

  join: fintech__margin_payin {
    from: fintech__margin_payin
    view_label: "Fintech Margin Pay-in"
    relationship: one_to_many
    type: left_outer
    sql_on: ${child_invoices.parent_invoice_id} = ${fintech__margin_payin.invoice_id}
            and ${fintech__margin_payin.unique_invoice_filter} = true
    ;;
  }

  join: dim_treasury_account {
    from:  dim_treasury_account
    view_label: "Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${fintech__margin_payin.financial_account_id} = ${dim_treasury_account.financial_account_id} ;;
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${saas_fees_details.team_id} ;;
  }

  join: fact_hourly_report {
    type: left_outer
    sql_on: ${child_invoices.invoice_id} = ${fact_hourly_report.invoice_id} ;;
    relationship: one_to_many
  }

  join: sender_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.sender_legal_entity_id} = ${sender_legal_entity_details.legal_entity_id} ;;
  }

  join: recipient_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.recipient_legal_entity_id} = ${recipient_legal_entity_details.legal_entity_id} ;;
  }

  join: fact_invoice_line_item {
    view_label: "Invoice Line Items"
    from: fact_invoice_line_item
    type: left_outer
    relationship: one_to_many
    sql_on: ${child_invoices.invoice_id} = ${fact_invoice_line_item.invoice_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: fact_payment_methods {
    from: fact_payment_methods
    type: left_outer
    view_label: "Payment Methods"
    sql_on: ${child_invoices.payment_method_id} = ${fact_payment_methods.method_id} ;;
    relationship: many_to_one
  }

  join: credit_notes {
    from: dim_credit_notes # Assuming you want to join to the same view 'fact_invoices', aliased as 'credit_notes'
    view_label: "Credit Notes (Invoices)"
    type: left_outer
    relationship: one_to_many
    # Modified sql_on:
    sql_on: ${child_invoices.invoice_id} = ${credit_notes.refund_for} ;;
  }

  join: child_contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Child Contractor Country"
    # No change needed in sql_on as it doesn't reference the base explore table.
    # Depends on 'child_contractor' join (which IS present in child_invoices).
    sql_on: ${child_contractor.country} = ${child_contractor_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: cor_contracts {
    from:  dim_contracts
    view_label: "COR Contracts"
    type: left_outer
    relationship: many_to_one
    # No change needed in sql_on as it doesn't reference the base explore table.
    # Depends on 'fact_hourly_report' join (which IS present in child_invoices).
    sql_on: ${fact_hourly_report.shield_source_contract_id} = ${cor_contracts.contract_id} ;;
    fields: [ # Check if you need these specific fields
      cor_contracts.contract_oid,
      cor_contracts.contract_type_main,
      cor_contracts.contract_type_group,
      cor_contracts.state
    ]
  }

  join: deel_service_reports {
    # from: deel_service_reports # Implied if 'from' is omitted
    view_label: "Service Reports"
    type: left_outer
    # Modified sql_on:
    sql_on: ${child_invoices.invoice_id} = ${deel_service_reports.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_invoices_payment_cycles {
    # from: fact_invoices_payment_cycles # Implied if 'from' is omitted
    type: left_outer
    # Modified sql_on:
    sql_on: ${child_invoices.invoice_id} = ${fact_invoices_payment_cycles.invoice_id} ;;
    relationship: one_to_many
    # *** WARNING: This join is required by 'fact_payment_cycle' below. ***
  }

  join: fact_payment_cycle {
    # from: fact_payment_cycle # Implied if 'from' is omitted
    type: left_outer
    # No change needed in sql_on as it doesn't reference the base explore table.
    # *** WARNING: This join depends on 'fact_invoices_payment_cycles' (above), which is also missing from the original child_invoices explore. Add 'fact_invoices_payment_cycles' first for this to work. ***
    sql_on: ${fact_invoices_payment_cycles.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
    relationship: one_to_many
  }

  join: dim_invoicing_service_invoices {
    view_label: "Invoicing Service Migration"
    type: left_outer
    # Modified sql_on:
    sql_on: ${child_invoices.invoice_id} = ${dim_invoicing_service_invoices.invoice_id} ;;
    relationship: one_to_one
  }

  join: legal_entity_country_details {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    # No change needed in sql_on as it doesn't reference the base explore table.
    # Depends on 'organization' join (which IS present in child_invoices).
    sql_on: ${organization.legal_entity_country_code} = ${legal_entity_country_details.alpha_2} ;;
  }

  join: fact_eor_off_cycles {
    view_label: " Fact EOR Off Cycles"
    type: left_outer
    relationship: one_to_one
    # Modified sql_on:
    sql_on: ${child_invoices.invoice_id} = ${fact_eor_off_cycles.invoice_id} ;;
    # *** WARNING: This join is required by 'fact_payroll_cycles' below. ***
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    # No change needed in sql_on as it doesn't reference the base explore table.
    # *** WARNING: This join depends on 'fact_eor_off_cycles' (above), which is also missing from the original child_invoices explore. Add 'fact_eor_off_cycles' first for this to work. ***
    sql_on: ${fact_eor_off_cycles.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

}

explore: fact_payment_requests {
  view_label: "» Payment Requests"
  from: fact_payment_requests
  join: fact_bts_payment_requests {
    relationship: one_to_one
    sql_on: ${fact_bts_payment_requests.uuid}=${fact_payment_requests.external_id} ;;
  }
  join: dim_payments_method {
    from: dim_payments_method
    view_label: "Payment Method Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.method_uuid} = ${dim_payments_method.payment_method_uuid} ;;
  }
  join: dim_user {
    from:  dim_user
    view_label: "Assignee User Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.assignee_per_country_user_id} = ${dim_user.user_id} ;;
    fields: [dim_user.email]
  }
  join: dim_contracts {
    from:  dim_contracts
    view_label: "Contract Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.beneficiary_id} = ${dim_contracts.contract_oid} ;;
  }
  join: dim_organization {
    from:  dim_organization
    view_label: "Organization Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_legal_entity {
    from:  dim_legal_entity
    view_label: "Legal Entity Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
  join: dim_country_assignments {
    view_label: "Country Assignments"
    relationship: many_to_many
    sql_on: ${fact_payment_requests.employment_country} = ${dim_country_assignments.country_code} ;;
  }
  join: employment_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.employment_country} = ${employment_country.alpha_2} ;;
  }
  join: peo_packages_funding {
    view_label: "PEO Packages Funding"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.package_id} = ${peo_packages_funding.payment_package_id} ;;
  }

  join: dim_payment_beneficiaries {
    from: dim_payment_beneficiaries
    view_label: "Dim Payment Beneficiaries"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_payment_requests.beneficiary_id} = ${dim_payment_beneficiaries.beneficiary_id} ;;
  }

  join: payments {
    from: payments
    view_label: "Payments"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payment_requests.request_id} = ${payments.payment_request_id} ;;
  }

  join: dim_payment_automations {
    from: dim_payment_automations
    view_label: "Dim Payment Automations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${payments.payment_id} = ${dim_payment_automations.payment_id} ;;
  }

  join: dim_payment_request_activity_logs {
    from: dim_payment_request_activity_logs
    view_label: "Payment Request Activity Logs"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_payment_requests.request_id} = ${dim_payment_request_activity_logs.payment_request_id} ;;
  }

  join: fact_payroll_cycles {
    from: fact_payroll_cycles
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_payment_requests.payroll_event_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

}

explore: payment_requests_joined {}

explore: payout_packages {}

explore: payment_statements {
  from: dim_payment_statements
  view_label: "» Payment Statements"
  join: child_invoices {
    from: dim_child_invoices
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.parent_invoice_id} = ${payment_statements.invoice_id} ;;
  }

  join: invoice_attributes {
    view_label: "Invoice Attributes Parent"
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${payment_statements.invoice_id} = ${invoice_attributes.invoice_id} ;;
  }

  join: child_invoice_attributes {
    view_label: "Invoice Attributes Child"
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${child_invoices.invoice_id} = ${child_invoice_attributes.invoice_id} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.team_id} = ${team.team_id} ;;
  }

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [dim_eor_contracts.eor_id]
    type: left_outer
    relationship: one_to_one
    sql_on:  ${dim_eor_contracts.contract_id} = ${dim_contracts.contract_id};;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: parent_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${payment_statements.organization_id} = ${parent_organization.id} ;;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${payment_statements.profile_id} = ${client.profile_id} ;;
  }

  join: child_client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.profile_id} = ${child_client.profile_id} ;;
  }

  join: child_contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${child_invoices.contractor_profile_id} = ${child_contractor.profile_id} ;;
  }

  join: automation_rules {
    from: dim_automation_rule
    type: left_outer
    relationship: many_to_one
    sql_on: ${payment_statements.automation_rule_id} = ${automation_rules.automation_rule_id} ;;
  }

  join: invoice_payments_transactions {
    from: fact_invoice_payments_transactions
    type: left_outer
    relationship: one_to_many
    sql_on: ${payment_statements.invoice_id} = ${invoice_payments_transactions.invoice_id} ;;
  }

  join: payment_transactions {
    from: fact_payment_transactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoice_payments_transactions.payments_transaction_id} = ${payment_transactions.payment_transaction_id} ;;
  }

  join: fact_payments_transaction_allocations {
      from: fact_payments_transaction_allocations
      type: left_outer
      relationship: one_to_many
      sql_on: ${payment_transactions.payment_transaction_id} = ${fact_payments_transaction_allocations.payments_transaction_id};;
  }

  join: sender_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${payment_statements.sender_legal_entity_id} = ${sender_legal_entity_details.legal_entity_id} ;;
  }

  join: recipient_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${payment_statements.recipient_legal_entity_id} = ${recipient_legal_entity_details.legal_entity_id} ;;
  }

  join: child_contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Child Contractor Country"
    # No change needed in sql_on as it doesn't reference the base explore table.
    # Depends on 'child_contractor' join (which IS present in parent_invoices).
    sql_on: ${child_contractor.country} = ${child_contractor_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: fact_transactions {
    from: fact_transactions # Assuming you join to the view 'fact_transactions'
    type: left_outer
    relationship: many_to_one
    # Modified sql_on:
    sql_on: ${fact_transactions.transaction_id} = ${payment_statements.transaction_id} ;;
    # Note: parent_invoices already joins 'invoice_payments_transactions' and 'payment_transactions'.
    # Adding this join might be redundant or conflict depending on your data model. Review carefully.
  }

  join: fintech__margin_payin {
    from: fintech__margin_payin
    view_label: "Parent Invoice - fintech pay-in" # Consider if this label is appropriate for parent_invoices
    type: left_outer
    relationship: many_to_one
    sql_on:  ${payment_statements.parent_invoice_id} = ${fintech__margin_payin.invoice_id}
      and ${fintech__margin_payin.unique_invoice_filter} = true ;;
    fields: [provider] # Check if you need these specific fields
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${saas_fees_details.team_id} ;;
  }

  join: deel_service_reports {
    view_label: "Service Reports"
    type: left_outer
    sql_on: ${payment_statements.invoice_id} = ${deel_service_reports.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_invoices_payment_cycles {
    type: left_outer
    sql_on: ${payment_statements.invoice_id} = ${fact_invoices_payment_cycles.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_payment_cycle {
    type: left_outer
    sql_on: ${fact_invoices_payment_cycles.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
    relationship: one_to_many
  }

  join: dim_invoicing_service_invoices {
    view_label: "Invoicing Service Migration"
    type: left_outer
    sql_on: ${payment_statements.invoice_id} = ${dim_invoicing_service_invoices.invoice_id} ;;
    relationship: one_to_one
  }

  join: legal_entity_country_details {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${legal_entity_country_details.alpha_2} ;;
  }

  join: fact_eor_off_cycles {
    view_label: " Fact EOR Off Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${payment_statements.invoice_id} = ${fact_eor_off_cycles.invoice_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_off_cycles.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: dim_payments_method {
    from: dim_payments_method
    relationship: many_to_one
    view_label: "Bank Details"
    fields: [dim_payments_method.address_country]
    sql_on: ${payment_statements.payment_method_id} = ${dim_payments_method.payment_method_id} ;;
  }

  join: dim_country {
    from: dim_country
    relationship: many_to_one
    view_label: "Bank Details"
    fields: [dim_country.currency_code]
    sql_on: ${dim_payments_method.address_country} = ${dim_country.alpha_2} ;;
  }

}

explore: credit_notes {
  from: dim_credit_notes

  join: credit_notes_attributes {
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${credit_notes.invoice_id} = ${credit_notes.invoice_id} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.team_id} = ${team.team_id} ;;
  }

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [dim_eor_contracts.eor_id]
    type: left_outer
    relationship: one_to_one
    sql_on:  ${dim_eor_contracts.contract_id} = ${dim_contracts.contract_id};;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: parent_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.organization_id} = ${parent_organization.id} ;;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.profile_id} = ${client.profile_id} ;;
  }

  join: child_client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.profile_id} = ${child_client.profile_id} ;;
  }

  join: child_contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.contractor_profile_id} = ${child_contractor.profile_id} ;;
  }

  join: automation_rules {
    from: dim_automation_rule
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.automation_rule_id} = ${automation_rules.automation_rule_id} ;;
  }

  join: invoice_payments_transactions {
    from: fact_invoice_payments_transactions
    type: left_outer
    relationship: one_to_many
    sql_on: ${credit_notes.invoice_id} = ${invoice_payments_transactions.invoice_id} ;;
  }

  join: payment_transactions {
    from: fact_payment_transactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoice_payments_transactions.payments_transaction_id} = ${payment_transactions.payment_transaction_id} ;;
  }

  join: fact_payments_transaction_allocations {
      from: fact_payments_transaction_allocations
      type: left_outer
      relationship: one_to_many
      sql_on: ${payment_transactions.payment_transaction_id} = ${fact_payments_transaction_allocations.payments_transaction_id};;
  }

  join: sender_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.sender_legal_entity_id} = ${sender_legal_entity_details.legal_entity_id} ;;
  }

  join: recipient_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${credit_notes.recipient_legal_entity_id} = ${recipient_legal_entity_details.legal_entity_id} ;;
  }

  join: child_contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Child Contractor Country"
    # No change needed in sql_on as it doesn't reference the base explore table.
    # Depends on 'child_contractor' join (which IS present in parent_invoices).
    sql_on: ${child_contractor.country} = ${child_contractor_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: fact_transactions {
    from: fact_transactions # Assuming you join to the view 'fact_transactions'
    type: left_outer
    relationship: many_to_one
    # Modified sql_on:
    sql_on: ${fact_transactions.transaction_id} = ${credit_notes.transaction_id} ;;
    # Note: parent_invoices already joins 'invoice_payments_transactions' and 'payment_transactions'.
    # Adding this join might be redundant or conflict depending on your data model. Review carefully.
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${saas_fees_details.team_id} ;;
  }

  join: fact_hourly_report {
    view_label: "Hourly Reports"
    type: left_outer
    sql_on: ${credit_notes.invoice_id} = ${fact_hourly_report.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_invoice_line_item {
    view_label: "Invoice Line Items"
    from: fact_invoice_line_item
    type: left_outer
    relationship: one_to_many
    sql_on: ${credit_notes.invoice_id} = ${fact_invoice_line_item.invoice_id} ;;
  }

  join: cor_contracts {
    from:  dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_hourly_report.shield_source_contract_id} = ${cor_contracts.contract_id} ;;
    fields: [ # Check if you need these specific fields
      cor_contracts.contract_oid,
      cor_contracts.contract_type_main,
      cor_contracts.contract_type_group,
      cor_contracts.state
    ]
  }

  join: deel_service_reports {
    view_label: "Service Reports"
    type: left_outer
    sql_on: ${credit_notes.invoice_id} = ${deel_service_reports.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_invoices_payment_cycles {
    type: left_outer
    sql_on: ${credit_notes.invoice_id} = ${fact_invoices_payment_cycles.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_payment_cycle {
    type: left_outer
    sql_on: ${fact_invoices_payment_cycles.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
    relationship: one_to_many
  }

  join: dim_invoicing_service_invoices {
    view_label: "Invoicing Service Migration"
    type: left_outer
    sql_on: ${credit_notes.invoice_id} = ${dim_invoicing_service_invoices.invoice_id} ;;
    relationship: one_to_one
  }

  join: legal_entity_country_details {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${legal_entity_country_details.alpha_2} ;;
  }

  join: fact_eor_off_cycles {
    view_label: " Fact EOR Off Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${credit_notes.invoice_id} = ${fact_eor_off_cycles.invoice_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_off_cycles.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

}

explore: refund_statements {
  from: dim_credit_notes

  join: refund_statements_attributes {
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${refund_statements.invoice_id} = ${refund_statements.invoice_id} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.team_id} = ${team.team_id} ;;
  }

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    fields: [dim_eor_contracts.eor_id]
    type: left_outer
    relationship: one_to_one
    sql_on:  ${dim_eor_contracts.contract_id} = ${dim_contracts.contract_id};;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: parent_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.organization_id} = ${parent_organization.id} ;;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.profile_id} = ${client.profile_id} ;;
  }

  join: child_client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.profile_id} = ${child_client.profile_id} ;;
  }

  join: child_contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.contractor_profile_id} = ${child_contractor.profile_id} ;;
  }

  join: automation_rules {
    from: dim_automation_rule
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.automation_rule_id} = ${automation_rules.automation_rule_id} ;;
  }

  join: invoice_payments_transactions {
    from: fact_invoice_payments_transactions
    type: left_outer
    relationship: one_to_many
    sql_on: ${refund_statements.invoice_id} = ${invoice_payments_transactions.invoice_id} ;;
  }

  join: payment_transactions {
    from: fact_payment_transactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoice_payments_transactions.payments_transaction_id} = ${payment_transactions.payment_transaction_id} ;;
  }

  join: fact_payments_transaction_allocations {
      from: fact_payments_transaction_allocations
      type: left_outer
      relationship: one_to_many
      sql_on: ${payment_transactions.payment_transaction_id} = ${fact_payments_transaction_allocations.payments_transaction_id};;
  }

  join: sender_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.sender_legal_entity_id} = ${sender_legal_entity_details.legal_entity_id} ;;
  }

  join: recipient_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${refund_statements.recipient_legal_entity_id} = ${recipient_legal_entity_details.legal_entity_id} ;;
  }

  join: child_contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Child Contractor Country"
    # No change needed in sql_on as it doesn't reference the base explore table.
    # Depends on 'child_contractor' join (which IS present in parent_invoices).
    sql_on: ${child_contractor.country} = ${child_contractor_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: fact_transactions {
    from: fact_transactions # Assuming you join to the view 'fact_transactions'
    type: left_outer
    relationship: many_to_one
    # Modified sql_on:
    sql_on: ${fact_transactions.transaction_id} = ${refund_statements.transaction_id} ;;
    # Note: parent_invoices already joins 'invoice_payments_transactions' and 'payment_transactions'.
    # Adding this join might be redundant or conflict depending on your data model. Review carefully.
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${saas_fees_details.team_id} ;;
  }

  join: fact_hourly_report {
    view_label: "Hourly Reports"
    type: left_outer
    sql_on: ${refund_statements.invoice_id} = ${fact_hourly_report.invoice_id} ;;
    relationship: one_to_many
  }

  join: cor_contracts {
    from:  dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_hourly_report.shield_source_contract_id} = ${cor_contracts.contract_id} ;;
    fields: [ # Check if you need these specific fields
      cor_contracts.contract_oid,
      cor_contracts.contract_type_main,
      cor_contracts.contract_type_group,
      cor_contracts.state
    ]
  }

  join: deel_service_reports {
    view_label: "Service Reports"
    type: left_outer
    sql_on: ${refund_statements.invoice_id} = ${deel_service_reports.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_invoices_payment_cycles {
    type: left_outer
    sql_on: ${refund_statements.invoice_id} = ${fact_invoices_payment_cycles.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_payment_cycle {
    type: left_outer
    sql_on: ${fact_invoices_payment_cycles.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
    relationship: one_to_many
  }

  join: dim_invoicing_service_invoices {
    view_label: "Invoicing Service Migration"
    type: left_outer
    sql_on: ${refund_statements.invoice_id} = ${dim_invoicing_service_invoices.invoice_id} ;;
    relationship: one_to_one
  }

  join: legal_entity_country_details {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${legal_entity_country_details.alpha_2} ;;
  }

  join: fact_eor_off_cycles {
    view_label: " Fact EOR Off Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${refund_statements.invoice_id} = ${fact_eor_off_cycles.invoice_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_off_cycles.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }


}

explore: clients {
  from: dim_profile
  join: client_methods {
    from: dim_client_method
    type: left_outer
    relationship: one_to_many
    sql_on: ${clients.profile_id} = ${client_methods.profile_id} ;;
  }

  join: dim_organization_profiles {
    from: dim_organization_profiles
    type: left_outer
    relationship: one_to_many
    sql_on: ${clients.profile_id} = ${dim_organization_profiles.profile_id} ;;
  }

  join: dim_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization_profiles.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: teams {
  from: dim_team
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${teams.organization_id} = ${organization.id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

}

explore: withdrawals {
  view_label: "» Withdrawals"

  join: payments {
    type: left_outer
    relationship: one_to_many
    sql_on: ${withdrawals.transaction_id} = ${payments.client_ref};;
  }
  join: dim_automation_rule {
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.automation_rule_id} = ${dim_automation_rule.automation_rule_id};;
  }
  join: withdrawal_notifications {
    from: withdrawal_notifications
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawal_notifications.payment_id} = ${payments.payment_id};;
  }
  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.withdrawer_profile_id} = ${contractor.profile_id} ;;
  }
  join: withdrawal_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.country} = ${withdrawal_country.alpha_2} ;;
  }
  join: contractor_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${contractor.country} = ${contractor_country.alpha_2} ;;
  }
  join: dim_payments_method {
    from: dim_payments_method
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.payments_method_uuid} = ${dim_payments_method.payment_method_uuid} ;;
  }
  join: fincrime_risk_scoring_contractor {
    from: fincrime_risk_scoring_contractor
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawals.withdrawer_profile_id} = ${fincrime_risk_scoring_contractor.profile_id} ;;
  }
  join: dim_organization {
    view_label: "Last Payin Organization"
    type:  left_outer
    relationship: many_to_one
    sql_on:  ${withdrawals.last_payin_organization_id}=${dim_organization.id};;
  }

  join: dim_contracts {
    view_label: "Last Payin Organization Contracts"
    fields: [dim_contracts.contract_oid, dim_contracts.is_active_now, dim_contracts.count]
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payments_method.profile_id} = ${dim_contracts.worker_profile_id}
      and ${withdrawals.last_payin_organization_id}=${dim_contracts.organization_id};;
  }

  join: fact_profile_events {
    from: fact_profile_events
    view_label: "Profile Events"
    relationship: one_to_many
    type: left_outer
    sql_on: ${withdrawals.withdrawal_id} = ${fact_profile_events.withdrawal_id};;
  }

  join: event_actor_admin_user {
    from: dim_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_profile_events.actor_id} = ${event_actor_admin_user.user_id}
      and ${fact_profile_events.actor_type} = 'AdminAgent' ;;
  }

  join: dim_deel_org_chart_relationships {
    view_label: "Deel Org Chart Relationships"
    from: dim_deel_org_chart_relationships
    type: left_outer
    sql_on: ${event_actor_admin_user.email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
    relationship: many_to_one
    fields: [dim_deel_org_chart_relationships.view_pure_set*]
  }

  join: sardine_transaction_logs {
    from: sardine_transaction_logs
    view_label: "Sardine Transaction Logs"
    type:  left_outer
    relationship: one_to_one
    sql_on: ${withdrawals.transaction_id} = ${sardine_transaction_logs.transaction_id};;
  }

  join: fact_transactions {
    from: fact_transactions
    view_label: "Fact Transactions"
    type:  left_outer
    relationship: one_to_one
    sql_on: ${withdrawals.transaction_id} = ${fact_transactions.transaction_id};;
  }

  join: payment_issues {
    view_label: "Withdrawal Payment Issues"
    relationship: one_to_many
    sql_on: ${payments.payment_id} = ${payment_issues.payment_id};;
  }
}

explore: withdrawal_notifications {
  from: withdrawal_notifications
  join: payments {
    type: left_outer
    relationship: one_to_many
    sql_on: ${withdrawal_notifications.payment_id} = ${payments.payment_id};;
  }
  join: withdrawals {
    from: withdrawals
    type: left_outer
    relationship: one_to_many
    sql_on: ${withdrawals.transaction_id} = ${payments.client_ref};;
  }
}

explore: payments_method_validations {
  join: dim_payments_method {
    type: full_outer
    relationship: one_to_many
    sql_on: ${dim_payments_method.payment_method_uuid} = ${payments_method_validations.payment_method_uuid} ;;
  }
  join: withdrawals {
    from: withdrawals
    type: left_outer
    relationship: one_to_many
    sql_on: ${payments_method_validations.payment_method_uuid} = ${withdrawals.payments_method_uuid};;
  }
  join: withdrawals_payments {
    from: payments
    type: left_outer
    relationship: one_to_many
    sql_on: ${withdrawals.transaction_id} = ${withdrawals_payments.client_ref};;
  }
  join: withdrawal_notifications {
    from: withdrawal_notifications
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawal_notifications.payment_id} = ${withdrawals_payments.payment_id};;
  }
  join: contractor_contracts {
    view_label: "Contracts"
    from: dim_contracts
    type: left_outer
    relationship: many_to_many
    # CONTRACTOR_V1 - public.profile.id
    # EOR_V1 - public.profile.id
    # GP_V1 - employment.employees.id
    # GP_V2 - public.contract.oid
    # HRIS_V1 - public.hris_profiles.id
    # PEO_V1 - public.profile.id
    sql_on: case when ${dim_payments_method.client_type} in ('CONTRACTOR_V1', 'EOR_V1', 'PEO_V1', 'GP_V1') then ${dim_payments_method.client_ref} = ${contractor_contracts.worker_profile_id}::text
                 when ${dim_payments_method.client_type} in ('GP_V2') then ${dim_payments_method.client_ref} = ${contractor_contracts.contract_oid}
                 when ${dim_payments_method.client_type} in ('HRIS_V1') then ${dim_payments_method.client_ref} = ${contractor_contracts.hris_profile_id}::text end;;
  }
}

explore: fact_screenings {
  join: dim_profile {
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_screenings.entity_id} = ${dim_profile.profile_id};;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_screenings.entity_id} = ${client.profile_id} ;;
    sql_where: ${client.profile_type} = 'client' ;;
  }

  join: contractor_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.country} = ${contractor_country.alpha_2} ;;
  }

  join: client_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.country} = ${client_country.alpha_2} ;;
  }
}

explore: fact_poa_verifications {
  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_poa_verifications.profile_id} = ${contractor.profile_id} ;;
  }
  join: card_user {
    from:  dim_card_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_poa_verifications.profile_id} = ${card_user.contractor_id} ;;
  }
  join: poa_documents {
    from: fact_poa_documents
    type: left_outer
    relationship: many_to_many
    sql_on: ${poa_documents.profile_id} = ${fact_poa_verifications.profile_id} ;;
  }
  join: contracts {
    from: dim_contracts
    type: left_outer
    relationship: one_to_many
    sql_on: ${contracts.worker_profile_id} = ${contractor.profile_id} ;;
  }
  join: transactions {
    from: fact_transactions
    type: left_outer
    relationship: one_to_many
    sql_on: ${transactions.profile_id} = ${contractor.profile_id} ;;
  }
  join: card_transactions {
    from: fact_cards
    type: left_outer
    relationship: one_to_many
    sql_on: ${card_transactions.worker_id} = ${contractor.profile_id};;
  }
  join: ops_workbench_tasks {
    from: fact_ops_workbench_tasks
    type: left_outer
    relationship: one_to_many
    sql_on: to_varchar(${fact_poa_verifications.profile_id}) = ${ops_workbench_tasks.source_id}
      and ${ops_workbench_tasks.source_type} = 'POA';;
  }
}

explore: fact_cdd1_screenings {
  label: "CDD1 & CDD2 Screenings"
  join: dim_profile {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_cdd1_screenings.profile_id} = ${dim_profile.profile_id} ;;
  }

  join: dim_organization {
    from:  dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_cdd1_screenings.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: creator {
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_cdd1_screenings.creator_id} = ${creator.profile_id} ;;
  }

  join: rejector {
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_cdd1_screenings.rejected_by_id} = ${rejector.profile_id} ;;
  }

  join: fact_cdd1_checks {
    from: fact_cdd1_checks
    type: left_outer
    sql_on: ${fact_cdd1_checks.screening_id} = ${fact_cdd1_screenings.screening_id} ;;
    relationship: one_to_many
  }

  join: fact_cdd2_screenings {
    from: fact_cdd2_screenings
    type: left_outer
    sql_on: ${fact_cdd1_screenings.profile_id} = ${fact_cdd2_screenings.profile_id} ;;
    relationship: one_to_many
  }

  join: fact_cdd2_checks {
    from: fact_cdd2_checks
    type: left_outer
    sql_on: ${fact_cdd2_checks.screening_id} = ${fact_cdd2_screenings.screening_id} ;;
    relationship: one_to_many
  }
}

explore: fact_cdd2_screenings {
  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_cdd2_screenings.profile_id} = ${client.profile_id} ;;
  }

  join: client_country {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${client.country} = ${client_country.alpha_2} ;;
  }

  join: fact_cdd2_checks {
    from: fact_cdd2_checks
    type: left_outer
    sql_on: ${fact_cdd2_checks.screening_id} = ${fact_cdd2_screenings.screening_id} ;;
    relationship: many_to_one
  }
}

explore: fact_transactions {
  view_label: "» Fact Transactions"

  join: reconciliations {
    from: fact_treasury_reconciliations
    view_label: "Treasury Reconciliations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${fact_transactions.invoice_id} = ${reconciliations.deel_platform_id}  ;;
  }

  join: transactions {
    from: fact_treasury_transactions
    view_label: "Treasury Transactions"
    relationship: one_to_many
    type: left_outer
    sql_on: ${transactions.reconciliation_id} = ${reconciliations.reconciliation_id};;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "Profile"
    relationship: one_to_many
    type: left_outer
    sql_on: ${fact_transactions.profile_id} = ${dim_profile.profile_id};;
  }

  join: fact_profile_events {
    from: fact_profile_events
    view_label: "Profile Events"
    relationship: one_to_many
    type: left_outer
    sql_on: ${fact_transactions.transaction_id} = ${fact_profile_events.transaction_id};;
  }

  join: event_actor_admin_user {
    from: dim_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_profile_events.actor_id} = ${event_actor_admin_user.user_id}
      and ${fact_profile_events.actor_type} = 'AdminAgent' ;;
  }

  join: dim_deel_org_chart_relationships {
    view_label: "Deel Org Chart Relationships"
    from: dim_deel_org_chart_relationships
    type: left_outer
    sql_on: ${event_actor_admin_user.email} = ${dim_deel_org_chart_relationships.child_profile_work_email} ;;
    relationship: many_to_one
    fields: [dim_deel_org_chart_relationships.view_pure_set*]
  }

  join: wallet_transactions {
    view_label: "» Fact Transactions"
    relationship: one_to_one
    sql_on: ${fact_transactions.transaction_id} = ${wallet_transactions.transaction_id} ;;
    fields: [
      wallet_transaction_id,
      wallet_id
    ]
  }
}

explore: payment_methods {
  from: fact_payment_methods
}

explore: profiles {
  from: dim_profile
  join: profile_events {
    from: fact_profile_events
    type: left_outer
    relationship: one_to_many
    sql_on: ${profiles.profile_id} = ${profile_events.profile_id} ;;
  }
  join: event_actor_admin_user {
    from: dim_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${profile_events.actor_id} = ${event_actor_admin_user.user_id}
      and ${profile_events.actor_type} = 'AdminAgent' ;;
  }
  join: event_actor_profile {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${profile_events.actor_id} = ${event_actor_profile.profile_id}
      and ${profile_events.actor_type} = 'Profile' ;;
  }
  join: payment_methods {
    from: fact_payment_methods
    type: left_outer
    relationship: one_to_many
    sql_on: ${profiles.profile_id} = ${payment_methods.profile_id} ;;
  }
  join: organizations {
    from:  dim_organization
    type:  left_outer
    relationship: one_to_one
    sql_on: ${profiles.last_organization_id} = ${organizations.organization_id} ;;
  }
  ## only users which have profiles
  join: users {
    from:  dim_user
    type:  left_outer
    relationship: many_to_one
    sql_on: ${profiles.users_id} = ${users.user_id} ;;
  }

  join: dim_feedbacks {
    view_label: "Feedbacks"
    type: left_outer
    relationship: many_to_one
    sql_on: ${profiles.profile_id} = ${dim_feedbacks.profile_id} ;;
  }
}

explore: fact_pro_rata_payments {}

explore: fact_hofy_equipments {
  case_sensitive: no
  label: "Hofy Equipment"
  view_label: "» Hofy Equipment"

  join: dim_contracts {
    view_label: "Hofy Contracts"
    type: inner
    relationship: many_to_one
    sql_on: ${fact_hofy_equipments.contract_id}=${dim_contracts.contract_id} ;;
  }

  join: dim_team {
    view_label: "Teams"
    type: inner
    relationship: many_to_one
    sql_on: ${dim_contracts.team_id} = ${dim_team.team_id} ;;
  }

  join: organizations {
    from:  dim_organization
    type:  inner
    relationship: many_to_one
    sql_on:  ${dim_team.organization_id}=${organizations.id};;
  }

  join: deel_service_reports {
    view_label: "Service Reports"
    type:  inner
    relationship: one_to_many
    sql_on:  ${deel_service_reports.hofy_equipment_id}=${fact_hofy_equipments.hofy_equipment_id};;
  }

  join: fact_invoices {
    from: dim_child_invoices
    view_label: "Invoices"
    fields: [fact_invoices.conversion_rate]
    type:  left_outer
    relationship: many_to_one
    sql_on:  ${deel_service_reports.invoice_id}=${fact_invoices.invoice_id};;
  }

  join: hris_profiles {
    view_label: "Deel HR HRIS Profiles"
    from:  dim_hris_profiles
    type:  left_outer
    relationship: one_to_one
    fields: [
      is_hris_profile_active
    ]
    sql_on: ${dim_contracts.hris_profile_id} = ${hris_profiles.hris_profile_id} ;;
  }

  join: other_hris_profile_contracts {
    from: dim_contracts
    view_label: "Other HRIS profile contracts"
    type: left_outer
    relationship: one_to_many
    fields: [
      contract_id,
      contract_oid,
      contract_type_group,
      status
    ]
    sql_on: ${hris_profiles.hris_profile_id} = ${other_hris_profile_contracts.hris_profile_id};;
  }
}

explore: travel_insurances {
  view_label: "» Travel Insurance Info"

  join: dim_contracts {
    from: dim_contracts
    view_label: "Travel insurance contracts"
    type: inner
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_id} = ${travel_insurances.contract_id};;
  }

  join: organizations {
    from: dim_organization
    type: inner
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${organizations.id} ;;
  }

  join: hris_profiles {
    view_label: "Deel HR HRIS Profiles"
    from:  dim_hris_profiles
    type:  left_outer
    relationship: one_to_one
    fields: [
      is_hris_profile_active
    ]
    sql_on: ${travel_insurances.hris_profile_id} = ${hris_profiles.hris_profile_id} ;;
  }

  join: other_hris_profile_contracts {
    from: dim_contracts
    view_label: "Other HRIS profile contracts"
    type: left_outer
    relationship: one_to_many
    fields: [
      contract_id,
      contract_oid,
      contract_type_group,
      status
    ]
    sql_on: ${hris_profiles.hris_profile_id} = ${other_hris_profile_contracts.hris_profile_id};;
  }

}


explore: fact_wework_accesses {
  view_label: "» Wework Access"

  join: dim_contracts {
    view_label: "Wework access contracts"
    type: inner
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_id} = ${fact_wework_accesses.contract_id};;
  }

  join: organizations {
    from: dim_organization
    type: inner
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${organizations.id} ;;
  }

  join: hris_profiles {
    view_label: "Deel HR HRIS Profiles"
    from:  dim_hris_profiles
    type:  left_outer
    relationship: one_to_one
    fields: [
      is_hris_profile_active
    ]
    sql_on: ${dim_contracts.hris_profile_id} = ${hris_profiles.hris_profile_id} ;;
  }

  join: other_hris_profile_contracts {
    from: dim_contracts
    view_label: "Other HRIS profile contracts"
    type: left_outer
    relationship: one_to_many
    fields: [
      contract_id,
      contract_oid,
      contract_type_group,
      status
    ]
    sql_on: ${hris_profiles.hris_profile_id} = ${other_hris_profile_contracts.hris_profile_id};;
  }
}

explore: wework_activity {
  label: "WeWork Activity"
  view_label: "» WeWork Activity"
  join: dim_contracts {
    view_label: "Contracts"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${wework_activity.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: organizations {
    from: dim_organization
    type: inner
    relationship: many_to_one
    sql_on: ${dim_contracts.organization_id} = ${organizations.id} ;;
  }

}

explore: travel_insurance_activity {
  view_label: "» Travel Insurance Activity"
  join: dim_contracts {
    view_label: "Contracts"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${travel_insurance_activity.contract_id} = ${dim_contracts.contract_id} ;;
  }
}

explore: provided_equipments {
  view_label: "» Provided Equipments"
  join: organizations {
    from: dim_organization
    type: inner
    relationship: many_to_one
    sql_on: ${provided_equipments.organization_id} = ${organizations.id} ;;
  }
  join: dim_contracts {
    type: inner
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_id} = ${provided_equipments.contract_id};;
  }
}

explore: dim_equities {}

explore: equity_organization_agreements {
  description: "Organization equity agreements and documents relating to equity service"
  view_label: "» Equity Organization agreements"
  join: organizations {
    from:  dim_organization
    view_label: "Organizations"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${equity_organization_agreements.organization_id} = ${organizations.organization_id} ;;
  }
}

explore: scope_of_work {
  view_label: "» Scope of work"
  join: dim_profile {
    view_label: "Profile information"
    type:  left_outer
    fields: [dim_profile.profile_type]
    relationship: many_to_one
    sql_on: ${scope_of_work.profile_id} = ${dim_profile.profile_id} ;;
  }
  join: dim_team {
    view_label: "Team information"
    type:  left_outer
    fields: [dim_team.organization_id, dim_team.owner_id, dim_team.company, dim_team.name]
    relationship: many_to_one
    sql_on: ${scope_of_work.team_id} = ${dim_team.team_id} ;;
  }
}


explore: equipment_activity {
  label: "Equipment Activity"
  view_label: "Equipment Activity"
  join: dim_contracts {
    view_label: "Contracts"
    type:  left_outer
    fields: [contract_type_group, contract_type_main, is_shielded, ic_is_premium_active]
    relationship: many_to_one
    sql_on: ${equipment_activity.any_equipment_contract_id} = ${dim_contracts.contract_id} ;;
  }
}


explore: dpa_activity {
  label: "DPA Activity"
  view_label: "DPA Activity"
  join: dim_contracts {
    view_label: "Contracts"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${dpa_activity.contract_id} = ${dim_contracts.contract_id} ;;
  }
}

explore: fact_ndas {
  label: "NDAs"
  view_label: "NDAs"
  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_id} = ${fact_ndas.contract_id} ;;
  }
  join: dim_team {
    view_label: "Teams"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.team_id} = ${dim_team.team_id} ;;
  }
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${dim_team.organization_id} = ${dim_organization.id};;
  }
}

explore: nda_activity {
  label: "NDA Activity"
  view_label: "NDA Activity"
  join: dim_contracts {
    view_label: "Contracts"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${nda_activity.contract_id} = ${dim_contracts.contract_id} ;;
  }
}



explore: contractor_file_requirements_and_uploads {
  label: "Doc Requests"
  view_label: "Worker Document Requirements"
  join: dim_organization {
    view_label: "Organizations"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${contractor_file_requirements_and_uploads.organization_id} = ${dim_organization.organization_id} ;;
  }
}

##### Displaying all invoices ###### To be refactored later in a new invoices table in DBT

explore: fact_invoices {
  hidden: yes
  view_label: "All Invoices"
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
  }

  join: invoice_attributes {
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.invoice_id} = ${invoice_attributes.invoice_id} ;;
  }

  join: credit_notes {
    from: dim_credit_notes
    view_label: "Credit Notes (Invoices)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_invoices.invoice_id} = ${credit_notes.refund_for} ;;
  }

  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.organization_id} = ${organization.id} ;;
  }

  join: account_owner {
    from: salesforce_users
    type: full_outer
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }

  join: client {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.client_profile_id} = ${client.profile_id} ;;
  }

  join: child_contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.contractor_profile_id} = ${child_contractor.profile_id} ;;
  }

  join: child_contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Child Contractor Country"
    sql_on: ${child_contractor.country} = ${child_contractor_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: automation_rules {
    from: dim_automation_rule
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.automation_rule_id} = ${automation_rules.automation_rule_id} ;;
  }

  join: fact_transactions {
    from: fact_transactions
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_transactions.transaction_id} = ${fact_invoices.transaction_id} ;;
  }

  join: fintech__margin_payin {
    from: fintech__margin_payin
    view_label: "Child Invoice - fintech pay-in"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${fact_invoices.parent_invoice_id} = ${fintech__margin_payin.invoice_id}
              and ${fintech__margin_payin.unique_invoice_filter} = true ;;
    fields: [provider]
  }

  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${saas_fees_details.team_id} ;;
  }

  join: fact_hourly_report {
    view_label: "Hourly Reports"
    type: left_outer
    sql_on: ${fact_invoices.invoice_id} = ${fact_hourly_report.invoice_id} ;;
    relationship: one_to_many
  }

  join: cor_contracts {
    from:  dim_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_hourly_report.shield_source_contract_id} = ${cor_contracts.contract_id} ;;
    fields: [
      cor_contracts.contract_oid,
      cor_contracts.contract_type_main,
      cor_contracts.contract_type_group,
      cor_contracts.state
      ]
  }

  join: deel_service_reports {
    view_label: "Service Reports"
    type: left_outer
    sql_on: ${fact_invoices.invoice_id} = ${deel_service_reports.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_invoices_payment_cycles {
    type: left_outer
    sql_on: ${fact_invoices.invoice_id} = ${fact_invoices_payment_cycles.invoice_id} ;;
    relationship: one_to_many
  }

  join: fact_payment_cycle {
    type: left_outer
    sql_on: ${fact_invoices_payment_cycles.payment_cycle_id} = ${fact_payment_cycle.payment_cycle_id} ;;
    relationship: one_to_many
  }

  join: dim_invoicing_service_invoices {
    view_label: "Invoicing Service Migration"
    type: left_outer
    sql_on: ${fact_invoices.invoice_id} = ${dim_invoicing_service_invoices.invoice_id} ;;
    relationship: one_to_one
  }

  join: sender_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.sender_legal_entity_id} = ${sender_legal_entity_details.legal_entity_id} ;;
  }

  join: recipient_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.recipient_legal_entity_id} = ${recipient_legal_entity_details.legal_entity_id} ;;
  }

  join: legal_entity_country_details {
    from: dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${legal_entity_country_details.alpha_2} ;;
  }

  join: fact_eor_off_cycles {
    view_label: " Fact EOR Off Cycles"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.invoice_id} = ${fact_eor_off_cycles.invoice_id} ;;
  }

  join: fact_payroll_cycles {
    view_label: "Payroll Cycles"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_off_cycles.payroll_event_external_id} = ${fact_payroll_cycles.payroll_event_id} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

}


explore: organization {
  from: dim_organization
  view_label: "» Organization"

  join: organization_onboarding_info {
    from: dim_organization_onboarding_info
    type: left_outer
    sql_on: ${organization_onboarding_info.organization_id} = ${organization.id} ;;
    relationship: one_to_one
  }

  join: contracts {
    from: dim_contracts
    type: full_outer
    relationship: one_to_many
    sql_on: ${organization.id} = ${contracts.organization_id} ;;
  }

  join: contract_profile {
    from: dim_profile
    type: left_outer
    sql_on: ${contracts.worker_profile_id} = ${dim_profile.profile_id};;
    relationship: many_to_one
  }

  join: hris_profiles {
    from: dim_hris_profiles
    type: left_outer
    relationship: many_to_one
    sql_on: ${contracts.hris_profile_id} = ${hris_profiles.hris_profile_id} ;;
  }

  join: fact_admin_tags {
    relationship: one_to_many
    sql_on: ${contracts.worker_profile_id} = ${fact_admin_tags.profile_id} ;;
  }

  join: dim_signup_and_onboarding_contracts {
    type: left_outer
    relationship: one_to_one
    sql_on: ${contracts.contract_oid} = ${dim_signup_and_onboarding_contracts.contract_oid} ;;
  }

  join: dim_signup_and_onboarding_contract_steps {
    type: left_outer
    relationship: one_to_many
    sql_on: ${contracts.contract_oid} = ${dim_signup_and_onboarding_contract_steps.contract_oid} ;;
  }

  join: contract_terminations {
    from: contract_terminations
    type: left_outer
    relationship: one_to_one
    sql_on: ${contracts.contract_id} = ${contract_terminations.contract_id} ;;
  }

  join: dim_legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.id} = ${dim_legal_entity.organization_id} ;;
  }

  join: dim_signup_and_onboarding_entities {
    from: dim_signup_and_onboarding_entities
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_legal_entity.legal_entity_id} = ${dim_signup_and_onboarding_entities.legal_entity_id} ;;
  }

  join: dim_signup_and_onboarding_entity_steps {
    from: dim_signup_and_onboarding_entity_steps
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${dim_signup_and_onboarding_entity_steps.entity_id} ;;
  }

  join: dim_organization_profiles {
    from: dim_organization_profiles
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.id} = ${dim_organization_profiles.organization_id} ;;
  }

  join: organization_profile_information {
    from: dim_profile
    view_label: "Dim Organization Profiles"
    type: left_outer
    relationship: many_to_one
    fields: [
      organization_profile_information.citizen_country,
      organization_profile_information.tax_residence_country,
      organization_profile_information.users_id,
      organization_profile_information.phone_number,
      organization_profile_information.last_login_date
    ]
    sql_on: ${dim_organization_profiles.profile_id} = ${organization_profile_information.profile_id} ;;
  }

  join: dim_team_profiles {
    from: dim_team_profiles
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.id} = ${dim_team_profiles.organization_id} ;;
  }

  join: fact_payroll_cycles {
    from: fact_payroll_cycles
    view_label: "GP Payroll Cycles"
    type: left_outer
    relationship: one_to_many
    sql_on:${dim_legal_entity.legal_entity_id} = ${fact_payroll_cycles.payroll_legal_entity_id} ;;
    sql_where: ${fact_payroll_cycles.experience_type} = 'GP' ;;
  }

  join: dim_signup_and_onboarding_organization_steps {
    from: dim_signup_and_onboarding_organization_steps
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${dim_signup_and_onboarding_organization_steps.organization_id};;
  }

  join: dim_signup_and_onboarding_organizations {
    from: dim_signup_and_onboarding_organizations
    type: left_outer
    sql_on: ${organization.organization_id} = ${dim_signup_and_onboarding_organizations.organization_id} ;;
    relationship: one_to_one
  }

  join: fact_organization_post_onboarding {
    from: fact_organization_post_onboarding
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_signup_and_onboarding_organizations.organization_id} = ${fact_organization_post_onboarding.organization_id} ;;
  }

  join: first_contract_type_per_organization {
    from: first_contract_type_per_organization
    type: left_outer
    sql_on: ${organization.organization_id} = ${first_contract_type_per_organization.organization_id} ;;
    relationship: one_to_one
  }

  join: first_contract_type_per_country {
    from: first_contract_type_per_country
    type: left_outer
    sql_on: ${organization.organization_id} = ${first_contract_type_per_country.organization_id} ;;
    relationship: one_to_many
  }

  join: worker_document_requirements {
    type: full_outer
    sql_on: ${organization.organization_id} = ${worker_document_requirements.organization_id} ;;
    relationship: one_to_many
  }

  join: dim_worker_document_requirements_breakdown {
    type: left_outer
    sql_on: ${worker_document_requirements.worker_document_requirement_id} = ${dim_worker_document_requirements_breakdown.worker_document_requirement_id} ;;
    relationship: one_to_many
  }

  join: dim_custom_termination_reasons {
    type: left_outer
    sql_on: ${organization.organization_id} = ${dim_custom_termination_reasons.organization_id} ;;
    relationship: one_to_many
  }

  join: dim_public_files {
    type: full_outer
    sql_on: ${organization.organization_id} = ${dim_public_files.organization_id} ;;
    relationship: one_to_many
  }

  join: dim_custom_widgets {
    type: left_outer
    sql_on: ${organization.organization_id} = ${dim_custom_widgets.organization_id} ;;
    relationship: one_to_many
  }

  join: fact_custom_widgets {
    type: left_outer
    sql_on: ${dim_custom_widgets.custom_widget_id} = ${fact_custom_widgets.custom_widget_id} ;;
    relationship: one_to_many
  }

  join: fact_secure_vault_files_tags {
    view_label: "DOC File Tags"
    type:  left_outer
    sql_on: ${dim_public_files.file_id} = ${fact_secure_vault_files_tags.file_id} ;;
    relationship: one_to_many
  }

  join: uploader_profile {
    from:  dim_profile
    view_label: "File Upload Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_public_files.uploader_id} = ${uploader_profile.profile_id} ;;
  }

  join: fact_gp_employments_activity {
    type: left_outer
    sql_on: ${dim_public_files.organization_id} = ${fact_gp_employments_activity.payroll_organization_id} ;;
    relationship: one_to_many
  }

  join: rpt_organization_document_summary {
    type: left_outer
    sql_on: ${organization.organization_id} = ${rpt_organization_document_summary.organization_id};;
    relationship: one_to_one
  }

  join: fact_legal_entity_document_requests {
    type: left_outer
    sql_on: ${dim_legal_entity.legal_entity_id} = ${fact_legal_entity_document_requests.legal_entity_id};;
    relationship: one_to_many
  }

  join: dim_organization_document_status {
    type: left_outer
    sql_on: ${dim_organization_document_status.legal_entity_id} = ${fact_legal_entity_document_requests.legal_entity_id}
    and ${dim_organization_document_status.legal_entity_document_requirements_id} = ${fact_legal_entity_document_requests.legal_entity_document_requirement_id};;
    relationship: many_to_many
  }

  join: dim_deel_org_chart_relationships {
    view_label: "Account Owner - Direct Manager"
    type: left_outer
    relationship: many_to_many
    sql_on:  ${dim_deel_org_chart_relationships.child_profile_work_email} = ${organization.account_owner_email} ;;
    fields: [parent_profile_work_email, child_profile_work_email]
  }

  join: dim_profile {
    type: full_outer
    sql_on: ${organization.organization_id} = ${dim_profile.last_organization_id};;
    relationship: one_to_many
  }

  join: dim_products_of_interests {
    type: left_outer
    sql_on: ${organization.organization_id} = ${dim_products_of_interests.organization_id};;
    relationship: one_to_many
  }

  join: dim_notifications {
    type: full_outer
    sql_on: ${dim_profile.profile_id} = ${dim_notifications.profile_id};;
    relationship: one_to_many
  }

  join: dim_email_notification_settings {
    type: left_outer
    sql_on: ${dim_profile.profile_id} = ${dim_email_notification_settings.profile_id};;
    relationship: one_to_many
  }

  join: rpt_product_adoption_date {
    type: left_outer
    sql_on: ${organization.organization_id} = ${rpt_product_adoption_date.organization_id};;
    relationship: one_to_many
  }

  join: hris_profile_demographics {
    from: dim_hris_profile_demographics
    view_label: "HRIS Profile Demographics"
    type: left_outer
    relationship: one_to_many
    sql_on: ${hris_profile_demographics.organization_id} = ${organization.organization_id} ;;
  }

  join: salesforce_accounts {
    from: salesforce_accounts
    fields: []
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_accounts.organization_id} = ${organization.organization_id} ;;
  }

  join: account_peo_onboarding_manager {
    from: salesforce_users
    fields: [name]
    view_label: "PEO Onboarding Manager"
    relationship: many_to_one
    sql_on: ${salesforce_accounts.peo_obm_id} = ${account_peo_onboarding_manager.user_id} ;;
  }

  join: peo_pricing {
    from: peo_pricing
    view_label: "PEO Pricing Fees"
    type: left_outer
    relationship: one_to_one
    sql_on: ${organization.organization_id} = ${peo_pricing.organization_id} ;;
  }

  join: credit_control_organization_documents {
    from: credit_control_organization_documents
    view_label: "Credit Control Documents"
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${credit_control_organization_documents.organization_id} ;;
  }

  join: client_wallets {
    view_label: "Client Wallets"
    type: left_outer
    relationship: many_to_many
    sql_on: ${contracts.client_legal_entity_id} = ${client_wallets.legal_entity_id} ;;
  }

  join: dim_client_method {
    view_label: "Client Methods"
    type: left_outer
    relationship: one_to_many
    sql_on: ${organization.organization_id} = ${dim_client_method.organization_id} ;;
  }

  join: dim_partner_settings {
    view_label: "Deel Talent Settings"
    type: left_outer
    relationship: one_to_one
    sql_on: ${organization.organization_id} = ${dim_partner_settings.organization_id} ;;
  }

  join: dim_account_enriched {
    view_label: "Enriched: Account"
    relationship: one_to_one
    sql_on: ${organization.account_id} = ${dim_account_enriched.account_id} ;;
  }
}

explore: share_authorizations {}

explore: dim_looker_users {}

explore: fact_dbt_model_executions {
  hidden: yes
  join: dbt_monitoring_alerts {
    relationship: many_to_one
    sql_on: ${fact_dbt_model_executions.model} = ${dbt_monitoring_alerts.model} and ${dbt_monitoring_alerts.is_anomaly} = True;;
  }
}

explore: dim_user {
  label: "Deel Users"

  join: fact_user_devices {
    from:  fact_user_devices
    type:  left_outer
    relationship: many_to_many
    sql_on: ${fact_user_devices.user_id} = ${dim_user.user_id} ;;
  }

  join: fact_admin_role_requests {
    from:  fact_admin_role_requests
    view_label: "Admin Role Requests"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${fact_admin_role_requests.user_id} = ${dim_user.user_id} ;;
  }

  join: fact_admin_role_approvals {
    from:  fact_admin_role_approvals
    view_label: "Admin Role Approvals"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${fact_admin_role_approvals.admin_role_request_id} = ${fact_admin_role_requests.admin_role_request_id} ;;
  }

}


explore: client_balance_transactions {
  view_label: "» Client Balance Transactions"
  join: withdrawals {
    type: left_outer
    relationship: one_to_one
    sql_on: ${client_balance_transactions.item_id} = ${withdrawals.withdrawal_id} ;;
  }
  join: fact_invoices {
    type:  left_outer
    relationship: one_to_one
    sql_on: ${client_balance_transactions.item_id} = ${fact_invoices.invoice_id} ;;
  }
  join: payments {
    type: left_outer
    relationship: one_to_many
    sql_on: ${withdrawals.transaction_id} = ${payments.client_ref};;
  }
  join: withdrawal_notifications {
    from: withdrawal_notifications
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawal_notifications.payment_id} = ${payments.payment_id};;
  }
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
  }
}

explore: document_templates {
  view_label: "Doc Templates"
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: one_to_one
    sql_on: ${document_templates.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: auto_billing_configurations {
  label: "Auto Billing Configurations"
  view_label: "» Auto Billing Configurations"
  description: "Organization can have several configurations per include_contract_types and include_legal_entities. Measures from dim_organization will be duplicated for organizations with multiple configurations."
  join: organization {
    view_label: "Organization"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${auto_billing_configurations.organization_id} = ${organization.id} ;;
  }
  join: fact_admin_tags {
    view_label: "Organization Admin Tags"
    from: fact_admin_tags
    type: left_outer
    relationship: one_to_many
    sql_on: ${auto_billing_configurations.organization_id} = ${fact_admin_tags.organization_id} ;;
  }
  join: recipient_legal_entity {
    view_label: "Recipient Legal Entity"
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${auto_billing_configurations.recipient_legal_entity_id} = ${recipient_legal_entity.legal_entity_id} ;;
  }
  join: dim_child_invoices {
    view_label: "Paygroup Child Invoices"
    from: dim_child_invoices
    type: left_outer
    relationship: many_to_many
    sql_on: ${auto_billing_configurations.recipient_legal_entity_id} = ${dim_child_invoices.recipient_legal_entity_id} and  ${dim_child_invoices.type} = 'PAYGROUP' ;;
  }
  join: sender_legal_entity {
    view_label: "Sender Legal Entity"
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_child_invoices.sender_legal_entity_id} = ${sender_legal_entity.legal_entity_id} ;;
  }
}

explore: prepaid_billing_client_contracts {
  fields: [ALL_FIELDS*]

  label: "Prepaid Billing Client Contracts"
  view_label: "» 1.0 Prepaid Billing Client Contracts"
  join: organization {
    view_label: "2.0 Organization"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${prepaid_billing_client_contracts.organization_id} = ${organization.id} ;;
  }
  join: account_owner {
    view_label: "2.1 Account Owner"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${organization.owner_id} = ${account_owner.user_id} ;;
  }
  join: salesforce_opportunities {
    view_label: "3.0 Salesforce Opportunities"
    from: salesforce_opportunities
    relationship: one_to_one
    type: left_outer
    sql_on: ${prepaid_billing_client_contracts.sync_reference} = ${salesforce_opportunities.opportunity_id}  ;;
  }
  join: opportunity_owner {
    view_label: "3.1 Opportunity Owner"
    from: salesforce_users
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }
  join: prepaid_billing_periods {
    view_label: "4.0 Prepaid Billing Period"
    relationship: one_to_many
    type: left_outer
    sql_on: ${prepaid_billing_client_contracts.prepaid_billing_client_contract_id} = ${prepaid_billing_periods.prepaid_billing_client_contract_id} ;;
  }
  join: fact_invoices {
    from: dim_child_invoices
    view_label: "5.0 Invoices"
    relationship: one_to_one
    type: left_outer
    sql_on: ${prepaid_billing_periods.invoice_id} = ${fact_invoices.invoice_id} ;;
  }

}

explore: fact_paygroup_invoices {
  label: "Paygroup Invoices"
  view_label: "» Paygroup Invoices"
  join: dim_credit_notes {
    from: dim_credit_notes
    view_label: "Credit Notes"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_paygroup_invoices.invoice_id} = ${dim_credit_notes.refund_for} ;;
  }
}

explore: dim_shareholders {
}

explore: ba_benefit_enrollment_history {
  label: "Benefits history"
  view_label: "» Benefits history"
  join: dim_contracts {
    from: dim_contracts
    view_label: "Contracts"
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${ba_benefit_enrollment_history.contract_id} and ${dim_contracts.activated_at_month} <= ${ba_benefit_enrollment_history.observed_month} and (${dim_contracts.deactivated_at_month} >= ${ba_benefit_enrollment_history.observed_month} or ${dim_contracts.deactivated_at_month} is null);;
    relationship: many_to_one
  }
  join: dim_eor_contracts {
    from: dim_eor_contracts
    view_label: "EOR Contracts"
    type: left_outer
    sql_on: ${dim_contracts.contract_id} = ${dim_eor_contracts.contract_id} ;;
    relationship: many_to_one
  }
  fields: [ALL_FIELDS*, -dim_contracts.all_measures*, -dim_eor_contracts.all_measures*]
}

explore: contract_requirements {
  label: "Contract Requirements"
  view_label: "» Contract Requirements"
}

explore: hris_and_gp_contract_amendments {
  view_label: "» HRIS and GP Contract Amendments"
}


explore: client_wallets {
  view_label: "≈ Client Wallets"

  join: dim_legal_entity {
    view_label: "Legal Entity"
    sql_on: ${dim_legal_entity.legal_entity_id} = ${client_wallets.legal_entity_id};;
    relationship: one_to_one
  }

  join: fact_invoices {
    from: dim_child_invoices
    view_label: "Client Paid Invoices"
    sql_on: ${client_wallets.legal_entity_id} = ${fact_invoices.recipient_legal_entity_id}
      and ${fact_invoices.status} in ('paid', 'processing');;
    fields: [
      fact_invoices.invoice_id,
      fact_invoices.paid_date,
      fact_invoices.paid_week,
      fact_invoices.paid_month,
      fact_invoices.money_received_date,
      fact_invoices.money_received_week,
      fact_invoices.money_received_month,
      fact_invoices.amount_usd,
      fact_invoices.payment_method,
      fact_invoices.beneficiary_details,
      fact_invoices.recipient_legal_entity_id,
      fact_invoices.type
    ]
    relationship: one_to_many
  }

  join: invoice_attributes {
    view_label: "Client Paid Invoices"
    from: dim_invoice_attributes
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.invoice_id} = ${invoice_attributes.invoice_id} ;;
    fields: [
      is_alviere_transaction
    ]
  }

  join: fact_payment_methods {
    view_label: "Alviere ACH Payment Methods"
    sql_on: ${dim_legal_entity.organization_id} = ${fact_payment_methods.organization_id}
      and ${fact_payment_methods.payment_method} in ('alviere_ach', 'stripe_ach') and ${fact_payment_methods.is_active};;
    fields: [
      fact_payment_methods.verification_status,
      fact_payment_methods.payment_method,
      fact_payment_methods.is_active
    ]
    relationship: many_to_many
  }

  join: dim_organization {
    view_label: "Organization"
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id};;
    fields: [
      dim_organization.created_at_date,
      dim_organization.organization_id,
      dim_organization.company_name,
      dim_organization.csm,
      dim_organization.csm_email,
      dim_organization.count_ic_contracts_active,
      dim_organization.new_organization_or_invoice_paid,
      dim_organization.last_payment_date]
    relationship: many_to_one
  }

  join: dim_contracts {
    view_label: "Active Contracts"
    sql_on: ${client_wallets.legal_entity_id} = ${dim_contracts.client_legal_entity_id}
      and ${dim_contracts.is_active_now};;
    fields: [
      dim_contracts.worker_profile_id,
      dim_contracts.count,
      dim_contracts.worker_email,
      dim_contracts.worker_kyc,
      dim_contracts.client_legal_entity_id,
      dim_contracts.organization_id,
      dim_contracts.contract_id,
      dim_contracts.is_active_now,
      dim_contracts.last_payment_at_date,
      dim_contracts.contract_type_main,
      dim_contracts.is_usp_embedded_contract]
    relationship: one_to_many
  }

  join: contractor_wallets {
    from: wallets
    view_label: "Contractor Wallets"
    sql_on: ${contractor_wallets.profile_id} = ${dim_contracts.worker_profile_id} ;;
    relationship: one_to_many
  }

  join: dim_profile {
    sql_on: ${dim_contracts.worker_profile_id} = ${dim_profile.profile_id} ;;
    fields: [
      dim_profile.company_type,
      dim_profile.country,
      dim_profile.tax_residence_country,
      dim_profile.invoicing_country,
      dim_profile.count_distinct,
      dim_profile.email]
    relationship: one_to_one
  }
}

explore: dim_wallets {
  label: "Wallets | New Schema"
  view_label: "» Wallets"

  join: dim_wallets_provider_accounts {
    view_label: "Provider Data"
    sql_on: ${dim_wallets.wallet_id} = ${dim_wallets_provider_accounts.wallet_id} ;;
    relationship: one_to_one
  }

  join: dim_wallets_accounts {
    view_label: "Accounts Data"
    sql_on: ${dim_wallets.account_id} = ${dim_wallets_accounts.wallet_account_id} ;;
    relationship: one_to_one
  }

  join: dim_legal_entity {
    view_label: "Legal Entity Data"
    sql_on: ${dim_wallets_accounts.external_id} = ${dim_legal_entity.legal_entity_id} ;;
    relationship: one_to_one
  }

  join: wallet_transactions {
    view_label: "Wallets Transactions"
    sql_on: ${dim_wallets.wallet_id} = ${wallet_transactions.wallet_id} ;;
    relationship: one_to_many
  }

}

explore: contractor_wallets {
  from: wallets
  view_label: "» Contractor Wallets"

  join: dim_contracts {
    sql_on: ${contractor_wallets.profile_id} = ${dim_contracts.worker_profile_id}
      and ${dim_contracts.contract_type_main} = 'ic' and ${dim_contracts.is_active_now};;
    fields: [
      dim_contracts.client_legal_entity_id,
      dim_contracts.contract_id,
      dim_contracts.is_active_now,
      dim_contracts.last_payment_at_date
    ]
    relationship: one_to_many
  }

  join: dim_profile {
    sql_on: ${contractor_wallets.profile_id} = ${dim_profile.profile_id} ;;
    fields: [
      dim_profile.company_type,
      dim_profile.country,
      dim_profile.tax_residence_country,
      dim_profile.invoicing_country,
      dim_profile.email,
      dim_profile.is_auto_withdraw_enabled]
    relationship: one_to_one
  }

  join: client_wallets {
    sql_on: ${dim_contracts.client_legal_entity_id} = ${client_wallets.legal_entity_id} ;;
    relationship: many_to_one
  }

  join: dim_legal_entity {
    view_label: "Legal Entity"
    sql_on: ${dim_legal_entity.legal_entity_id} = ${client_wallets.legal_entity_id};;
    fields: [
      dim_legal_entity.created_at_date,
      dim_legal_entity.country_code,
      dim_legal_entity.legal_entity_name,
      dim_legal_entity.organization_id]
    relationship: one_to_one
  }

  join: fact_payment_methods {
    view_label: "Payment Methods"
    sql_on: ${dim_legal_entity.organization_id} = ${fact_payment_methods.organization_id}
      and ${fact_payment_methods.payment_method} = 'alviere_ach' and ${fact_payment_methods.is_active} ;;
    fields: [
      fact_payment_methods.verification_status,
      fact_payment_methods.payment_method,
      fact_payment_methods.is_active
    ]
    relationship: many_to_many
  }

  join: dim_organization {
    view_label: "Organization"
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id};;
    fields: [
      dim_organization.created_at_date,
      dim_organization.organization_id,
      dim_organization.company_name,
      dim_organization.csm,
      dim_organization.csm_email]
    relationship: many_to_one
  }

  join: wallet_transactions {
    view_label: "Contractor Wallet Transactions"
    sql_on: ${contractor_wallets.wallet_id} = ${wallet_transactions.wallet_id} ;;
    relationship: one_to_many
  }

  join: contractor_balances {
    sql_on: ${contractor_balances.profile_id} = ${contractor_wallets.profile_id}
        and ${contractor_balances.is_current_balance};;
    fields: [
      contractor_balances.admin_link_to_profile,
      contractor_balances.current_balance_usd
    ]
    relationship: one_to_one
  }

  join: dim_payments_method {
    sql_on: ${dim_payments_method.profile_id} = ${contractor_wallets.profile_id}
        and ${dim_payments_method.funds_distribution} > 0
        and ${dim_payments_method.status} = 'APPROVED'
        and ${dim_payments_method.archived_date} is null;;
    fields: [
      dim_payments_method.provider,
      dim_payments_method.funds_distribution
    ]
    relationship: one_to_many
  }
}

access_grant: can_view_github_data {
  user_attribute: email
  allowed_values: [
    "nick@deel.com",
    "vishnu@deel.com",
    "namit@deel.com",
    "adam.perks@deel.com",
    "rainier.sarabia@deel.com",
    "doug@deel.com",
    "otavio.bonder@deel.com",
    "stefan@deel.com",
    "corneliu.firan@deel.com",
    "herman.havrysh@deel.com",
    "david.sanchez@deel.com",
    "mikita.manichau@deel.com",
    "mauricio@deel.com",
    "juan.techera@deel.com",
    "rene.pedersen@deel.com",
    "alexis.gruet@deel.com",
    "sankar.mahadevan@deel.com",
    "yaron@deel.com",
    "yoed.fried@deel.com",
    "aviv@deel.com",
    "slava.biriuk@deel.com",
    "aaron.goldsmid@deel.com",
    "ben.cohen@deel.com",
    "javier.gamboa@deel.com",
    "simon.chami@deel.com",
    "albert.didi@deel.com",
    "eli.eyal@deel.com",
    "kyle@deel.com",
    "mor.lerh@deel.com",
    "yohai.uzan@deel.com",
    "xi.wang@deel.com",
    "juan.domingos@deel.com"
  ]
}

explore: fact_github_pull_requests {
  required_access_grants: [can_view_github_data]
  view_label: "» Pull Requests"
  label: "Github"
  join: authors_contributions {
    sql: LEFT JOIN LATERAL FLATTEN(input => fact_github_pull_requests.authors_contributions) AS authors_contributions ;;
    relationship: one_to_many
  }

  join: dim_github_user {
    view_label: "PR Author - Users"
    sql_on: ${fact_github_pull_requests.pr_author_id} = ${dim_github_user.user_id} ;;
    relationship: one_to_one
  }

  join: commit_users {
    from: dim_github_user
    view_label: "Commit Author - Users"
    type: left_outer
    sql_on: ${authors_contributions.author_user_id} = ${dim_github_user.user_id} ;;
    relationship: many_to_one
  }

  join: dim_github_repository {
    sql_on: ${fact_github_pull_requests.repository_id} = ${dim_github_repository.repository_id} ;;
    relationship: many_to_one
  }

  join: fact_jira_issues {
    view_label: "JIRA Issues Details"
    type: left_outer
    sql_on: ${fact_github_pull_requests.jira_issue_key} = ${fact_jira_issues.issue_key} ;;
    relationship: many_to_one
  }

  join: jira_slas {
    from: fact_jira_slas
    type: left_outer
    sql_on: ${fact_jira_issues.issue_id} = ${jira_slas.issue_id} ;;
    relationship: one_to_many
  }


}

explore: fact_cursor_daily_usage {
  required_access_grants: [can_view_github_data]
  view_label: "» Cursor Daily Usage"
  label: "Cursor Usage"

  join: dim_github_user {
    view_label: "Git Users"
    sql_on: ${fact_cursor_daily_usage.user_email} = ${dim_github_user.user_email} ;;
    relationship: many_to_one
  }
}

explore: fact_github_copilot_daily_usage {
  required_access_grants: [can_view_github_data]
  view_label: "» GitHub Copilot Daily Usage"
  label: "GitHub Copilot Usage"
}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}


named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}

named_value_format: million_thousand_value_format {
  value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
}

named_value_format: negative_million_thousand_value_format {
  value_format: "[<=1000000]0.00,,\"M\";[<=1000]0,\"K\";0"
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
