connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/fintech/payments/*/*.view.lkml"
include: "/looker/views/core/invoices/*/*.view.lkml"
include: "/looker/views/fintech/payments/*/*/*.view.lkml"
include: "/looker/views/fintech/finance/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/invoices/*/*fact_pricing_applied.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/*/*dim_user.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoice_line_item.view.lkml"
include: "/looker/views/core/*/*fact_work_statements.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"
include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/salesforce_users.view.lkml"
include: "/looker/views/payroll/payroll/*/adjustments_attachments.view.lkml"
include: "/looker/views/payroll/payroll/*/adjustments_ocr_results.view.lkml"
include: "/looker/views/contracts/eor/payroll/*/eor_adjustment_requests.view.lkml"


################
#---EXPLORES---#
################

explore: dim_profile {
  label: "Deel Advance"
  view_label: "» Contractors"
  sql_always_where: ${dim_profile.profile_type} = 'contractor' and ${is_employee} = false ;;
  join: dim_advance_user {
    view_label: "Advance User"
    from: dim_advance_user
    relationship: one_to_one
    sql_on: ${dim_profile.profile_id} = ${dim_advance_user.contractor_id} ;;
  }
  join: fact_advances {
    view_label: "Advances"
    from: fact_advances
    relationship: one_to_many
    sql_on: ${dim_advance_user.contractor_id} = ${fact_advances.contractor_id} ;;
  }
  join: dim_contracts {
    view_label: "Contracts"
    from: dim_contracts
    relationship: many_to_one
    sql_on: ${fact_advances.contract_id} = ${dim_contracts.contract_id} ;;
  }
  join: clients {
    view_label: "Clients"
    from: dim_profile
    relationship: many_to_one
    sql_on: ${dim_contracts.client_profile_id} = ${clients.profile_id} ;;
  }
  join: dim_organization {
    view_label: "Organizations"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.id} = ${dim_contracts.organization_id} ;;
  }
  join: fact_work_statements {
    view_label: "Work Statements"
    from: fact_work_statements
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_advances.contract_id} = ${fact_work_statements.contract_id}
     and ${fact_advances.created_date} between ${fact_work_statements.effective_date} and ${fact_work_statements.next_or_current_effective_date};;
  }
}

explore: fact_cards {
  label: "Deel Cards"
  view_label: "» Card Transactions"

  join: cards {
    from: dim_cards
    view_label: "Card Details"
    type:  full_outer
    relationship: many_to_one
    sql_on: ${fact_cards.card_id} = ${cards.id} ;;
  }

  join: dim_card_user {
    view_label: "Card User"
    type:  full_outer
    relationship: many_to_one
    sql_on: ${dim_card_user.card_user_id} = ${cards.card_user_id} ;;
    fields: [
      has_accepted_tnc,
      tnc_accepted_at_time,
      tnc_accepted_at_date,
      tnc_accepted_at_week,
      tnc_accepted_at_month,
      tnc_accepted_at_year,
      created_date,
      created_raw,
      created_time,
      created_month,
      created_week,
      created_year,
      compliance_status,
      is_verified,
      admin_user_link
    ]
  }

  join: contractor {
    from: dim_profile
    view_label: "Card User"
    relationship: many_to_one
    sql_on: ${dim_card_user.contractor_id} = ${contractor.profile_id} ;;
    fields: [
      contractor.is_active_card_user,
      contractor.citizen_country,
      contractor.earned_wage_access_status,
      contractor.email,
      contractor.has_logged_in,
      contractor.is_auto_withdraw_enabled,
      contractor.is_eligible_for_advance,
      contractor.is_employee,
      contractor.is_deel_card_user,
      contractor.kyc,
      contractor.age_brackets,
      contractor.birth_date,
      contractor.citizen_country,
      contractor.country,
      contractor.name,
      contractor.first_name,
      contractor.gender,
      contractor.last_name,
      contractor.residential_country,
      profile_id,
      users_id,
      contractor.profile_type,
      contractor.tax_residence_country,
      contractor.count
    ]
  }

  join: fact_cards_rfis {
    view_label: "Card RFIs"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${dim_card_user.card_user_id} = ${fact_cards_rfis.card_user_id} ;;
  }

  join: card_user_delivery_address {
    from: dim_card_addresses
    type:  full_outer
    relationship: many_to_one
    sql_on: ${card_user_delivery_address.address_id} = ${dim_card_user.delivery_address_id} ;;
  }

  join: card_delivery_address {
    from: dim_card_addresses
    type:  full_outer
    relationship: many_to_one
    sql_on: ${card_delivery_address.address_id} = ${cards.delivery_address_id} ;;
  }

  join: dim_contracts {
    type: left_outer
    view_label: "Card User Contract"
    relationship: many_to_one
    sql_on:${contractor.profile_id} = ${dim_contracts.worker_profile_id}
      AND ${dim_contracts.is_latest_contract_for_worker} = true;;
  }

  join: team {
    from: dim_team
    view_label: "Card User Team"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.team_id} = ${team.team_id} ;;
  }

  join: organization {
    from: dim_organization
    view_label: "Card User Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }

}

explore: fact_cards_balances {
  join: contractor {
    from: dim_profile
    type:  full_outer
    relationship: many_to_one
    sql_on: ${fact_cards_balances.contractor_id} = ${contractor.profile_id} ;;
  }
}

explore: monthly_cards_costs {
  join: contractor {
    from: dim_profile
    type:  full_outer
    relationship: many_to_one
    sql_on: ${monthly_cards_costs.contractor_id} = ${contractor.profile_id} ;;
  }
}

explore: payment_transactions {
  view_label: "» Payment Transactions"
  from: fact_payment_transactions
  join: admin_payments_transaction_info {
    from: fact_admin_payment_transaction_info
    view_label: "1. Admin Payment Transactions Info"
    type: left_outer
    relationship: one_to_one
    sql_on: ${payment_transactions.payment_transaction_id} = ${admin_payments_transaction_info.payments_transaction_id} ;;
  }
  join: invoice_payments_transactions {
    from: fact_invoice_payments_transactions
    view_label: "3. Invoice Payment Transactions Map"
    type: left_outer
    relationship: one_to_many
    sql_on: ${invoice_payments_transactions.payments_transaction_id} = ${payment_transactions.payment_transaction_id} ;;
  }
  join: invoices {
    from: dim_payment_statements
    view_label: "4. Invoices"
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoice_payments_transactions.invoice_id} = ${invoices.invoice_id} ;;
  }
  join: team {
    from: dim_team
    type: left_outer
    view_label: "7. Team"
    relationship: many_to_one
    sql_on: ${team.team_id} = ${invoices.team_id} ;;
  }
  join: automation_approval_results {
    from: automation_approval_results
    view_label: "6. Automation Approval Results"
    type: left_outer
    relationship: many_to_many
    sql_on: ${invoice_payments_transactions.invoice_id} = ${automation_approval_results.resource_id} ;;
  }
  join: dim_organization {
    from: dim_organization
    view_label: "8. Payment Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${admin_payments_transaction_info.organization_id} = ${dim_organization.organization_id} ;;
  }
  join: dim_legal_entity {
    from: dim_legal_entity
    view_label: "9. Invoice Recipient Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoices.recipient_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
  join: fact_payments_transaction_allocations {
    from: fact_payments_transaction_allocations
    view_label: "2. Payments Transaction Allocations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${payment_transactions.payment_transaction_id} = ${fact_payments_transaction_allocations.payments_transaction_id};;
  }
  join: payment_notes {
    view_label: "5. Payment Notes"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_legal_entity.legal_entity_id} = ${payment_notes.entity_id} where ${dim_legal_entity.entity_type} = ‘PaymentsTransaction’;;
  }
}

explore: unreconciled_transactions_breakdown_changes {
    from: unreconciled_transactions_breakdown_changes
    view_label: "» Unreconciled Transactions Breakdown Changes"
    join: dim_organization {
        from: dim_organization
        view_label: "1. Organization"
        type: left_outer
        relationship: many_to_one
        sql_on: ${unreconciled_transactions_breakdown_changes.organization_id} = ${dim_organization.id} ;;
    }
}

explore: withdrawal_notifications {
  from: withdrawal_notifications
}

explore: payment_classifier_automation_rate {}

explore: deel_card_deliveries {}

explore: deel_card_replacement_cards {}

explore: invoices {
  from: dim_child_invoices
  label: "Invoice Immutability Violations"
  join: invoice_event_log {
    from: invoice_event_log
    type: left_outer
    relationship: one_to_many
    sql_on: ${invoices.invoice_id} = ${invoice_event_log.invoice_id} ;;
  }
  join: dim_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoices.contract_id} = ${dim_contracts.contract_id} ;;
  }
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${invoices.team_id} = ${team.team_id} ;;
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.organization_id} = ${organization.id} ;;
  }
}

explore: invoices_sanity_checks {
  from: fact_invoice_sanity_checks
  description: "This model save results from the sanity check comparing data between Backend DB and Invoicing DB."
}

explore: fact_pricing_applied {
  from: fact_pricing_applied
  view_label: "» Pricing"
  label: "Pricing"
  join: dim_user {
    from:  dim_user
    view_label: "Creator User Data"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_pricing_applied.creator_id} = ${dim_user.user_id} ;;
    fields: [dim_user.email]
  }
  join: dim_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_pricing_applied.organization_id} = ${dim_organization.id} ;;
  }
  join: dim_legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_pricing_applied.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}

explore: unified_adjustments {
  from: unified_adjustments
  label: "Unified Adjustments"
  view_label: "» Unified Adjustments"
  join: dim_contracts {
    from: dim_contracts
    view_label: "Contracts"
    relationship: many_to_one
    sql_on: ${unified_adjustments.contract_oid} =  ${dim_contracts.contract_oid};;
  }
  join: dim_organization {
    from: dim_organization
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${unified_adjustments.organization_id} = ${dim_organization.id} ;;
  }
  join: dim_profile_reviewer {
    from: dim_profile
    view_label: "Reviewer Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${unified_adjustments.reviewer_profile_id} = ${dim_profile_reviewer.profile_id} ;;
  }
  join: dim_profile_adjuster {
    from: dim_profile
    view_label: "Adjuster Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${unified_adjustments.adjuster_profile_id} = ${dim_profile_adjuster.profile_id} ;;
  }
  join: adjustments_compliance_issues {
    from: adjustments_compliance_issues
    view_label: "Compliance Issues"
    type: left_outer
    relationship: one_to_many
    sql_on: ${unified_adjustments.adjustments_id} = ${adjustments_compliance_issues.adjustment_id} ;;
  }
  join: adjustments_ai_verify_adjustment_histories {
    from: adjustments_ai_verify_adjustment_histories
    view_label: "AI Verification Log"
    type: left_outer
    relationship: one_to_many
    sql_on: ${unified_adjustments.adjustments_id} = ${adjustments_ai_verify_adjustment_histories.adjustment_id} ;;
  }
  join: dim_eor_contracts {
    from: dim_eor_contracts
    view_label: "EOR Contracts Details"
    type: left_outer
    relationship: many_to_one
    sql_on: ${unified_adjustments.contract_oid} = ${dim_eor_contracts.contract_oid} ;;
  }
  join: adjustments_attachments {
    from: adjustments_attachments
    view_label: "Adjustment Attachments"
    type: left_outer
    relationship: one_to_many
    sql_on: ${unified_adjustments.adjustments_id} = ${adjustments_attachments.adjustment_id};;
  }
  join: adjustments_ocr_results {
    from: adjustments_ocr_results
    view_label: "OCR Results"
    type: left_outer
    relationship: one_to_many
    sql_on: ${adjustments_attachments.attachment_id} = ${adjustments_ocr_results.attachment_id} ;;
  }
  join: eor_adjustment_requests {
    from: eor_adjustment_requests
    view_label: "EOR Adjustment Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_eor_contracts.eor_contract_id} = ${eor_adjustment_requests.eor_contract_id} ;;
  }
}

explore: fact_invoice_summary_reports {
  from: fact_invoice_summary_reports
  label: "Invoice Summary Reports"
  view_label: "» Invoice Summary Reports"
  join: dim_organization {
    from: dim_organization
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoice_summary_reports.organization_id} = ${dim_organization.id} ;;
  }
}

explore: overdue_invoices {
  from: overdue_invoices
  label: "Credit Control"
  view_label: "» Overdue Invoices"
  join: dim_organization {
    from: dim_organization
    view_label: "Organizations"
    type: full_outer
    relationship: many_to_one
    sql_on: ${overdue_invoices.organization_id} = ${dim_organization.id} ;;
  }
  join: dim_child_invoices {
    from: dim_child_invoices
    view_label: "Child Invoices"
    type: full_outer
    relationship: many_to_one
    sql_on: ${overdue_invoices.invoice_id} = ${dim_child_invoices.invoice_id} ;;
  }
  join: dim_invoice_attributes {
    from: dim_invoice_attributes
    view_label: "Child Invoices Attributes"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_child_invoices.invoice_id} = ${dim_invoice_attributes.invoice_id} ;;
  }
  join: team {
    from: dim_team
    view_label: "Team"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_child_invoices.team_id} = ${team.team_id} ;;
  }
  join: recipient_legal_entity {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${overdue_invoices.recipient_legal_entity_id} = ${recipient_legal_entity.legal_entity_id} ;;
  }
  join: credit_control_organization_documents {
    from: credit_control_organization_documents
    view_label: "Credit Control Documents"
    type: left_outer
    relationship: many_to_many
    sql_on: ${overdue_invoices.organization_id} = ${credit_control_organization_documents.organization_id} ;;
  }
  join: dim_contracts {
    view_label: "Contracts Details"
    relationship: many_to_many
    sql_on: ${overdue_invoices.organization_id} = ${dim_contracts.organization_id} ;;
  }

  join: payment_requests {
    from: fact_payment_requests
    view_label: "EOR Payment Requests"
    relationship: one_to_many
    sql_on: ${dim_contracts.contract_oid} = ${payment_requests.beneficiary_id}
        and ${payment_requests.product} = 'EOR'
        and ${payment_requests.payout_type} not like '%PENNY_TEST%';;
  }
  join: credit_control_tags {
    view_label: "Credit Control Tags"
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${credit_control_tags.organization_id} ;;
  }

  join: dim_eor_contracts {
    from: dim_eor_contracts
    view_label: "EOR Contracts Details"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_contracts.contract_oid} = ${dim_eor_contracts.contract_oid} ;;
  }

  join: customer_success_manager {
    from: salesforce_users
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.csm_id} = ${customer_success_manager.user_id} ;;
  }

  join: prepaid_billing_periods {
    from: prepaid_billing_periods
    type: left_outer
    relationship: one_to_one
    sql_on: ${overdue_invoices.invoice_id} = ${prepaid_billing_periods.invoice_id} ;;
  }

  join: prepaid_billing_client_contracts {
    from: prepaid_billing_client_contracts
    type: left_outer
    relationship: many_to_one
    sql_on: ${prepaid_billing_client_contracts.prepaid_billing_client_contract_id} = ${prepaid_billing_periods.prepaid_billing_client_contract_id}  ;;
  }

  join: fact_invoice_line_item {
    from: fact_invoice_line_item
    view_label: "Invoice Line Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${overdue_invoices.invoice_id} = ${fact_invoice_line_item.invoice_id} ;;
  }
}

explore: payment_issues {
  view_label: "» Payment Issues"

  join: contractor_balances {
    view_label: "Current Contractor Balance"
    relationship: many_to_one
    sql_on: ${payment_issues.profile_id} = ${contractor_balances.profile_id}
        and ${payment_issues.provisional_credit_out_currency} = ${contractor_balances.transaction_currency}
        and ${contractor_balances.is_current_balance} ;;
    fields: [
      contractor_balances.cumulative_sum_amount_usd,
      contractor_balances.current_balance_usd,
      contractor_balances.email,
      contractor_balances.admin_link_to_profile
      ]
  }

  join: dim_profile {
    view_label: "Contractor Details"
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${payment_issues.profile_id} ;;
    fields: [
      citizen_country,
      earned_wage_access_status,
      email,
      has_logged_in,
      is_auto_withdraw_enabled,
      is_eligible_for_advance,
      is_employee,
      is_deel_card_user,
      kyc,
      age_brackets,
      birth_date,
      citizen_country,
      country,
      name,
      first_name,
      gender,
      last_name,
      residential_country,
      profile_id,
      users_id,
      profile_type,
      tax_residence_country,
      count
    ]
  }
}

explore: template_mappings {
  view_label: "Template Mappings"

  join: dim_legal_entity {
    from: dim_legal_entity
    view_label: "Template Mapping Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${template_mappings.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }

  join: dim_team {
    view_label: "Template Mapping Team"
    type: left_outer
    relationship: many_to_many
    sql_on: ${template_mappings.organization_id} = ${dim_team.organization_id} ;;
  }
}

explore: fact_expense_cards_transactions {
  label: "Expense Cards Transactions"
  view_label: "» Expense Cards Transactions"

  join: dim_profile {
    view_label: "Employee Details"
    relationship: many_to_one
    sql_on: ${fact_expense_cards_transactions.profile_id} = ${dim_profile.profile_id} ;;
    fields: [
      dim_profile.name,
      dim_profile.email,
      dim_profile.created_date,
      dim_profile.country,
      dim_profile.tax_residence_country,
      dim_profile.profile_type
    ]
  }

  join: dim_legal_entity {
    view_label: "Legal Entity Details"
    relationship: many_to_one
    sql_on: ${fact_expense_cards_transactions.legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
    fields: [
      dim_legal_entity.legal_entity_name,
      dim_legal_entity.country_code,
      dim_legal_entity.created_at_date,
      dim_legal_entity.entity_type,
      dim_legal_entity.organization_id
    ]
  }
}

explore: fact_client_payment_statements {
  label: "Client Payment Statements"
  view_label: "» Client Payment Statements"

  join: dim_organization {
    view_label: "Organizations"
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_client_payment_statements.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: dim_payments_method {
  label: "Payments Method (Workers)"
  view_label: "» Payments Method"

  join: withdrawals {
    from: withdrawals
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_payments_method.payment_method_uuid} = ${withdrawals.payments_method_uuid};;
  }
  join: contractor {
    from: dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_payments_method.profile_id} = ${contractor.profile_id} ;;
  }
  #adding the following joins to avoid errors, since withdrawals view uses withdrawal_notifications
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
}

explore: organization_prefunding_limits {
  label: "Organization Prefunding Limits"
  view_label: "» Organization Prefunding Limits"

  join: dim_organization {
    view_label: "Organizations"
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${organization_prefunding_limits.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: client_payment_prefunding_limit_forecast {
    view_label: "Limit Prefunding Forecast"
    type: left_outer
    relationship: one_to_one
    sql_on: ${organization_prefunding_limits.organization_id} = ${client_payment_prefunding_limit_forecast.organization_id}
            and ${organization_prefunding_limits.month} = ${client_payment_prefunding_limit_forecast.forecasted_month};;
  }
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

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
