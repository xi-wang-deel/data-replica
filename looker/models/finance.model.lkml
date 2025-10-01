connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/fintech/finance/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/fintech/payments/*/*fact_transactions.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawals.view.lkml"
include: "/looker/views/fintech/payments/*/*fact_payment_methods.view.lkml"
include: "/looker/views/core/invoices/base/dim_payment_statements.view.lkml"
include: "/looker/views/core/invoices/base/dim_child_invoices.view.lkml"

include: "/looker/views/fintech/treasury/*/*dim_treasury_account.view.lkml"

include: "/looker/views/reporting/finance/*/*rpt_fintech_revenue_monthly_rev_stream_diff.view.lkml"
include: "/looker/views/reporting/finance/*/*rpt_fintech_revenue_monthly_org_contract.view.lkml"
include: "/looker/views/reporting/finance/*/*rpt_fintech_revenue_monthly_rev_shift.view.lkml"
include: "/looker/views/reporting/revenue_reconciliation/*/*rpt_open_invoice_reconciliation.view.lkml"
include: "/looker/views/reporting/finance/*/*rpt_fintech_contract_balances_lc_advance.view.lkml"

################
#---EXPLORES---#
################

explore: fintech__margin_payin {
  from: fintech__margin_payin
  view_label: "» Fintech Margin Payin"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/fintech__margin_payin.md"
  join: fintech__margin_payin_attributes {
    from: fintech__margin_payin_attributes
    type: left_outer
    relationship: many_to_one
    sql_on: ${fintech__margin_payin.invoice_id} = ${fintech__margin_payin_attributes.invoice_id} ;;
  }
  join: dim_treasury_account {
    from:  dim_treasury_account
    view_label: "Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${fintech__margin_payin.financial_account_id} = ${dim_treasury_account.financial_account_id} ;;
  }
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${fintech__margin_payin.organization_id} = ${organization.id} ;;
  }
  join: organization_country {
    from: dim_country
    type: left_outer
    view_label: "Organization Country"
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
    relationship: many_to_one
  }
  join: fact_invoices {
    from: dim_payment_statements
    type: left_outer
    view_label: "Invoices"
    sql_on: ${fintech__margin_payin.invoice_id} = ${fact_invoices.invoice_id} ;;
    relationship: many_to_one
  }
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
    fields: []
  }
  join: fact_payment_methods {
    from: fact_payment_methods
    type: left_outer
    view_label: "Payment Methods"
    sql_on: ${fact_invoices.payment_method_id} = ${fact_payment_methods.method_id} ;;
    relationship: many_to_one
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
}

explore: deposit_liabilities {
  view_label: "» Deel Deposit + Refunds (EOR, GP, Shield)"
  description: "This model captures all deposits and refunds across EOR, SHIELD & GP"
  join: fact_invoices {
    from: dim_child_invoices
    view_label: "1. Fact Invoices"
    type: left_outer
    fields: [fact_invoices.invoice_id,
      fact_invoices.issued_time,
      fact_invoices.issued_date,
      fact_invoices.issued_month,
      fact_invoices.issued_quarter,
      fact_invoices.paid_time,
      fact_invoices.money_received_time,
      fact_invoices.updated_time,
      fact_invoices.sender_legal_entity_id]
    relationship: many_to_one
    sql_on: ${fact_invoices.invoice_id} = ${deposit_liabilities.invoice_id} ;;
  }
  join: sender_dim_legal_entity {
    from:  dim_legal_entity
    view_label: "2. Sender Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_invoices.sender_legal_entity_id} = ${sender_dim_legal_entity.legal_entity_id} ;;
  }
  join: fintech__margin_payin {
    from:  fintech__margin_payin
    view_label: "3. Deposits - Fintech Margin Payin"
    relationship: many_to_one
    type: left_outer
    sql_on: ${deposit_liabilities.parent_invoice_id} = ${fintech__margin_payin.invoice_id} ;;
  }
  join: parent_fact_transactions {
    from:  fact_transactions
    view_label: "4. Refunds - Parent Fact Transactions"
    relationship: many_to_one
    type: left_outer
    sql_on: ${deposit_liabilities.transaction_type} = 'refund'
              and ${parent_fact_transactions.item_id}::text = ${deposit_liabilities.parent_invoice_id}::text ;;
  }
  join: child_fact_transactions {
    from:  fact_transactions
    view_label: "5. Refunds - Child Fact Transactions"
    relationship: many_to_one
    type: left_outer
    sql_on: ${deposit_liabilities.transaction_type} = 'refund'
            and ${child_fact_transactions.invoice_id} = ${deposit_liabilities.invoice_id} ;;
  }
  join: withdrawals {
    from:  withdrawals
    view_label: "6. Refunds - Withdrawals"
    fields: [withdrawals.transaction_id,
      withdrawals.payment_method,
      withdrawals.payment_method_group,
      withdrawals.payment_provider,
      withdrawals.used_psp,
      withdrawals.type,
      withdrawals.account_number]
    relationship: many_to_one
    type: left_outer
    sql_on: ${withdrawals.transaction_id} = ${parent_fact_transactions.transaction_id} ;;
  }
  join: organization {
    from: dim_organization
    view_label: "7. Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deposit_liabilities.organization_id} = ${organization.id} ;;
  }
}

explore: deposits {
  view_label: "» Deel Deposits + Refunds (EOR, GP, Shield)"
  description: "This model captures all deposits and refunds across EOR, SHIELD & GP"
  join: fact_invoices {
    from: dim_child_invoices
    view_label: "1. Fact Invoices"
    type: left_outer
    fields: [fact_invoices.invoice_id,
      fact_invoices.issued_time,
      fact_invoices.issued_date,
      fact_invoices.issued_month,
      fact_invoices.issued_quarter,
      fact_invoices.paid_time,
      fact_invoices.money_received_time,
      fact_invoices.updated_time,
      fact_invoices.sender_legal_entity_id]
    relationship: many_to_one
    sql_on: ${fact_invoices.invoice_id} = ${deposits.invoice_id} ;;
  }
  join: sender_dim_legal_entity {
    from:  dim_legal_entity
    view_label: "2. Sender Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_invoices.sender_legal_entity_id} = ${sender_dim_legal_entity.legal_entity_id} ;;
  }
  join: fintech__margin_payin {
    from:  fintech__margin_payin
    view_label: "3. Deposits - Fintech Margin Payin"
    relationship: many_to_one
    type: left_outer
    sql_on: ${deposits.parent_invoice_id} = ${fintech__margin_payin.invoice_id} ;;
  }
  join: parent_fact_transactions {
    from:  fact_transactions
    view_label: "4. Refunds - Parent Fact Transactions"
    relationship: many_to_one
    type: left_outer
    sql_on: ${deposits.transaction_type} = 'refund'
      and ${parent_fact_transactions.item_id}::text = ${deposits.parent_invoice_id}::text ;;
  }
  join: child_fact_transactions {
    from:  fact_transactions
    view_label: "5. Refunds - Child Fact Transactions"
    relationship: many_to_one
    type: left_outer
    sql_on: ${deposits.transaction_type} = 'refund'
      and ${child_fact_transactions.invoice_id} = ${deposits.invoice_id} ;;
  }
  join: withdrawals {
    from:  withdrawals
    view_label: "6. Refunds - Withdrawals"
    fields: [withdrawals.transaction_id,
      withdrawals.payment_method,
      withdrawals.payment_method_group,
      withdrawals.payment_provider,
      withdrawals.used_psp,
      withdrawals.type,
      withdrawals.account_number]
    relationship: many_to_one
    type: left_outer
    sql_on: ${withdrawals.transaction_id} = ${parent_fact_transactions.transaction_id} ;;
  }
  join: organization {
    from: dim_organization
    view_label: "7. Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deposits.organization_id} = ${organization.id} ;;
  }
}

explore: contractor_withdrawals_fintech_margin {
  view_label: "» Contractor Withdrawals Fintech Margin"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/contractor_withdrawals_fintech_margin.md"
  join: contractor_profile {
    from: dim_profile
    type: left_outer
    view_label: "Contractor Profile"
    relationship: many_to_one
    sql_on: ${contractor_withdrawals_fintech_margin.contractor_profile_id} = ${contractor_profile.profile_id} ;;
  }
  join: country {
    from: dim_country
    type: left_outer
    view_label: "Withdrawal Country"
    sql_on: ${contractor_withdrawals_fintech_margin.withdrawal_country} = ${country.alpha_2} ;;
    relationship: many_to_one
  }
  join: contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Contractor Country"
    sql_on: ${contractor_profile.country} = ${contractor_country.alpha_2} ;;
    relationship: many_to_one
  }

  join: dim_treasury_account {
    from: dim_treasury_account
    type: left_outer
    view_label: "Treasury Account"
    sql_on: ${contractor_withdrawals_fintech_margin.tms_financial_account_id} = ${dim_treasury_account.financial_account_id} ;;
    relationship: one_to_one
  }

}

explore: contractor_balances_daily {
  view_label: "» Contractor Balances Daily"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/contractor_balances_daily.md"
  join: contractor_profile {
    from: dim_profile
    type: left_outer
    view_label: "Contractor Profile"
    relationship: many_to_one
    sql_on: ${contractor_balances_daily.profile_id} = ${contractor_profile.profile_id} ;;
    fields: [contractor_profile.country,
      contractor_profile.tax_residence_country,
      contractor_profile.last_organization_id,
      contractor_profile.kyc,
      contractor_profile.last_contractor_invoice_paid_raw,
      contractor_profile.last_contractor_invoice_paid_time,
      contractor_profile.last_contractor_invoice_paid_date,
      contractor_profile.last_contractor_invoice_paid_week,
      contractor_profile.last_contractor_invoice_paid_month,
      contractor_profile.last_contractor_invoice_paid_quarter,
      contractor_profile.last_contractor_invoice_paid_year
      ]
  }
  join: contractor_country {
    from: dim_country
    type: left_outer
    view_label: "Contractor Country"
    sql_on: ${contractor_profile.country} = ${contractor_country.alpha_2} ;;
    relationship: many_to_one
  }
}

explore: client_balances_daily {
  label: "Client Balances Daily"
  view_label: "» Client Balances Daily"
  join: organization {
    from: dim_organization
    view_label: "Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${client_balances_daily.organization_id} = ${organization.id} ;;
  }
}

explore: fintech_payout_payslip {
  description: "Fact table for historical deposits/refunds"
}

explore: intercompany_transactions {
  label: "Intercompany transactions"
  view_label: "Intercompany transactions"
}

explore: fintech_margin_all_payin {
  label: "Fintech Margin All Payin"
  view_label: "» Fintech Margin All Payin"
  join: fact_invoices {
    from: dim_payment_statements
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.invoice_id} = ${fintech_margin_all_payin.invoice_id} ;;
  }
  join: team {
    from: dim_team
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
    fields: []
  }
}

explore: monthly_fintech_margin {
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/monthly_fintech_margin.md"
  label: "Monthly fintech margins"
  view_label: "monthly fintech margin"
}

explore: fintech_child_invoices {
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/monthly_fintech_margin.md"
  label: "Fintech Child Invoices"
  view_label: "» Fintech Child Invoices"
}

explore: dim_floqast_checklists {
  description: "This model captures all Floqast checklists and signatures"
  label: "Finance | Floqast Checklists"
  view_label: "» Floqast Checklists"
  join: dim_floqast_signatures {
    from: dim_floqast_signatures
    type: left_outer
    relationship: one_to_many
    view_label: "1. Floqast Signatures"
    sql_on: ${dim_floqast_signatures.floqast_checklist_id} = ${dim_floqast_checklists.floqast_checklist_id} ;;
  }
}

explore: dim_floqast_reconciliations {
  description: "This model captures all Floqast reconciliations and signatures"
  label: "Finance | Floqast Reconciliations"
  view_label: "» Floqast Reconciliations"
  join: dim_floqast_signatures {
    from: dim_floqast_signatures
    type: left_outer
    relationship: one_to_many
    view_label: "1. Floqast Signatures"
    sql_on: ${dim_floqast_signatures.floqast_reconciliation_id} = ${dim_floqast_reconciliations.floqast_reconciliation_id} ;;
  }
}

explore: rpt_fintech_revenue_monthly_rev_stream_diff {
  description: ""
  label: "Finance | Fintech Pay-in Revenue per Rev Stream"
  view_label: "» Fintech Pay-in Revenue per Rev Stream"
}

explore: rpt_fintech_revenue_monthly_org_contract {
  description: ""
  label: "Finance | Fintech Pay-in Revenue Org Contract"
  view_label: "» Fintech Pay-in Revenue per Org Contract"
}

explore: rpt_fintech_revenue_monthly_rev_shift {
  description:
    "
    This reporting model aggregates the FX Spread Fintech revenue (MoM) change per organization_id and contract aggregation
    It explains the variation in GMV and FX Spread revenue shifts when the invoice issued month (issued_at_month) differs from the payment month (paid_at_month)';;
    "
  label: "Finance | Fintech Pay-in Revenue Shift"
  view_label: "» Fintech Pay-in Revenue Shift"
}

explore: contract_deposits {
  description: "A list of all deposits and refunds, for EOR, GP and SHIELD at the contract granularity"
  label: "Finance | Contract Deposits"
  view_label: "» Contract Deposits"
}

explore: rpt_open_invoice_reconciliation {
  description: "This table reconciles open invoices data with NetSuite transaction lines, providing transaction details, currency, and amount comparisons to identify discrepancies and ensure data consistency."
  label: "NetSuite | Open Invoice Reconciliation"
  view_label: "» Open Invoice Reconciliation"
  join: dim_contracts {
    from: dim_contracts
    view_label: "01. Contract"
    type: left_outer
    relationship: many_to_one
    sql_on: ${rpt_open_invoice_reconciliation.contract_id} = ${dim_contracts.contract_id} ;;
  }
  join: fintech_child_invoices {
    from: fintech_child_invoices
    view_label: "02. Invoices"
    type: left_outer
    relationship: many_to_one
    fields: [
      fintech_child_invoices.invoice_id,
      fintech_child_invoices.organization_id,
      fintech_child_invoices.currency,
      fintech_child_invoices.type,
      fintech_child_invoices.contract_aggregation
    ]
    sql_on: ${fintech_child_invoices.invoice_id} = ${rpt_open_invoice_reconciliation.platform_invoice_id} ;;
  }
  join: organization {
    from: dim_organization
    view_label: "03. Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fintech_child_invoices.organization_id} = ${organization.id} ;;
  }
}

explore: invoice_payments_allocation {
  description: "This model represents the many-to-many relationship between invoices and payments
      It validates, for each row, whether the value assigned on the platform for the payment matches the corresponding treasury financial transaction"
  label: "Finance | Invoice Payment Allocation"
  view_label: "» Invoice Payment Allocation"
}

explore: rpt_fintech_contract_balances_lc_advance {
  description: "This model captures all LC Pair Advance In and Advance Out transactions, with the logic to identify if the advance is single or multiple"
  label: "Finance | LC Pair Advance In/Out"
  view_label: "» LC Pair Advance In/Out"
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
