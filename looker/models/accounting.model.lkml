connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/fintech/accounting/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_legal_entity.view.lkml"
include: "/looker/views/reporting/accounting/*/*rpt_accounting_invoice_events.view.lkml"
include: "/looker/views/reporting/accounting/*/*rpt_accounting_invoice_events.view.lkml"
include: "/looker/views/reporting/accounting/*/*rpt_country_manager_benefits_report_thanksben_allianz.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"


################
#---EXPLORES---#
################

explore: deposit_reconciliations {
  description: "This table reconciles deposit data with NetSuite transaction lines, providing transactio details, currency, and amount comparisons to identify discrepancies and ensure data consistency"
  label: "NetSuite | Deposit Reconciliations"
  view_label: "» Deposit Reconciliations"
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${deposit_reconciliations.organization_id} = ${organization.id} ;;
  }
  join: recipient_legal_entity_details {
    from: dim_legal_entity
    type: left_outer
    relationship: many_to_one
    sql_on: ${deposit_reconciliations.recipient_legal_entity_id} = ${recipient_legal_entity_details.legal_entity_id} ;;
  }
}

explore: reconciliation_account_receivable {
  description: "This table reconciles open invoices data with NetSuite transaction lines, providing transaction details, currency, and amount comparisons to identify discrepancies and ensure data consistency."
  label: "NetSuite | Account Receivable Reconciliation"
  view_label: "» Account Receivable Reconciliation"
}

explore: fx_ns_attributes {
  description: "FX attributes for NetSuite transactions"
  label: "NetSuite | FX NS Attributes"
  view_label: "» FX NS Attributes"
}

explore: netsuite_transaction_lines {
  description: "Netsuite transaction lines"
  label: "NetSuite | Transaction lines"
  view_label: "» Netsuite Transaction Lines"

  join : netsuite_invoice_mapping {
    from: netsuite_invoice_mapping
    type: left_outer
    relationship: one_to_one
    sql_on: ${netsuite_transaction_lines.unique_key} = ${netsuite_invoice_mapping.transaction_line_id} ;;
  }
}

explore: netsuite_transaction_lines_ar_analytics_mapping {
  description: "Netsuite transaction lines AR analytics mapping"
  label: "NetSuite | Transaction Lines AR Analytics Mapping"
  view_label: "» Transaction Lines AR Analytics Mapping"
}

explore: rpt_accounting_invoice_events {
  description: "This will be used to track progress of the netsuite project in looker. This reporting model captures details around the migration of invoice events"
  label: "NetSuite | Accounting Invoice Events"
  view_label: "» Accounting Invoice Events"
}

explore: reconciliation_contractor_withdrawals {
  description: "This table reconciles contractor withdrawals data with NetSuite transaction lines, providing transaction details, currency, and amount comparisons to identify discrepancies and ensure data consistency."
  label: "NetSuite | Contractor Withdrawals Reconciliation"
  view_label: "» Contractor Withdrawals Reconciliation"
}

explore: reconciliation_revenue_contractor_withdrawals {
  description: "This table reconciles contractor withdrawals revenue data with NetSuite transaction lines, providing transaction details, currency, and amount comparisons to identify discrepancies and ensure data consistency."
  label: "NetSuite | Revenue Contractor Withdrawals Reconciliation"
  view_label: "» Revenue Contractor Withdrawals Reconciliation"
}

explore: reconciliation_revenue_parent_invoices {
  description: "This table reconciles Client Pay-ins revenue data with NetSuite transaction lines, providing transaction details, currency, and amount comparisons to identify discrepancies and ensure data consistency."
  label: "Netsuite | Revenue Parent Invoices"
  view_label: "» Revenue Parent Invoices"
}

explore: reconciliation_contractor_payins {
  description: "This table reconciles contractor payins data with NetSuite transaction lines, providing transaction details, currency, and amount comparisons to identify discrepancies and ensure data consistency."
  label: "NetSuite | Contractor Payins Reconciliation"
  view_label: "» Contractor Payins Reconciliation"
}

explore: reconciliation_contractor_balance {
  description: "This table reconciles contractor balance data with NetSuite transaction lines. Providing daily balance detail by profiles."
  label: "NetSuite | Contractor Balance Reconciliation"
  view_label: "» Contractor Balance Reconciliation"
}

explore: reconciliation_contractor_union {
  description: "This table union reconciliation_contractor_payins and reconciliation_revenue_contractor_withdrawals."
  label: "NetSuite | Contractor Union Reconciliation"
  view_label: "» Contractor Union Reconciliation"
}

explore: reconciliation_contractor_clearing {
  description: "This table reconciles contractor clearing account data with NetSuite transaction lines."
  label: "NetSuite | Contractor Clearing Reconciliation"
  view_label: "» Contractor Clearing Reconciliation"
}

explore: reconciliation_contractor_withdrawal_clearing {
  description: "This table reconciles contractor withdrawal clearing account data with NetSuite transaction lines."
  label: "NetSuite | Contractor Withdrawal Clearing Reconciliation"
  view_label: "» Contractor  Withdrawal Clearing Reconciliation"
}

explore: reconciliation_prepaid_billing_liability {
  description: "This table reconciles prepaid billing liabilities data with NetSuite transaction lines."
  label: "NetSuite | Prepaid Billing Liability"
  view_label: "» Prepaid Billing Liability"
}

explore: reconciliation_client_balance_transactions {
  description: "This table reconciles client balance transactions data with NetSuite transaction lines."
  label: "NetSuite | Client Balance Transactions"
  view_label: "» Client Balance Transactions"
}

explore: reconciliation_payslips_payin {
  description: "This table reconciles payslips pay-in transactions data with NetSuite transaction lines."
  label: "NetSuite | Payslips Pay-in"
  view_label: "» Payslips Pay-in"
}

explore: reconciliation_payslips_payout {
  description: "This table reconciles payslips pay-out transactions data with NetSuite transaction lines."
  label: "NetSuite | Payslips Pay-out"
  view_label: "» Payslips Pay-out"
}

explore: balance_sheet {
  description: "Consolidates cumulative account balances in USD for each balance date (end of month)
      Segmented by transaction type: standard je, reversal je and FX revaluations"
  label: "Accounting | Balance Sheet"
  view_label: "» Balance Sheet"
}

explore: balance_sheet_transactions {
  description: "List all JE that will impact the balance sheet"
  label: "Accounting | Balance Sheet Transactions"
  view_label: "» Balance Sheet Transactions"
}

explore: rpt_country_manager_benefits_report_thanksben_allianz {
  description: "Country financial report for benefits amount"
  label: "Accounting | Country Manager Benefits Report"
  view_label: "» Country Manager Benefits"
}

explore: monthly_employee_benefits_healthcare {
  description: "Monthly financial report for employee healthcare benefits amounts"
  label: "Accounting | Employee Health Benefits Report"
  view_label: "» Employee Health Benefits"
}

explore: reconciliation_g2n_payroll {
  description: "This table allows to compare aggregate G2N and Netsuite payroll amounts on a minthly basis"
  label: "Accounting | G2N payroll reconciliation"
  view_label: "» G2N payroll reconciliation"
}

explore: reconciliation_revenue {
  from: reconciliation_revenue
  view_label: "» Revenue Reconciliation"

  join: fact_invoices {
    view_label: "Invoices"
    type:  left_outer
    relationship: many_to_one
    sql_on: ${reconciliation_revenue.invoice_id} = ${fact_invoices.invoice_id} ;;
  }
}

explore: netsuite_reconciliation_events_overview {
  description: "This table provides an overview of NetSuite reconciliation events, including details about the events, their status, and associated financial data."
  label: "NetSuite | Reconciliation Events Overview"
  view_label: "» Reconciliation Events Overview"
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
