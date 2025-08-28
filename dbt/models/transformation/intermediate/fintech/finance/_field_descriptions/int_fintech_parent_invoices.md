## int_fintech_parent_invoices
{% docs int_fintech_parent_invoices__payin_id %}
surrogate key using invoice_id, client_profile_id, organization_id & financial_account_id
{% enddocs %}

{% docs int_fintech_parent_invoices__status %}
status of payment
{% enddocs %}

{% docs int_fintech_parent_invoices__type %}
payment or eor_deposit
{% enddocs %}

{% docs int_fintech_parent_invoices__currency %}
denomination of currency
{% enddocs %}

{% docs int_fintech_parent_invoices__client_payment_invoice_type %}
Type of the reconciliation. It has 4 options (i) one invoice one transaction (ii) one invoice many transactions (iii) many invoices one transaction, and (iv) not paired tms transaction
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_invoice_payment_status %}
Gives more granularity to the invoice_status, it uses the fintech_cost_reconciliation to define each new status. It Creates a new status for: fully paid, overpaid, major underpaid, underpaid and unpaid
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_invoice_payment_sub_status %}
Breakdown for the fintech_invoice_payment_status, it categorizes patterns in the fintech_cost_reconciliation_usd
It's divided in levels (3.1, 3.1.1) to enable a better clusterization of the fintech_invoice_payment_status  
{% enddocs %}

{% docs int_fintech_parent_invoices__deel_organization_type %}
Classify if organization_id is deel_internal, pay_group or deel_external
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_currency %}
denomination of currency paid in
{% enddocs %}

{% docs int_fintech_parent_invoices__name %}
treasury account name
{% enddocs %}

{% docs int_fintech_parent_invoices__account_currency %}
the accounts denomination of currency
{% enddocs %}

{% docs int_fintech_parent_invoices__reconciliation_approach %}
Indicate the method applied to link the invoice with TMS:
- platform_allocation: uses the int_invoice_payments_allocation as an intermediary table to determine the correct financial transaction amount.
- tms_only: links directly using the TMS deel_platform_type and deel_platform_id. 
{% enddocs %}

{% docs int_fintech_parent_invoices__amount %}
amount of pay in
{% enddocs %}

{% docs int_fintech_parent_invoices__amount_usd %}
amount of pay in in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_amount %}
dollar amount of pay in
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_amount_usd %}
dollar amount of pay in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__sum_child_invoice_amount %}
If applicable (invoice_is_parent_invoice = true), sum all child invoices
{% enddocs %}

{% docs int_fintech_parent_invoices__sum_child_invoice_amount_usd %}
sum_child_invoice_amount in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__fx_payin_spread %}
Revenue stream id 16 realized by deel
{% enddocs %}

{% docs int_fintech_parent_invoices__fx_payin_spread_usd %}
Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs int_fintech_parent_invoices__payin_provider_fixed_revenue %}
Revenue stream id 18 realized by deel
{% enddocs %}

{% docs int_fintech_parent_invoices__payin_provider_fixed_revenue_usd %}
Revenue stream id 18 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs int_fintech_parent_invoices__provider_variable_revenue %}
Revenue stream id 19 realized by deel
{% enddocs %}

{% docs int_fintech_parent_invoices__provider_variable_revenue_usd %}
Revenue stream id 19 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_fees_revenue %}
Revenue stream id 20 realized by deel
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_fees_revenue_usd %}
Revenue stream id 20 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs int_fintech_parent_invoices__late_payment_fee_revenue %}
Revenue stream id 76 realized by deel
{% enddocs %}

{% docs int_fintech_parent_invoices__late_payment_fee_revenue_usd %}
Revenue stream id 76 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs int_fintech_parent_invoices__netx_service_fee_revenue %}
Revenue stream id 112 realized by deel
{% enddocs %}

{% docs int_fintech_parent_invoices__netx_service_fee_revenue_usd %}
Revenue stream id 112 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs int_fintech_parent_invoices__shield_revenue %}
Shield revenue realized by deel in all child invoices included in the parent_invoice being paid. This not a Fintech revenue component, but comes as a bridge between amount and payment_amount
{% enddocs %}

{% docs int_fintech_parent_invoices__shield_revenue_usd %}
Shield revenue realized by deel, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_revenue %}
Total Fintech revenue generated by Deel from the client payment
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_revenue_usd %}
Total Fintech revenue generated by Deel from the client payment, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_fx_shield_revenue_usd %}
FX fintech revenue generated by deel shield (payment_method = internal) invoices. 
{% enddocs %}

{% docs int_fintech_parent_invoices__service_fees_revenue %}
Revenue stream id 29 realized by deel in all child invoices included in the parent_invoice being paid. This not a Fintech revenue component, but comes as a bridge between amount and payment_amount
{% enddocs %}

{% docs int_fintech_parent_invoices__service_fees_revenue_usd %}
Revenue stream id 29 realized by deel, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__tms_fees %}
Total Fintech (TMS) cost charged by Provider for processing the payment
{% enddocs %}

{% docs int_fintech_parent_invoices__tms_fees_usd %}
Total Fintech cost (TMS) charged by Provider for processing the payment, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__has_outgoing_tms_transaction %}
Flags if the invoice has any outgoing TMS transaction.
{% enddocs %}

{% docs int_fintech_parent_invoices__net_tms_cashin %}
sum of money received (net) in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs int_fintech_parent_invoices__net_tms_cashin_usd %}
sum of money received (net) in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__tms_cashout %}
sum of incoming money received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs int_fintech_parent_invoices__tms_cashout_usd %}
sum of incoming money received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__tms_cashin %}
sum of outgoing money received in Deel bank accounts following client payment of the invoice in question
{% enddocs %}

{% docs int_fintech_parent_invoices__tms_cashin_usd %}
sum of outgoing money received in Deel bank accounts following client payment of the invoice in question, in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__outstanding_balance_payment %}
Outstanding amount to be paid in the next invoice 
{% enddocs %}

{% docs int_fintech_parent_invoices__outstanding_balance_payment_usd %}
Outstanding amount in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_from_client_balance %}
Invoice payment amount from client balance type in ('PAYMENT')
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_from_client_balance_usd %}
payment_from_client_balance_usd in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__overpayment_from_client_balance %}
Invoice payment amount from client balance type in ('OVERPAYMENT') 
{% enddocs %}

{% docs int_fintech_parent_invoices__overpayment_from_client_balance_usd %}
overpayment_from_client_balance in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__eor_funding_from_client_balance %}
Invoice payment amount from client balance type in ('EOR_FUNDING_PAY_OUT') 
{% enddocs %}

{% docs int_fintech_parent_invoices__eor_funding_from_client_balance_usd %}
Invoice payment amount from client balance type in ('EOR_FUNDING_PAY_OUT') 
{% enddocs %}

{% docs int_fintech_parent_invoices__fee_credit_applied %}
Credit amount applied to the invoice
{% enddocs %}

{% docs int_fintech_parent_invoices__fee_credit_applied_usd %}
fee_credit_applied in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__deel_fee %}
Deel fee in local currency
{% enddocs %}

{% docs int_fintech_parent_invoices__deel_fee_usd %}
Deel fee in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__adjustment_usd %}
extra amount adjustment in usd
{% enddocs %}

{% docs int_fintech_parent_invoices__invoice_fx_rate %}
FX rate, calculated as the ratio between the payment amount in usd and in lc
{% enddocs %}

{% docs int_fintech_parent_invoices__net_payment_amount %}
Net amount the client paid: payment_amount + payment_from_client_balance + overpayment_from_client_balance_usd - fee_credit_applied_usd  
{% enddocs %}

{% docs int_fintech_parent_invoices__net_payment_amount_usd %}
net_payment_amount_usd in usd 
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_margin %}
Total Fintech margin realized by Deel from the client payment (revenue - costs)
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_margin_usd %}
Total Fintech margin realized by Deel from the client payment (revenue - costs), in USD
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_cost_reconciliation %}
check if the fintech cost (in LC) is the only bridge from the money sent by client to the money recorded in deel bank account
{% enddocs %}

{% docs int_fintech_parent_invoices__fintech_cost_reconciliation_usd %}
check if the fintech cost (in USD) is the only bridge from the money sent by client to the money recorded in deel bank account
{% enddocs %}

{% docs int_fintech_parent_invoices__is_paired_tms_transaction %}
Boolean to check if the payment could be paired with 1 or many TMS transactions
{% enddocs %}

{% docs int_fintech_parent_invoices__is_currency_consistent %}
Boolean to check if the payment currency (platform) corresponds to the currency (TMS) of the bank account receiving the payment
{% enddocs %}

{% docs int_fintech_parent_invoices__is_parent_child_amount_consistent %}
Boolean to check if parent invoice amount = sum of child invoice amount. True if invoice is child invoice
{% enddocs %}

{% docs int_fintech_parent_invoices__is_amount_consistent %}
Boolean, true if fintech_invoice_payment_status = 'fully paid'
{% enddocs %}

{% docs int_fintech_parent_invoices__is_payment_with_client_balance %}
Boolean to check if the payin has been partially or fully paid with client balance
{% enddocs %}

{% docs int_fintech_parent_invoices__has_invoice_more_than_1_reconciliation %}
Boolean to check if invoice has more than 1 reconciliation
{% enddocs %}

{% docs int_fintech_parent_invoices__unique_invoice_filter %}
Keep only one invoice_id in the pay-in model.
This is used to keep GMV and revenue consistent in reports. 
{% enddocs %}

{% docs int_fintech_parent_invoices__issued_at %}
Invoice issue date, as per platform (given that we are listing parent_invoices, this date should be the date the payment is initiated by the client)
{% enddocs %}

{% docs int_fintech_parent_invoices__due_date %}
Invoice due date from as per platform
{% enddocs %}

{% docs int_fintech_parent_invoices__shield_invoice_paid_at %}
Date of payment, shield msa invoice. 
{% enddocs %}

{% docs int_fintech_parent_invoices__paid_at %}
Date of payment, as per platform
{% enddocs %}

{% docs int_fintech_parent_invoices__payment_method %}
Payment methods include client_balance, stripe_card, go_cardless, transferwise, mercury_wire, internal, pay_pal, coinbase, brex, bt_pay_pal, bank_transfer, bt_card, stripe_ach, stripe_bacs_debitgo_cardless_becs and stripe_sepa_debit
{% enddocs %}

{% docs int_fintech_parent_invoices__parent_child_amount_diff_usd %}
Amount difference between parent and child invoic in USD.
{% enddocs %}

{% docs int_fintech_parent_invoices__fivetran_synced %}
Timestamp of when the record was synced via Fivetran, from base_invoices
{% enddocs %}
