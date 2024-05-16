## monthly_fintech_margin.sql

{% docs monthly_fintech_margin__cost_usd %}
sum of all fees mostly fixed within each transactional payout
{% enddocs %}

{% docs monthly_fintech_margin__margin_usd %}
fintech revenue - fintech costs for each payout 
{% enddocs %}

{% docs monthly_fintech_margin__month %}
month date. It uses withdrawal paid_at for contractor withdrawals, transaction created_at for cards, invoice paid_at for payin and receiver_created_at for intercompany
{% enddocs %}

{% docs monthly_fintech_margin__provider %}
financial provider
{% enddocs %}

{% docs monthly_fintech_margin__revenue_usd %}
transactional revenue in USD
{% enddocs %}

{% docs monthly_fintech_margin__sub_type %}
categorization of margin sub type
{% enddocs %}

{% docs monthly_fintech_margin__total_volumes_usd %}
total volume payments made out in usd
{% enddocs %}

{% docs monthly_fintech_margin__type %}
overall type of payout
{% enddocs %}

{% docs monthly_fintech_margin__fx_final_usd_amount %}
Total USD amount (final_withdrawal_amount_usd and receiver_amount_usd) for transactions with FX applied.
{% enddocs %}

{% docs monthly_fintech_margin__count_transactions %}
Number of transactions. It counts transaction_id for contractor withdrawals and Deel Cards, invoice_id for payin and intercompany_transaction_id for intercompany
{% enddocs %}

{% docs monthly_fintech_margin__is_not_paid_revenue %}
Boolean, true the invoice is not paid
{% enddocs %}

{% docs monthly_fintech_margin__monthly_fintech_margin_id %}
Surrogate key for fintech margins. Uses type, revenue_usd, count_transactions and month
{% enddocs %}

## fintech margin payin

{% docs fintech_margin_payin__status %}
status of payment
{% enddocs %}

{% docs fintech_margin_payin__type %}
payment or eor_deposit
{% enddocs %}

{% docs fintech_margin_payin__currency %}
denomination of currency
{% enddocs %}

{% docs fintech_margin_payin__client_payment_invoice_type %}
Type of the reconciliation. It has 4 options (i) one invoice one transaction (ii) one invoice many transactions (iii) many invoices one transaction, and (iv) not paired tms transaction
{% enddocs %}

{% docs fintech_margin_payin__fintech_invoice_payment_status %}
Gives more granularity to the invoice_status, it uses the fintech_cost_reconciliation to define each new status. It Creates a new status for: fully paid, overpaid, major underpaid, underpaid and unpaid
{% enddocs %}

{% docs fintech_margin_payin__fintech_invoice_payment_sub_status %}
Breakdown for the fintech_invoice_payment_status, it categorizes patterns in the fintech_cost_reconciliation_usd
It's divided in levels (3.1, 3.1.1) to enable a better clusterization of the fintech_invoice_payment_status  
{% enddocs %}

{% docs fintech_margin_payin__deel_organization_type %}
Classify if organization_id is deel_internal, pay_group or deel_external
{% enddocs %}

{% docs fintech_margin_payin__payment_currency %}
denomination of currency paid in
{% enddocs %}

{% docs fintech_margin_payin__name %}
treasury account name
{% enddocs %}

{% docs fintech_margin_payin__account_currency %}
the accounts denomination of currency
{% enddocs %}

{% docs fintech_margin_payin__amount %}
amount of pay in
{% enddocs %}

{% docs fintech_margin_payin__amount_usd %}
amount of pay in in USD
{% enddocs %}

{% docs fintech_margin_payin__payment_amount %}
dollar amount of pay in
{% enddocs %}

{% docs fintech_margin_payin__payment_amount_usd %}
dollar amount of pay in USD
{% enddocs %}

{% docs fintech_margin_payin__sum_child_invoice_amount %}
If applicable (invoice_is_parent_invoice = true), sum all child invoices
{% enddocs %}

{% docs fintech_margin_payin__sum_child_invoice_amount_usd %}
sum_child_invoice_amount in usd
{% enddocs %}

{% docs fintech_margin_payin__fx_payin_spread %}
Revenue stream id 16 realized by deel
{% enddocs %}

{% docs fintech_margin_payin__fx_payin_spread_usd %}
Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs fintech_margin_payin__payin_provider_fixed_revenue %}
Revenue stream id 18 realized by deel
{% enddocs %}

{% docs fintech_margin_payin__payin_provider_fixed_revenue_usd %}
Revenue stream id 18 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs fintech_margin_payin__provider_variable_revenue %}
Revenue stream id 19 realized by deel
{% enddocs %}

{% docs fintech_margin_payin__provider_variable_revenue_usd %}
Revenue stream id 19 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs fintech_margin_payin__payment_fees_revenue %}
Revenue stream id 20 realized by deel
{% enddocs %}

{% docs fintech_margin_payin__payment_fees_revenue_usd %}
Revenue stream id 20 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs fintech_margin_payin__late_payment_fee_revenue %}
Revenue stream id 76 realized by deel
{% enddocs %}

{% docs fintech_margin_payin__late_payment_fee_revenue_usd %}
Revenue stream id 76 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs fintech_margin_payin__shield_revenue %}
Shield revenue realized by deel in all child invoices included in the parent_invoice being paid. This not a Fintech revenue component, but comes as a bridge between amount and payment_amount
{% enddocs %}

{% docs fintech_margin_payin__shield_revenue_usd %}
Shield revenue realized by deel, in USD
{% enddocs %}

{% docs fintech_margin_payin__fintech_revenue %}
Total Fintech revenue generated by Deel from the client payment
{% enddocs %}

{% docs fintech_margin_payin__fintech_revenue_usd %}
Total Fintech revenue generated by Deel from the client payment, in USD
{% enddocs %}

{% docs fintech_margin_payin__fintech_fx_shield_revenue_usd %}
FX fintech revenue generated by deel shield (payment_method = internal) invoices. 
{% enddocs %}

{% docs fintech_margin_payin__service_fees_revenue %}
Revenue stream id 29 realized by deel in all child invoices included in the parent_invoice being paid. This not a Fintech revenue component, but comes as a bridge between amount and payment_amount
{% enddocs %}

{% docs fintech_margin_payin__service_fees_revenue_usd %}
Revenue stream id 29 realized by deel, in USD
{% enddocs %}

{% docs fintech_margin_payin__fintech_revenue_reconciliation %}
check if the amount of the invoice can be bridged with its payment amount
{% enddocs %}

{% docs fintech_margin_payin__fintech_revenue_reconciliation_usd %}
fintech revenue reconciliation, in USD
{% enddocs %}

{% docs fintech_margin_payin__tms_fees %}
Total Fintech (TMS) cost charged by Provider for processing the payment
{% enddocs %}

{% docs fintech_margin_payin__tms_fees_usd %}
Total Fintech cost (TMS) charged by Provider for processing the payment, in USD
{% enddocs %}

{% docs fintech_margin_payin__net_tms_cashin %}
sum of money received (net) in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs fintech_margin_payin__net_tms_cashin_usd %}
sum of money received (net) in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs fintech_margin_payin__tms_cashout %}
sum of incoming money received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs fintech_margin_payin__tms_cashout_usd %}
sum of incoming money received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs fintech_margin_payin__tms_cashin %}
sum of outgoing money received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs fintech_margin_payin__tms_cashin_usd %}
sum of outgoing money received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs fintech_margin_payin__outstanding_balance_payment %}
Outstanding amount to be paid in the next invoice 
{% enddocs %}

{% docs fintech_margin_payin__outstanding_balance_payment_usd %}
Outstanding amount in usd
{% enddocs %}

{% docs fintech_margin_payin__payment_from_client_balance %}
Invoice payment amount from client balance type in ('PAYMENT')
{% enddocs %}

{% docs fintech_margin_payin__payment_from_client_balance_usd %}
payment_from_client_balance_usd in usd
{% enddocs %}

{% docs fintech_margin_payin__overpayment_from_client_balance %}
Invoice payment amount from client balance type in ('OVERPAYMENT') 
{% enddocs %}

{% docs fintech_margin_payin__overpayment_from_client_balance_usd %}
overpayment_from_client_balance in usd
{% enddocs %}

{% docs fintech_margin_payin__fee_credit_applied %}
Credit amount applied to the invoice
{% enddocs %}

{% docs fintech_margin_payin__fee_credit_applied_usd %}
fee_credit_applied in usd
{% enddocs %}

{% docs fintech_margin_payin__net_payment_amount %}
Net amount the client paid: payment_amount + payment_from_client_balance + overpayment_from_client_balance_usd - fee_credit_applied_usd  
{% enddocs %}

{% docs fintech_margin_payin__net_payment_amount_usd %}
net_payment_amount_usd in usd 
{% enddocs %}

{% docs fintech_margin_payin__fintech_margin %}
Total Fintech margin realized by Deel from the client payment (revenue - costs)
{% enddocs %}

{% docs fintech_margin_payin__fintech_margin_usd %}
Total Fintech margin realized by Deel from the client payment (revenue - costs), in USD
{% enddocs %}

{% docs fintech_margin_payin__fintech_cost_reconciliation %}
check if the fintech cost (in LC) is the only bridge from the money sent by client to the money recorded in deel bank account
{% enddocs %}

{% docs fintech_margin_payin__fintech_cost_reconciliation_usd %}
check if the fintech cost (in USD) is the only bridge from the money sent by client to the money recorded in deel bank account
{% enddocs %}

{% docs fintech_margin_payin__is_paired_tms_transaction %}
Boolean to check if the payment could be paired with 1 or many TMS transactions
{% enddocs %}

{% docs fintech_margin_payin__is_currency_consistent %}
Boolean to check if the payment currency (platform) corresponds to the currency (TMS) of the bank account receiving the payment
{% enddocs %}

{% docs fintech_margin_payin__is_parent_child_amount_consistent %}
Boolean to check if parent invoice amount = sum of child invoice amount. True if invoice is child invoice
{% enddocs %}

{% docs fintech_margin_payin__has_invoice_more_than_1_reconciliation %}
Boolean to check if invoice has more than 1 reconciliation
{% enddocs %}

{% docs fintech_margin_payin__issued_at %}
Invoice issue date, as per platform (given that we are listing parent_invoices, this date should be the date the payment is initiated by the client)
{% enddocs %}

{% docs fintech_margin_payin__shield_invoice_paid_at %}
Date of payment, shield msa invoice. 
{% enddocs %}

{% docs fintech_margin_payin__paid_at %}
Date of payment, as per platform
{% enddocs %}

{% docs fintech_margin_payin__payment_method %}
Payment methods include client_balance, stripe_card, go_cardless, transferwise, mercury_wire, internal, pay_pal, coinbase, brex, bt_pay_pal, bank_transfer, bt_card, stripe_ach, stripe_bacs_debitgo_cardless_becs and stripe_sepa_debit
{% enddocs %}

## contractor_withdrawals_fintech_margin

{% docs contractor_withdrawals_fintech_margin__contractor_profile_id %}
Contractor Profile ID
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__withdrawal_id %}
Withdrawal ID
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__transaction_id %}
Platform Transaction ID
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_financial_transaction_id %}
TMS Financial Transaction ID
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_financial_account_id %}
TMS Financial account ID
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__withdrawal_status %}
Status of the withdrawal
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_method %}
Payment methods: Bank_transfer, transferwise, coinbase, revolut, binance, pay_pal,  payoneer, and instant_card_transfer
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__type %}
Transaction type: aba, swift_code, philippines, iban, etc.
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_status %}
Status of the transaction
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_provider_name %}
Provider used to process the withdrawal
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__initial_withdrawal_currency %}
Currency of the contract, i.e. currency of the balance of the contractor
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_reconciliation_type %}
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__final_withdrawal_currency %}
Currency desired by the contractor when withdrawing from his balance
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__cashout_currency %}
Currency of deel bank account used to process the withdrawal
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__initial_withdrawal_amount %}
Money requested by the contractor from his available balance
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__initial_withdrawal_amount_usd %}
Money requested by the contractor from his available balance, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fx_payout_spread_revenue %}
Revenue stream id 17 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fx_payout_spread_revenue_usd %}
Revenue stream id 17 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payout_exchange_fixed_revenue %}
Revenue stream id 23 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payout_exchange_fixed_revenue_usd %}
Revenue stream id 23 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payout_exchange_variable_revenue %}
Revenue stream id 24 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payout_exchange_variable_revenue_usd %}
Revenue stream id 24 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_fixed_revenue %}
Revenue stream id 25 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_fixed_revenue_usd %}
Revenue stream id 25 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_variable_revenue %}
Revenue stream id 26 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_variable_revenue_usd %}
Revenue stream id 26 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__transfer_wise_fee_revenue %}
Revenue stream id 30 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__transfer_wise_fee_revenue_usd %}
Revenue stream id 30 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_cross_border_revenue %}
Revenue stream id 77 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_cross_border_revenue_usd %}
Revenue stream id 77 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_exchange_fixed_revenue_usd %}
Revenue stream id 23 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_exchange_variable_revenue %}
Revenue stream id 24 realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_exchange_variable_revenue_usd %}
Revenue stream id 24 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__calculated_exchanged_variable_pct %}
Exchange variable revenue percentage applied by Deel (deducted from revenue realized)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__deel_card_fee_revenue %}
Revenue stream id ('2', '3', '4') realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__deel_card_fee_revenue_usd %}
Revenue stream id ('2', '3', '4') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__deel_card_fx_revenue %}
Revenue stream id ('13', '14') realized by deel
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__deel_card_fx_revenue_usd %}
Revenue stream id ('13', '14') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_platform_conversion_applied_rate %}
Rate applied by Deel (and showed to Contractor)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_platform_conversion_live_rate %}
Live rate considered by Deel before processing the withdrawal (mid market rate)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__calculated_deel_variable_fx_spread_pct %}
Variable Fx spread revenue percentage applied by Deel (deducted from revenue realized)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__final_withdrawal_amount %}
Amount to be received by contractor, in currency requested
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__final_withdrawal_amount_usd %}
Amount to be received by contractor, in currency requested
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_provider_fx_rate %}
Rate applied by the provider
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__total_cashout_lc %}
Total amount cashed out from Deel bank account after the withdrawal is processed
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__total_cashout_usd %}
Total amount cashed out from Deel bank account after the withdrawal is processed, in USD
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_conversion_live_rate %}
Live rate considered by Deel/TMS when the withdrawal is processed by provider
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_provider_fixed_fee %}
non-Fx Fee charged by Provider and communicated in TMS
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_provider_fixed_fee_usd %}
non-Fx Fee charged by Provider and communicated in TMS, in USD
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_provider_tax_fee %}
Tax fees charged by provider (so far, applicable to BRL and COP, for Dlocal)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_provider_tax_fee_usd %}
Tax fees charged by provider, in USD (so far, applicable to BRL and COP, for Dlocal)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__is_provider_running_fx_conversion %}
Boolean, True if the provider is requested to process a withdrawal under a currency different from the bank account
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_fx_spread_fee %}
Fx Spread Fee charged by provider, in USD (Applied Provider rate vs. Live Provider rate, if available, or vs. Live TMS rate)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__calculated_provider_variable_fx_spread_pct %}
Variable Fx spread fee percentage applied by Provider (deducted from fee charged)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__provider_fx_fee_diff_live_rate %}
Fx Impact caused by difference of live rates, TMS vs. Provider
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__impact_diff_rate_platform_vs_tms %}
Fx Impact caused by difference of live rates, Deel platform vs. TMS
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fintech_revenue_usd %}
Total Fintech revenue generated by Deel from the withdrawal, in USD
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fintech_cost_usd %}
Total Fintech cost charged by Provider for processing the withdrawal, in USD
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fintech_margin_usd %}
Total Fintech margin realized by Deel from the withdrawal (revenue - costs), in USD
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fintech_revenue_reconciliation_usd %}
Revenue reconciliation calculation, initial_withdrawal_amount_usd - final_withdrawal_amount_usd - fintech_revenue_usd. 
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__fintech_cost_reconciliation_usd %}
Cost reconciliation calculation, total_cashout_usd - final_withdrawal_amount_usd - fintech_cost_usd.
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__final_cash_gap_reconciliation_usd %}
Cash reconciliation of Fintech Margin vs. change in Deel balances (Contractor's balance and Deel bank account balance)
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_is_reconciled %}
Boolean, True if the TMS transaction related to the withdrawal is flagged 'reconciled'
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__is_internal_deel_contractor %}
Boolean, True if the withdrawal is requested by Deel internal contractor
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__is_deel_card %}
Boolean, True if the withdrawal payment method is deel_card
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__payment_created_at %}
Date of withdrawal, as per platfrom. It is null for Deel Card
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__withdrawal_created_at %}
Date of withdrawal, as per platfrom
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__withdrawal_paid_at %}
Date of withdrawal, as per platfrom. It is null for Deel Card
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__cards_transaction_created_at %}
Date of withdrawal, as per platfrom. It is only informed for Deel Card
{% enddocs %}

{% docs contractor_withdrawals_fintech_margin__tms_transaction_date %}
Date of withdrawal, as per TMS
{% enddocs %}

## contractor balances

{% docs contractor_balances__transaction_id %}
Unique key for model
{% enddocs %}

{% docs contractor_balances__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs contractor_balances__email %}
Contractor email
{% enddocs %}

{% docs contractor_balances__admin_link_to_profile %}
Admin url link to contractor profile
{% enddocs %}

{% docs contractor_balances__transaction_type %}
Type of the transaction, either pay-in or pay-out
{% enddocs %}

{% docs contractor_balances__transaction_subtype %}
Add more granularity for the transaction type. 
Pay-out: withdrawal or deel advance
Pay-in: invoice, deel advance or deel cards
{% enddocs %}

{% docs contractor_balances__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs contractor_balances__amount_local_currency %}
Transaction amount in local currency
{% enddocs %}

{% docs contractor_balances__amount_usd %}
Transaction amount in USD
{% enddocs %}

{% docs contractor_balances__cumulative_sum_amount_local_currency %}
Cumulative sum of the balance of a contractor profile for a specific currency
{% enddocs %}

{% docs contractor_balances__cumulative_sum_amount_usd %}
Cumulative sum of USD converted transactions of a contractor profile for a specific currency
{% enddocs %}

{% docs contractor_balances__negative_local_currency_balance_occurrence_counter %}
Counter of the occurrences of a negative balance within a local currency so far
{% enddocs %}

{% docs contractor_balances__consecutively_negative_balance_in_days %}
Number of consecutive days for which the local currency balance was uninterruptedly negative
{% enddocs %}

{% docs contractor_balances__blocked_for_days %}
How many days since the contractor profile has been blocked
{% enddocs %}

{% docs contractor_balances__is_current_balance %}
Boolean flag that is true if it's the latest cumulative sum of the balance of the contractor for a particular local currency
{% enddocs %}

{% docs contractor_balances__is_eod_balance %}
Boolean flag if the balance is the end of day balance, in case the contractor had multiple transactions on the same day.  
{% enddocs %}

{% docs contractor_balances__is_contractor_blocked %}
Blocked contractors can't access their accounts, sign contracts, add withdrawal methods etc., and they can't withdraw their funds
{% enddocs %}

{% docs contractor_balances__is_deel_internal %}
Boolean to flag if contractor_profile_id is internal [organization_name = 'Deel HQ']
{% enddocs %}

{% docs contractor_balances__has_currently_active_contract %}
Whether or not the contractor profile currently has an active contract
{% enddocs %}

{% docs contractor_balances__currently_active_contract_oids %}
List of contract oids pertaining to currently active contracts connected to the contractor
{% enddocs %}

{% docs contractor_balances__is_deel_shield %}
boolean to check if transaction is deel shield (invoice payment_method = 'internal')
{% enddocs %}

{% docs contractor_balances__is_early_payout_revenue %}
boolean to check if transaction is early payout revenue from fact_revenues
{% enddocs %}

{% docs contractor_balances__is_funding_transaction %}
boolean to check if contractor balance transaction is funding transaction 
{% enddocs %}

{% docs contractor_balances__is_deel_advance %}
boolean to check if transaction is deel_advance (pay-in or pay-out) 
{% enddocs %}

{% docs contractor_balances__is_payin_card %}
boolean to check if transaction is paired with fact_cards
{% enddocs %}

{% docs contractor_balances__is_payout_client_refund %}
boolean to check if transaction is paired with refund transaction invoice
{% enddocs %}

{% docs contractor_balances__is_paired_margin_model %}
boolean to check if transaction is paired with margin model
{% enddocs %}

{% docs contractor_balances__is_paired_transaction %}
boolean to check if transaction is_deel_shield or is_early_payout_revenue or is_funding_transaction or is_deel_advance or is_paired_margin_model
{% enddocs %}

{% docs contractor_balances__is_amount_consistent %}
boolean to check if amount is consistent. 
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance.
{% enddocs %}

{% docs fintech_margin_refund_payin__is_deel_internal %}
boolean to check if invoice organization_id is from deel (organization_id in (5230, 72564, 3536))
{% enddocs %}

{% docs contractor_balances__created_at %}
Timestamp when the transaction was created
{% enddocs %}

{% docs contractor_balances__profile_blocked_at %}
Timestamp when the contractor profile was blocked
{% enddocs %}

# fintech_payout_payslip

{% docs fintech_payout_payslip__payout_payslip_id %}
"PK"
{% enddocs %}

{% docs fintech_payout_payslip__base_salary %}
Payslip base salary
{% enddocs %}

{% docs fintech_payout_payslip__is_duplicate_payslip %}
Bool that indicates if payslip_id is duplicate in model
{% enddocs %}

{% docs fintech_payout_payslip__net_pay %}
Payslip netpay
{% enddocs %}

{% docs fintech_payout_payslip__payslip_tms_type %}
Indicates the data quality join between platform (payslip) and tms
{% enddocs %}

{% docs fintech_payout_payslip__payslip_created_at %}
"Payslip creation timestamp"
{% enddocs %}

{% docs fintech_payout_payslip__tms_created_at %}
"TMS creation timestamp"
{% enddocs %}

## contractor balances daily

{% docs contractor_balances_daily__contractor_balances_daily_id %}
Unique key for model
{% enddocs %}

{% docs contractor_balances_daily__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs contractor_balances_daily__last_initial_withdrawal_currency %}
Last withdrawal currency from fact_withdrawals
{% enddocs %}

{% docs contractor_balances__count_balance_days_type %}
Classify the daily balance in negative 30+ days, negative 0-29 days, positive 30+ days, positive 0-29 day, and zero
{% enddocs %}

{% docs contractor_balances_daily__balance_eod_usd %}
Contractor balance at the end of day
{% enddocs %}

{% docs contractor_balances_daily__count_positives_balance_days %}
Number of days with positive balances from the first positive balance
{% enddocs %}

{% docs contractor_balances_daily__count_negative_balance_days %}
Number of days with negative balances from the first negative balance
{% enddocs %}

{% docs contractor_balances_daily__is_last_day_month %}
boolean, true if balance_date is last day of month
{% enddocs %}

{% docs contractor_balances_daily__balance_date %}
Balance reference date
{% enddocs %}

## fintech_margin_failed_payin

{% docs fintech_margin_failed_payin__invoice_id %}
Invoice ID
{% enddocs %}

{% docs fintech_margin_failed_payin__amount_in_lc %}
transaction in value in local currency
{% enddocs %}

{% docs fintech_margin_failed_payin__amount_in_usd %}
transaction in value in USD currency
{% enddocs %}

{% docs fintech_margin_failed_payin__amount_out_lc %}
transaction out value in local currency
{% enddocs %}

{% docs fintech_margin_failed_payin__amount_out_usd %}
transaction out value in USD currency
{% enddocs %}

{% docs fintech_margin_failed_payin__cash_reconciliation_lc %}
net payment minus sum of fees
{% enddocs %}

{% docs fintech_margin_failed_payin__currency %}
payin currency
{% enddocs %}

{% docs fintech_margin_failed_payin__in_account %}
name of payin account
{% enddocs %}

{% docs fintech_margin_failed_payin__in_fixed_fee_lc %}
payin fixed fees
{% enddocs %}

{% docs fintech_margin_failed_payin__invoice_status %}
invoice status - failed or cancelled in this table
{% enddocs %}

{% docs fintech_margin_failed_payin__out_account %}
name of out account
{% enddocs %}

{% docs fintech_margin_failed_payin__out_fixed_fee_lc %}
out account fixed fees
{% enddocs %}

{% docs fintech_margin_failed_payin__tms_transaction_id_in %}
tms id for in account
{% enddocs %}

{% docs fintech_margin_failed_payin__tms_transaction_id_out %}
tms id for out account
{% enddocs %}

{% docs fintech_margin_failed_payin__total_cost_lc %}
sum of costs in local currency
{% enddocs %}

{% docs fintech_margin_failed_payin__total_cost_usd %}
payin total costs in USD
{% enddocs %}

{% docs fintech_margin_failed_payin__payin_created_at %}
date timestamp of transaction payin
{% enddocs %}

{% docs fintech_margin_failed_payin__payout_created_at %}
date timestamp of transaction payout
{% enddocs %}

## fintech_margin_refund_payin

{% docs fintech_margin_refund_payin__payin_refund_id %}
{% enddocs %}

{% docs fintech_margin_refund_payin__refund_source %}
client_balance, direct_refund or direct_refund_no_withdrawal
{% enddocs %}

{% docs fintech_margin_refund_payin__settlement_amount_usd %}
settlemente amount in usd
{% enddocs %}

{% docs fintech_margin_refund_payin__count_reconciliations %}
Count of reconciliations for each invoice_id
{% enddocs %}

{% docs fintech_margin_refund_payin__deel_fee_usd %}
deel fee in usd
{% enddocs %}

{% docs fintech_margin_refund_payin__fee_usd %}
fee in usd
{% enddocs %}

{% docs fintech_margin_refund_payin__fx_payin_spread %}
Revenue stream id 16 realized by deel
{% enddocs %}

{% docs fintech_margin_refund_payin__fx_payin_spread_usd %}
Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_revenue %}
Total Fintech revenue generated by Deel from the client payment
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_revenue_usd %}
Total Fintech revenue generated by Deel from the client payment, in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_revenue_reconciliation %}
check if the amount of the invoice can be bridged with its payment amount
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_revenue_reconciliation_usd %}
fintech revenue reconciliation, in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__total_fees %}
Total Fintech cost charged by Provider for processing the payment
{% enddocs %}

{% docs fintech_margin_refund_payin__total_fees_usd %}
Total Fintech cost charged by Provider for processing the payment, in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__tms_cashin %}
sum of money received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs fintech_margin_refund_payin__tms_cashin_usd %}
sum of money (Incoming) received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__tms_cashout %}
sum of money (Incoming)  received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs fintech_margin_refund_payin__tms_cashout_usd %}
sum of money (outgoing) received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__net_tms_cashout %}
sum of net money received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs fintech_margin_refund_payin__net_tms_cashout_usd %}
sum of net money received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_margin %}
Total Fintech margin realized by Deel from the client payment (revenue - costs)
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_margin_usd %}
Total Fintech margin realized by Deel from the client payment (revenue - costs), in USD
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_cost_reconciliation %}
check if the fintech cost (in LC) is the only bridge from the money sent by client to the money recorded in deel bank account
{% enddocs %}

{% docs fintech_margin_refund_payin__fintech_cost_reconciliation_usd %}
check if the fintech cost (in USD) is the only bridge from the money sent by client to the money recorded in deel bank account
{% enddocs %}

{% docs fintech_margin_refund_payin__is_paired_tms_transaction %}
Boolean to check if the payment could be paired with 1 or many TMS transactions
{% enddocs %}

{% docs fintech_margin_refund_payin__is_currency_consistent %}
Boolean to check if the payment currency (platform) corresponds to the currency (TMS) of the bank account receiving the payment
{% enddocs %}

{% docs fintech_margin_refund_payin__is_amount_consistent %}
Boolean to check if abs(payment_amount_usd + settlement_amount_usd - total_fees_usd) < 1
{% enddocs %}

{% docs fintech_margin_refund_payin__has_incoming_transaction %}
Checks if refund invoice has a incoming financial transaction
{% enddocs %}

{% docs fintech_margin_refund_payin__ %}
{% enddocs %}

## deposit_liabilities

{% docs deposit_liabilities__contract_id %}
"Numerical contract D from Deel platform"
{% enddocs %}

{% docs deposit_liabilities__contract_oid %}
"Hashed ID for the contract, used on Deel Platform."
{% enddocs %}

{% docs deposit_liabilities__invoice_id %}
"Invoice ID from deel public invoices"
{% enddocs %}

{% docs deposit_liabilities__organization_id %}
organization id
{% enddocs %}

{% docs deposit_liabilities__legal_entity_id %}
legal entity id
{% enddocs %}

{% docs deposit_liabilities__organization_name %}
organization name
{% enddocs %}

{% docs deposit_liabilities__legal_entity_name %}
legal entity name
{% enddocs %}

{% docs deposit_liabilities__contract_name %}
Contract name
{% enddocs %}

{% docs deposit_liabilities__contract_status %}
Status of contract
{% enddocs %}

{% docs deposit_liabilities__payment_currency %}
currency that the payment was made in
{% enddocs %}

{% docs deposit_liabilities__payment_amount %}
transactional amount of payment
{% enddocs %}

{% docs deposit_liabilities__invoice_amount %}
transactional value

For Shield refunds, this amount is the `total` we get from connecting the deposit invoice to the `public.shield_deposit_refunds` table. 
If this connection is not possible, then we assume the refund amount is the invoice amount on the deposit invoice.
{% enddocs %}

{% docs deposit_liabilities__deposit_currency %}
Payment currency of the contract

For Shield refunds, this currency is the `currency` we get from connecting the deposit invoice to the `public.shield_deposit_refunds` table. 
If this connection is not possible, then we assume the refund currency is the invoice currency on the deposit invoice.
{% enddocs %}

{% docs deposit_liabilities__transaction_type %}
"deposit of refund"
{% enddocs %}

{% docs deposit_liabilities__deposit_type %}
Null for refunds.
"standard" or "severance" for EOR deposits.
"standard" for Shield and GP deposits.
{% enddocs %}

{% docs deposit_liabilities__is_contract_refunded_off_platform %}
Whether or not the contract for the given deposit/refund was refunded off platform.

We currently only evaluate if EOR contracts are refunded off platform.
Shield contracts are not refunded off platform.
GP are refunded off platform, but we have plans to refund on platform. Thus, this field is `null` for GP to indicate the flag is not definitive.
{% enddocs %}

{% docs deposit_liabilities__is_money_received_at_missing %}
Whether or not money received at info is null.
Note, for EOR and GP, we use money received at as transacted_date.
{% enddocs %}

{% docs deposit_liabilities__type %}
"this will be helpful for downstream models - set to GP for all EOR related deposits and refunds"
{% enddocs %}

{% docs deposit_liabilities__transacted_date %}
"Date which is derived from money_received_at"
{% enddocs %}

{% docs deposit_liabilities__deposits_liability_key %}
"Surrogate key generated from contract_id and invoice_id"
{% enddocs %}

{% docs deposit_liabilities__invoice_amount_usd_todays_fx_rate %}
this field converts invoice amount to a USD amount by dividing todays USD rate for that specific currency
{% enddocs %}

{% docs deposit_liabilities__fx_rate %}
daily fx rate which is generated from int_forex model
{% enddocs %}
