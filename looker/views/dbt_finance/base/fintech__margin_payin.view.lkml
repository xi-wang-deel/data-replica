view: fintech__margin_payin {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_finance.fintech__margin_payin
    -- if prod -- analytics.dbt_finance.fintech__margin_payin
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
## Description:

        # Data Owner: Aaron Hockey, Connectivity & Fintech Team
        # Slack Channel ID: C05BE04PLTF
        # Description: A table that summarizes our Pay-in movements and help capture both Fintech revenue and costs from these transactions

# ;;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payin_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payin_id ;;
    primary_key: yes
    description: "surrogate key using invoice_id, client_profile_id, organization_id & financial_account_id"
  }

  dimension: invoice_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "unique Id of the invoice"
  }

  dimension: invoice_oid {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.invoice_oid ;;
    description: "unique od of the invoice"
  }

  dimension: client_profile_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.client_profile_id ;;
    description: "From raw.deel_public.profile"
  }

  dimension: organization_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "ID of an organization; a higher level entity above Salesforce account"
  }

  dimension: financial_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "TMS Financial account ID"
  }

  dimension: financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_transaction_id ;;
    description: "TMS Financial transaction ID"
  }

  dimension: netsuite_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.netsuite_journal_entry_id ;;
    description: "Netsuite transaction id"
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "PK          "
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "Payment methods include client_balance, stripe_card, go_cardless, transferwise, mercury_wire, internal, pay_pal, coinbase, brex, bt_pay_pal, bank_transfer, bt_card, stripe_ach, stripe_bacs_debitgo_cardless_becs and stripe_sepa_debit"
  }

  dimension: status {
    type: string
    label: "Payment Status"
    sql: ${TABLE}.status ;;
    description: "status of payment"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "provider name"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "payment or eor_deposit"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the parent invoice"
  }

  dimension: payment_currency {
    type: string
    sql: ${TABLE}.payment_currency ;;
    description: "Payment currency of the parent invoice"
  }

  dimension: name {
    type: string
    label: "Treasury Account Name"
    sql: ${TABLE}.name ;;
    description: "treasury account name"
  }

  dimension: account_currency {
    type: string
    sql: ${TABLE}.account_currency ;;
    description: "the accounts denomination of currency"
  }

  dimension: client_payment_invoice_type {
    type: string
    sql: ${TABLE}.client_payment_invoice_type ;;
    description: "Type of the reconciliation. It has 4 options (i) one invoice one transaction (ii) one invoice many transactions (iii) many invoices one transaction, and (iv) not paired tms transaction          "
  }

  dimension: fintech_invoice_payment_status {
    type: string
    sql: ${TABLE}.fintech_invoice_payment_status ;;
    description: "Gives more granularity to the invoice_status, it uses the fintech_revenue_reconciliation to define each new status. It Creates a new status for: fully paid, overpaid, major underpaid, underpaid and unp"
  }

  dimension: fintech_invoice_payment_sub_status {
    type: string
    sql: ${TABLE}.fintech_invoice_payment_sub_status ;;
    description: "Breakdown for the fintech_invoice_payment_status, it categorizes patterns in the fintech_cost_reconciliation"
  }

  dimension: deel_organization_type {
    type: string
    sql: ${TABLE}.deel_organization_type ;;
    description: "Classify if organization_id is deel_internal, pay_group or deel_external"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    group_label: " Local Currency"
    description: "amount of pay in"
  }

  dimension: amount_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.amount_usd ;;
    description: "amount of pay in in USD"
  }

  dimension: payment_amount {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.payment_amount ;;
    description: "dollar amount of pay in"
  }

  dimension: payment_amount_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.payment_amount_usd ;;
    description: "dollar amount of pay in USD"
  }

  dimension: deel_fee {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.deel_fee ;;
    description: "Deel fee in LC"
  }

  dimension: deel_fee_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.deel_fee_usd ;;
    description: "Deel fee in USD"
  }

  dimension: sum_child_invoice_amount {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.sum_child_invoice_amount ;;
    description: "Sum of child invoices"
  }

  dimension: sum_child_invoice_amount_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.sum_child_invoice_amount_usd ;;
    description: "Sum of child invoices in USD"
  }

  dimension: fx_payin_spread {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.fx_payin_spread ;;
    description: "Revenue stream id 16 realized by deel"
  }

  dimension: fx_payin_spread_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.fx_payin_spread_usd ;;
    description: "Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
  }

  dimension: payin_provider_fixed_revenue {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.payin_provider_fixed_revenue ;;
    description: "Revenue stream id 18 realized by deel"
  }

  dimension: payin_provider_fixed_revenue_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.payin_provider_fixed_revenue_usd ;;
    description: "Revenue stream id 18 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
  }

  dimension: provider_variable_revenue {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.provider_variable_revenue ;;
    description: "Revenue stream id 19 realized by deel"
  }

  dimension: provider_variable_revenue_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.provider_variable_revenue_usd ;;
    description: "Revenue stream id 19 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
  }

  dimension: payment_fees_revenue {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.payment_fees_revenue ;;
    description: "Revenue stream id 20 realized by deel"
  }

  dimension: payment_fees_revenue_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.payment_fees_revenue_usd ;;
    description: "Revenue stream id 20 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
  }

  dimension: shield_revenue {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.shield_revenue ;;
    description: "Shield revenue realized by deel in all child invoices included in the parent_invoice being paid. This not a Fintech revenue component, but comes as a bridge between amount and payment_amount"
  }

  dimension: shield_revenue_usd {
    type: string
    group_label: " USD"
    sql: ${TABLE}.shield_revenue_usd ;;
    description: "Shield revenue realized by deel, in USD"
  }

  dimension: fintech_revenue {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.fintech_revenue ;;
    description: "Total Fintech revenue generated by Deel from the client payment"
  }

  dimension: fintech_revenue_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.fintech_revenue_usd ;;
    description: "Total Fintech revenue generated by Deel from the client payment, in USD"
  }

  dimension: fintech_fx_shield_revenue_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.fintech_fx_shield_revenue_usd ;;
    description: "FX fintech revenue generated by deel shield (payment_method = internal) invoices"
  }

  dimension: service_fees_revenue {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.service_fees_revenue ;;
    description: "Revenue stream id 29 realized by deel in all child invoices included in the parent_invoice being paid. This not a Fintech revenue component, but comes as a bridge between amount and payment_amount"
  }

  dimension: service_fees_revenue_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.service_fees_revenue_usd ;;
    description: "Revenue stream id 29 realized by deel, in USD"
  }

  dimension: fintech_revenue_reconciliation {
    type: number
    group_label: " Reconciliation"
    sql: ${TABLE}.fintech_revenue_reconciliation ;;
    description: "check if the amount of the invoice can be bridged with its payment amount"
  }

  dimension: fintech_revenue_reconciliation_usd {
    type: number
    group_label: " Reconciliation"
    sql: ${TABLE}.fintech_revenue_reconciliation_usd ;;
    description: "fintech revenue reconciliation, in USD"
  }

  dimension: tms_fees {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.tms_fees ;;
    description: "Total Fintech cost charged by Provider for processing the payment"
  }

  dimension: tms_fees_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.tms_fees_usd ;;
    description: "Total Fintech cost charged by Provider for processing the payment, in USD"
  }

  dimension: net_tms_cashin {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.net_tms_cashin ;;
    description: "sum of money received in Deel bank accounts following client payment of the invoice in question"
  }

  dimension: net_tms_cashin_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.net_tms_cashin_usd ;;
    description: "sum of money received in Deel bank accounts following client payment of the invoice in question, in USD"
  }

  dimension: tms_cashin {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.tms_cashin ;;
    description: "sum of incoming money received in Deel bank accounts following client payment of the invoice in question"
  }

  dimension: tms_cashin_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.tms_cashin_usd ;;
    description: "sum of incoming money received in Deel bank accounts following client payment of the invoice in question, in USD"
  }

  dimension: tms_cashout {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.tms_cashout ;;
    description: "sum of outgoing money received in Deel bank accounts following client payment of the invoice in question"
  }

  dimension: tms_cashout_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.tms_cashout_usd ;;
    description: "sum of outgoing money received in Deel bank accounts following client payment of the invoice in question, in USD"
  }

  dimension: payment_from_client_balance {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.payment_from_client_balance ;;
    description: "Invoice payment amount from client balance type in ('PAYMENT')"
  }

  dimension: payment_from_client_balance_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.payment_from_client_balance_usd ;;
    description: "payment_from_client_balance_usd in usd"
  }

  dimension: overpayment_from_client_balance {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.overpayment_from_client_balance ;;
    description: "Invoice payment amount from client balance type in ('OVERPAYMENT')"
  }

  dimension: overpayment_from_client_balance_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.overpayment_from_client_balance_usd ;;
    description: "overpayment_from_client_balance in usd"
  }

  dimension: fee_credit_applied {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.overpayment_from_client_balance ;;
    description: "Credit amount applied to the invoice"
  }

  dimension: fee_credit_applied_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.overpayment_from_client_balance_usd ;;
    description: "fee_credit_applied in usd"
  }

  dimension: outstanding_balance_payment {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.outstanding_balance_payment ;;
    description: "Outstanding amount to be paid in the next invoice"
  }

  dimension: outstanding_balance_payment_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.outstanding_balance_payment_usd ;;
    description: "Outstanding amount in usd"
  }

  dimension: net_payment_amount {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.net_payment_amount ;;
    description: "Net amount the client paid: payment_amount + payment_from_client_balance + overpayment_from_client_balance_usd - fee_credit_applied_usd  "
  }

  dimension: net_payment_amount_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.net_payment_amount_usd ;;
    description: "net_payment_amount_usd in usd "
  }

  dimension: fintech_margin {
    type: number
    group_label: " Local Currency"
    sql: ${TABLE}.fintech_margin ;;
    description: "Total Fintech margin realized by Deel from the client payment (revenue - costs)"
  }

  dimension: fintech_margin_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.fintech_margin_usd ;;
    description: "Total Fintech margin realized by Deel from the client payment (revenue - costs), in USD"
  }

  dimension: fintech_cost_reconciliation {
    type: number
    group_label: " Reconciliation"
    sql: ${TABLE}.fintech_cost_reconciliation ;;
    description: "check if the fintech cost (LC) is the only bridge from the money sent by client to the money recorded in deel bank account"
  }

  dimension: fintech_cost_reconciliation_usd {
    type: number
    group_label: " Reconciliation"
    sql: ${TABLE}.fintech_cost_reconciliation_usd ;;
    description: "check if the fintech cost (USD) is the only bridge from the money sent by client to the money recorded in deel bank account"
  }

  dimension: has_invoice_more_than_1_reconciliation {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.has_invoice_more_than_1_reconciliation ;;
    description: "Boolean to check if invoice has more than 1 reconciliation"
  }

  dimension: is_parent_invoice {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_parent_invoice ;;
    description: "Boolean to check invoice is parent invoice"
  }

  dimension: is_paired_tms_transaction {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_paired_tms_transaction ;;
    description: "Boolean to check if the payment could be paired with 1 or many TMS transactions"
  }

  dimension: is_currency_consistent {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_currency_consistent ;;
    description: "Boolean to check if the payment currency (platform) corresponds to the currency (TMS) of the bank account receiving the payment"
  }

  dimension: is_parent_child_amount_consistent {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_parent_child_amount_consistent ;;
    description: "Boolean to check if parent invoice amount = sum of child invoice amount. True if invoice is child invoice"
  }

  dimension: unique_invoice_filter {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.unique_invoice_filter ;;
    description: "Keep only one invoice_id in the pay-in model.
                  This is used to keep GMV and revenue consistent in reports."
  }

  dimension_group: issued {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.issued_at ;;
    description: "Invoice issue date, as per platform (given that we are listing parent_invoices, this date should be the date the payment is initiated by the client)"
  }

  dimension_group: paid {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.paid_at ;;
    description: "Date of payment, as per platform"
  }

  dimension_group: transaction_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.transaction_created_at ;;
    description: "Financial transaction created at"
  }

  dimension_group: money_received {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.money_received_at ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
  }

#}

}
