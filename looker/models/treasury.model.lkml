connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/fintech/treasury/*/*.view.lkml"
include: "/looker/views/fintech/treasury/*/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/fintech/accounting/*/*netsuite_transaction_lines.view.lkml"

include: "/looker/views/fintech/payments/*/*payments.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawal_notifications.view.lkml"
include: "/looker/views/fintech/payments/*/*withdrawals.view.lkml"
include: "/looker/views/fintech/payments/*/payment_requests_joined.view.lkml"

include: "/looker/views/fintech/treasury/*/*sardine_transaction_logs.view.lkml"
include: "/looker/views/fintech/treasury/base/netsuite_account_changed_after_lock.view.lkml"

include: "/looker/views/payroll/payroll/*/*fact_payslips.view.lkml"

include: "/looker/views/reporting/treasury/*/*rpt_treasury_financial_accounts.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_false_positive_reconciliations.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_reconciliation_metric.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_fx_monthly_activity.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_client_balance_prefunding_daily_balance.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_financial_account_missing_balances_backlog.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_treasury_liquidity.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_fx_forecast_daily.view.lkml"
include: "/looker/views/reporting/treasury/*/*rpt_fx_forecast_consolidated_history.view.lkml"



################
#---EXPLORES---#
################
explore: financial_account {
  from: dim_treasury_account
  label: "Treasury | Financial Account"
  view_label: "01. Financial Account"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/financial_account.md"
  # core (facts)
  join: rpt_treasury_financial_accounts {
    from: rpt_treasury_financial_accounts
    view_label: "01.01 Financial Account - Metrics"
    relationship: one_to_many
    type: left_outer
    sql_on: ${financial_account.financial_account_id} = ${rpt_treasury_financial_accounts.financial_account_id} ;;
  }
  join: all_transactions {
    from: fact_treasury_transactions
    view_label: "02. Treasury Transactions"
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${all_transactions.financial_account_id} ;;
  }
  join: all_balances {
    from:  fact_treasury_balances
    view_label: "03. Treasury Balances"
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${all_balances.financial_account_id} ;;
  }
  join: reconciliations {
    from: fact_treasury_reconciliations
    view_label: "04. Treasury Reconciliations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${all_transactions.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
  }
  join: fact_payslips {
    type: left_outer
    view_label: "05.02 Fact Payslips"
    relationship: many_to_one
    sql_on: lower(${reconciliations.deel_platform_type}) = 'payslip'
      and ${reconciliations.deel_platform_id} = ${fact_payslips.payslip_id};;
    fields: [fact_payslips.payslip_id, fact_payslips.payslip_status]
  }
  join: withdrawals {
    type: left_outer
    view_label: "05.03 Withdrawals"
    relationship: many_to_one
    sql_on: lower(${reconciliations.deel_platform_type}) = 'withdrawal'
      and ${reconciliations.deel_platform_id} = ${withdrawals.withdrawal_id};;
  }
  join: payments {
    type: left_outer
    view_label: "05.03.01 Withdrawals Payments"
    relationship: many_to_one
    sql_on: ${withdrawals.transaction_id} = ${payments.client_ref};;
  }

  # core dim details
  join: reconciliation_tags {
    from:  fact_reconciliation_tags
    view_label: "04.01. Reconciliation Tags"
    relationship: many_to_one
    sql_on: ${reconciliation_tags.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
  }
  join: withdrawal_notifications {
    from: withdrawal_notifications
    view_label: "05.03.02 Withdrawal Notifications"
    type: left_outer
    relationship: many_to_one
    sql_on: ${withdrawal_notifications.payment_id} = ${payments.payment_id};;
  }

  # agg views (day/month)
  join: last_balance_per_day {
    from:  fact_last_treasury_balance_per_day
    view_label: "10. Treasury Balances per day"
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${last_balance_per_day.financial_account_id} ;;
  }
  join: treasury_missing_balances {
    from:  fact_treasury_missing_balances
    view_label: "10.01. Treasury Missing Balances per day"
    relationship: many_to_one
    type: full_outer
    sql_on: ${all_balances.financial_account_id} = ${financial_account.financial_account_id}
      and ${all_balances.created_date} = ${treasury_missing_balances.balance_at_date} ;;
  }
  join: monthly_transactions {
    from: fact_treasury_transactions
    view_label: "10.02. Treasury transactions per month"
    relationship: one_to_many
    type: full_outer
    sql_on: ${last_balance_per_day.financial_account_id} = ${monthly_transactions.financial_account_id}
      and ${last_balance_per_day.date_month} = ${monthly_transactions.created_month};;
    fields: [monthly_transactions.financial_account_id, monthly_transactions.created_month, monthly_transactions.direction, monthly_transactions.sum_amount, monthly_transactions.sum_amount_usd]
  }
  join: cash_position_comparison {
    from:  fact_last_treasury_balance_per_day
    view_label: "13. Cash Position Comparison per day"
    relationship: one_to_many
    type: full_outer
    sql_on: ${financial_account.financial_account_id} = ${cash_position_comparison.financial_account_id} ;;
  }

  # dim
  join: legal_entity {
    from:  dim_treasury_deel_entity
    view_label: "14. Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${financial_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }
  join: external_financial_account {
    from: dim_treasury_external_financial_account
    view_label: "15. Treasury External Financial Account"
    type: left_outer
    relationship: many_to_one
    sql_on: ${external_financial_account.external_financial_account_id} = ${external_financial_account.external_financial_account_id} ;;
  }
  join: le_country {
    from:  dim_country
    view_label: "16. Legal Entity Country"
    relationship: many_to_one
    sql_on: ${legal_entity.country} = ${le_country.alpha_2} ;;
  }
  join: financial_institution {
    from:  dim_treasury_financial_institution
    view_label: "18. Financial Institution"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${financial_account.financial_institution_id} = ${financial_institution.financial_institution_id} ;;
  }

}

explore: sardine_payments {
  label: "Sardine payment data"
  from: payments
  description: "Sardine joined to payments and payment requests"
  join: payment_requests_joined {
    relationship: one_to_one
    type:  left_outer
    sql_on:  ${sardine_payments.payment_request_id} = ${payment_requests_joined.request_id} ;;
  }
  join: sardine_transaction_logs {
    relationship: one_to_one
    type:  left_outer
    sql_on:  ${sardine_payments.payment_id} = ${sardine_transaction_logs.sardine_transaction_id} ;;
  }
}


explore: fact_treasury_missing_balances {
  label: "Treasury | Missing Balances"
  view_label: "01. Treasury Missing Balances"
  description: "Explore to calculate the volume of missing balances over time"
  join: treasury_account {
    from:  dim_treasury_account
    view_label: "03. Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${fact_treasury_missing_balances.financial_account_id} = ${treasury_account.financial_account_id} ;;
  }
  join: treasury_account_balance_diffs {
    from: fact_treasury_account_balance_diffs
    view_label: "02. Treasury Account Balance Diffs"
    relationship: one_to_one
    type: left_outer
    sql_on:  ${fact_treasury_missing_balances.financial_account_id} = ${treasury_account.financial_account_id}
            and ${fact_treasury_missing_balances.balance_at_date} = ${treasury_account_balance_diffs.balance_at_date} ;;
  }
  join: legal_entity {
    from:  dim_treasury_deel_entity
    view_label: "04. Treasury Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }
  join: treasury_financial_institution {
    from: dim_treasury_financial_institution
    view_label: "05. Treasury Financial Institution"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_financial_institution.financial_institution_id} = ${treasury_account.financial_institution_id} ;;
  }
}

explore: fact_treasury_account_balance_diffs {
  label: "Treasury | Account Balance Diff"
  view_label: "01. Treasury Account Balance Diff"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_finance/fact_treasury_account_balance_diffs.md"
  join: treasury_account {
    from:  dim_treasury_account
    view_label: "02. Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${fact_treasury_account_balance_diffs.financial_account_id} = ${treasury_account.financial_account_id} ;;
  }
  join: legal_entity {
    from:  dim_treasury_deel_entity
    view_label: "03. Treasury Entity Deel"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }
  join: treasury_financial_institution {
    from: dim_treasury_financial_institution
    view_label: "04. Treasury Financial Institution"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_financial_institution.financial_institution_id} = ${treasury_account.financial_institution_id} ;;
  }
  join: interest_rate {
    from:  fact_interest_rates
    view_label: "05. Interest Rates"
    relationship: one_to_one
    type: left_outer
    sql_on:  ${fact_treasury_account_balance_diffs.balance_at_date} = ${interest_rate.date_date} ;;
  }
  join: revenue_summaries {
    from:  fact_revenue_summaries
    view_label: "06. Revenue Summaries"
    relationship: one_to_one
    type: left_outer
    sql_on:  ${fact_treasury_account_balance_diffs.balance_at_date} = ${revenue_summaries.revenue_date} ;;
  }
}

explore: fact_treasury_reconciliations {
    label: "Treasury | Reconciliations"
    from: fact_treasury_reconciliations
    view_label: "» Treasury Reconciliations"
    join: treasury_reconciliations_snapshot_changes {
        from: treasury_reconciliations_snapshot_changes
        view_label: "01. Treasury Reconciliation Snapshot Change"
        relationship: one_to_many
        type: left_outer
        sql_on: ${fact_treasury_reconciliations.reconciliation_id} = ${treasury_reconciliations_snapshot_changes.reconciliation_id} ;;
    }
}

explore: rpt_false_positive_reconciliations {
  label: "Treasury | False Positive Reconciliations"
  from: rpt_false_positive_reconciliations
  view_label: "» False Positive Reconciliations"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/rpt_false_positive_reconciliations.md"
  join: all_transactions {
    from: fact_treasury_transactions
    view_label: "Treasury Transactions"
    relationship: one_to_one
    type: full_outer
    sql_on: ${rpt_false_positive_reconciliations.financial_transaction_id} = ${all_transactions.financial_transaction_id} ;;
  }

  join: reconciliations {
    from: fact_treasury_reconciliations
    view_label: "04. Treasury Reconciliations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${all_transactions.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
    fields: []
  }

  join: treasury_account {
    from:  dim_treasury_account
    view_label: "Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on: ${all_transactions.financial_account_id} = ${treasury_account.financial_account_id} ;;
  }
}

explore: rpt_reconciliation_metric {
  label: "Treasury | North Star Metric"
  view_label: "» Treasury | North Star Metric"
  description: "This reporting model captures four metrics which assesses our ability to reconcile financial transactions correctly over time"
}

explore: rpt_financial_account_missing_balances_backlog {
  label: "Treasury | Financial Account Missing Balances Backlog"
  view_label: "» Treasury | Financial Account Missing Balances Backlog"
  description: "Table to calculate the amount of missing balance for each day of the month"
}

explore: fact_fx_orders {
  label: "Treasury | FX Orders"
  view_label: "» Treasury | FX Orders"
  description: "Table with FX orders created in TMS"
}

explore: treasury_cash_classified {
  label: "Treasury | Cash Classified"
  view_label: "» Cash Classified"
  description: "Treasury Financial transactions classified"
  join: treasury_account {
    from:  dim_treasury_account
    view_label: "Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_cash_classified.financial_account_id} = ${treasury_account.financial_account_id};;
  }
  join: rpt_treasury_financial_accounts {
    from: rpt_treasury_financial_accounts
    view_label: "Financial Account - Metrics"
    relationship: one_to_many
    type: left_outer
    sql_on: ${treasury_account.financial_account_id} = ${rpt_treasury_financial_accounts.financial_account_id} ;;
  }
  join: legal_entity {
    from:  dim_treasury_deel_entity
    view_label: "Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_account.treasury_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }
  join: le_country {
    from:  dim_country
    view_label: "Legal Entity Country"
    relationship: many_to_one
    sql_on: ${legal_entity.country} = ${le_country.alpha_2} ;;
  }
  join: financial_institution {
    from:  dim_treasury_financial_institution
    view_label: "Financial Institution"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${treasury_account.financial_institution_id} = ${financial_institution.financial_institution_id} ;;
  }
  join: reconciliation_tags {
    from:  fact_reconciliation_tags
    view_label: "Reconciliation Tags"
    relationship: many_to_many
    sql_on: ${reconciliation_tags.reconciliation_id} = ${treasury_cash_classified.reconciliation_id} ;;
  }
}

explore: rpt_treasury_liquidity {
  label: "Treasury | Liquidity"
  view_label: "» Treasury Liquidity"
  description: "Deel's liquidity reporting"
  join: liquidity_eom_snapshot_lock {
    from:  liquidity_eom_snapshot_lock
    view_label: "Liquidity EOM Snapshot Lock"
    relationship: many_to_one
    sql_on: ${liquidity_eom_snapshot_lock.month} = ${rpt_treasury_liquidity.month} ;;
  }
}

explore: rpt_fx_monthly_activity {
  label: "Treasury | FX Monthly Activity"
  view_label: "» FX Monthly Activity"
  description: "FX moviment aggregated per month"
}

explore: client_balance_prefunding_transactions {
  label: "Treasury | Client Balance Pre-funding transactions"
  view_label: "» Client Balance Pre-funding transactions"
  description:
    "This tables calculates the pre-funding (ONE_OFF_FUNDING) balance for each client, to calculate potential earning in notional pooling accounts.
    The calculation is an approximation and has many assumptions, as in the same balance many transactions other than pre-funding are processed
    Each row is a pre-funding or outgoing client_balance_transaction"
}

explore: rpt_client_balance_prefunding_daily_balance {
  label: "Treasury | Client Balance Pre-funding Daily Balances"
  view_label: "» Client Balance Pre-funding Daily Balances"
  description:
      "Mart table for tracking clients currency pre-funding balances daily.
      Each row is the organization_id | currency end of day balance.
      The main goal of this table is to calculate projected balance revenue to assess Pre-funding Pay-Ins"
}

explore: treasury_vendor_payments {
  description: "pulling together a central table for vendor payments and link to vendor bills or vendor credits"
  label: "Treasury | Vendor Payments"
  view_label: "» Treasury Vendor Payments"
  join: treasury_vendors {
    from: treasury_vendors
    view_label: "01. Treasury vendors"
    type: left_outer
    relationship: many_to_one
    sql_on: ${treasury_vendor_payments.vendor_id} = ${treasury_vendors.vendor_id} ;;
  }
  join: all_transactions {
    from: fact_treasury_transactions
    view_label: "02. Treasury Financial Transaction"
    relationship: one_to_one
    type: left_outer
    sql_on: ${treasury_vendor_payments.financial_transaction_id} = ${all_transactions.financial_transaction_id} ;;
  }
  join: reconciliations {
    from: fact_treasury_reconciliations
    view_label: "03. Treasury Reconciliations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${all_transactions.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
    fields: []
  }
}

explore: treasury_vendor_bills {
  description: "Vendors Bills that are synced from NetSuite"
  label: "Treasury | Vendor Bills"
  view_label: "» Treasury Vendor Bills"
  join: legal_entity {
    from:  dim_treasury_deel_entity
    view_label: "01. Treasury Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_vendor_bills.deel_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }
}

explore: treasury_funding_tasks {
  description: "Funding tasks automated from TMS"
  label: "Treasury | Funding Tasks"
  view_label: "» Treasury Funding Tasks"
  join: legal_entity {
    from:  dim_treasury_deel_entity
    view_label: "01. Treasury Legal Entity"
    relationship: many_to_one
    type: left_outer
    sql_on: ${treasury_funding_tasks.deel_legal_entity_id} = ${legal_entity.treasury_legal_entity_id} ;;
  }
  join: treasury_account {
    from:  dim_treasury_account
    view_label: "02. Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${treasury_funding_tasks.financial_account_id} = ${treasury_account.financial_account_id} ;;
  }
}

explore: dim_treasury_transfers {
  description: "Contains the information about the funding transfers between financial accounts"
  label: "Treasury | Transfers"
  view_label: "» Treasury Transfers"
  join: source_treasury_account {
    from:  dim_treasury_account
    view_label: "02. Source Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${dim_treasury_transfers.source_financial_account_id} = ${source_treasury_account.financial_account_id} ;;
  }
  join: destination_treasury_account {
    from:  dim_treasury_account
    view_label: "03. Destination Treasury Account"
    relationship: many_to_one
    type: left_outer
    sql_on:  ${dim_treasury_transfers.destination_financial_account_id} = ${destination_treasury_account.financial_account_id} ;;
  }
  join: all_transactions {
    from: fact_treasury_transactions
    view_label: "04. Outgoing Financial Transaction"
    relationship: one_to_many
    type: full_outer
    sql_on: ${dim_treasury_transfers.outgoing_financial_transaction_id} = ${all_transactions.financial_transaction_id} ;;
  }
  join: reconciliations {
    from: fact_treasury_reconciliations
    view_label: "05. Treasury Reconciliations"
    type: left_outer
    relationship: many_to_one
    sql_on:  ${all_transactions.reconciliation_id} = ${reconciliations.reconciliation_id} ;;
    fields: []
  }
  join: treasury_transfers_automated {
    from: dim_treasury_transfers_automated
    view_label: "06. Treasury Transfers Automated"
    type: left_outer
    relationship: one_to_one
    sql_on:  ${dim_treasury_transfers.transfers_id} = ${treasury_transfers_automated.transfers_id} ;;
  }
}

explore: ic_forecast_model_output_daily_payout {
  label: "Treasury | IC Forecast"
  view_label: "» Treasury | IC Forecast"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/fintech/_MD_docs/ic_forecast_model.md"
  join: ic_forecast_model_output_daily_payin {
    from: ic_forecast_model_output_daily_payin
    view_label: "01. IC Forecast Payin"
    type: left_outer
    relationship: one_to_many
    sql_on:  ${ic_forecast_model_output_daily_payout.agg_column} = ${ic_forecast_model_output_daily_payin.agg_column}
      and ${ic_forecast_model_output_daily_payout.forecast_date} = ${ic_forecast_model_output_daily_payin.forecast_date}
      and ${ic_forecast_model_output_daily_payout.agg_type} = ${ic_forecast_model_output_daily_payin.agg_type} ;;
  }
  join: ic_forecast_model_input_daily_payin {
    from: ic_forecast_model_input_daily_payin
    view_label: "02. IC Actual Payin"
    type: left_outer
    relationship: one_to_many
    sql_on:  ${ic_forecast_model_output_daily_payout.agg_column} = ${ic_forecast_model_input_daily_payin.agg_column}
      and ${ic_forecast_model_output_daily_payout.forecast_date} = ${ic_forecast_model_input_daily_payin.created_date}
      and ${ic_forecast_model_output_daily_payout.agg_type} = ${ic_forecast_model_input_daily_payin.agg_type} ;;
  }
  join: ic_forecast_model_output_monthly_payout {
    from: ic_forecast_model_output_monthly_payout
    view_label: "03. IC Forecast Errors"
    type: left_outer
    relationship: one_to_one
    sql_on:  ${ic_forecast_model_output_daily_payout.agg_column} = ${ic_forecast_model_output_monthly_payout.agg_column}
      and ${ic_forecast_model_output_daily_payout.forecast_month} = ${ic_forecast_model_output_monthly_payout.forecast_month}
      and ${ic_forecast_model_output_daily_payout.agg_type} = ${ic_forecast_model_output_monthly_payout.agg_type} ;;
  }
  join: ic_forecast_model_output_daily_payout_snapshot {
    from: ic_forecast_model_output_daily_payout_snapshot
    view_label: "04. IC Forecast Payout Snapshot"
    type: left_outer
    relationship: one_to_many
    sql_on:  ${ic_forecast_model_output_daily_payout.agg_column} = ${ic_forecast_model_output_daily_payout_snapshot.agg_column}
      and ${ic_forecast_model_output_daily_payout.forecast_date} = ${ic_forecast_model_output_daily_payout_snapshot.forecast_date}
      and ${ic_forecast_model_output_daily_payout.agg_type} = ${ic_forecast_model_output_daily_payout_snapshot.agg_type} ;;
  }
  join: ic_forecast_model_output_daily_payin_snapshot {
    from: ic_forecast_model_output_daily_payin_snapshot
    view_label: "05. IC Forecast Payin Snapshot"
    type: left_outer
    relationship: one_to_many
    sql_on:  ${ic_forecast_model_output_daily_payout.agg_column} = ${ic_forecast_model_output_daily_payin_snapshot.agg_column}
      and ${ic_forecast_model_output_daily_payout.forecast_date} = ${ic_forecast_model_output_daily_payin_snapshot.forecast_date}
      and ${ic_forecast_model_output_daily_payout.agg_type} = ${ic_forecast_model_output_daily_payin_snapshot.agg_type} ;;
  }
}

explore: rpt_fx_forecast_daily {
      label: "Treasury | FX Forecast"
      view_label: "» Treasury | FX Forecast"
      join: fx_forecast_consolidated {
        from: fx_forecast_consolidated
        view_label: "01. FX Forecast Breakdown"
        type: left_outer
        relationship: one_to_many
        sql_on: ${rpt_fx_forecast_daily.currency} = ${fx_forecast_consolidated.currency}
          and ${rpt_fx_forecast_daily.forecast_date} = ${fx_forecast_consolidated.forecast_date} ;;
      }
      join: rpt_fx_forecast_consolidated_history {
        from: rpt_fx_forecast_consolidated_history
        view_label: "02. FX Forecast Breakdown History"
        type: left_outer
        relationship: one_to_many
        sql_on: ${rpt_fx_forecast_daily.currency} = ${rpt_fx_forecast_consolidated_history.currency}
          and ${rpt_fx_forecast_daily.forecast_date} = ${rpt_fx_forecast_consolidated_history.forecast_date} ;;
      }
      join: src_fact_fx_orders {
        from: fact_fx_orders
        view_label: "06. Source Currency FX orders"
        type:  left_outer
        relationship: one_to_many
        sql_on: ${src_fact_fx_orders.source_currency_code} = ${rpt_fx_forecast_daily.currency}
          and ${src_fact_fx_orders.value__date} = ${rpt_fx_forecast_daily.forecast_date};;
      }
      join: dest_fact_fx_orders {
        from: fact_fx_orders
        view_label: "07. Destination Currency FX orders"
        type:  left_outer
        relationship: one_to_many
        sql_on: ${dest_fact_fx_orders.destination_currency_code} = ${rpt_fx_forecast_daily.currency}
          and ${dest_fact_fx_orders.value__date} = ${rpt_fx_forecast_daily.forecast_date};;
      }
      join: treasury_cash_classified {
        from: treasury_cash_classified
        view_label: "08. TMS Cash Classified"
        type:  left_outer
        relationship: one_to_many
        sql_on:  ${rpt_fx_forecast_daily.currency} = ${treasury_cash_classified.currency}
          and ${rpt_fx_forecast_daily.forecast_date} = ${treasury_cash_classified.created_at_date};;
      }
      join: dim_treasury_account {
        from:  dim_treasury_account
        view_label: "04. Treasury Account"
        relationship: many_to_one
        type: left_outer
        sql_on:  ${treasury_cash_classified.financial_account_id} = ${dim_treasury_account.financial_account_id} ;;
      }
      join: fx_forecast_cash_classified_comparison {
        from: fx_forecast_cash_classified_comparison
        view_label: "09. TMS Cash Classified Comparison"
        type: left_outer
        relationship: many_to_many
        sql_on: ${fx_forecast_consolidated.currency} = ${fx_forecast_cash_classified_comparison.currency}
          and ${fx_forecast_consolidated.forecast_date} = ${fx_forecast_cash_classified_comparison.forecast_date}
          and ${fx_forecast_consolidated.direction} = ${fx_forecast_cash_classified_comparison.direction} ;;
      }
    }

    explore: netsuite_account_changed_after_lock {
      label: "Treasury | Netsuite Account Changed After TMS Lock"
      view_label: "» Treasury | Netsuite Account Changed After TMS Lock"
      description: "This explore shows the financial accounts that had their Netsuite account changed after the month was locked in TMS"
      join: netsuite_transaction_lines {
        from: netsuite_transaction_lines
        view_label: "1. Netsuite Transaction Lines"
        type: left_outer
        relationship: many_to_many
        sql_on: ${netsuite_account_changed_after_lock.transaction_id} = ${netsuite_transaction_lines.transaction_id};;
      }
    }

    explore: fact_revenue_summaries {
      label: "Treasury | Interest Rates Revenue Summaries"
      view_label: "» Treasury | Interest Rates Revenue Summaries"
      join: fact_interest_rates {
        from:  fact_interest_rates
        view_label: "Interest Rates per Currency"
        relationship: one_to_many
        type: left_outer
        sql_on:  ${fact_revenue_summaries.revenue_date} = ${fact_interest_rates.date_date} ;;
      }
    }
#

#######################
#--- VALUE FORMATS ---#
#######################

named_value_format: million_value_format {
  value_format: "[>=1000000]#,##0.0,,\"M\";[>=-1000000]#,##0.0; #,##0.0,,\"M\";"
}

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

named_value_format: million_suffix_value_format {
  value_format: "\"$\"0.00\" M\""
}
