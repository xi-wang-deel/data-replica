# stg_deel_payments__payment

{% docs stg_deel_payments__payment__payment_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__payment__payment_request_id %}
ID of the related payment request
{% enddocs %}

{% docs stg_deel_payments__payment__client_ref %}
References:
* `public.transaction.id` and `public.withdrawal.internal_tx_id` (i.e. a transaction id)
* or `treasury.transfers.client_ref` when `payments.method.client_type = TREASURY_V1`
* or `payments_admin.payment_request_parts.request_id` when `payments.method.client_type = GP_V2`
{% enddocs %}

{% docs stg_deel_payments__payment__is_client_ref_numeric %}
Flags if the client ref is numeric or not, using regex.
{% enddocs %}

{% docs stg_deel_payments__payment__transaction_id %}
Column referencing public.transaction.id, this happens when client ref is a numeric column
{% enddocs %}

{% docs stg_deel_payments__payment__payment_client_ref %}
Column referencing public.transaction.id, this happens when client ref is an alphanumeric column
{% enddocs %}

{% docs stg_deel_payments__payment__provider_ref %}
An unique payment reference from one of the external providers. External provider transaction ref.
{% enddocs %}

{% docs stg_deel_payments__payment__beneficiary_swift %}
SWIFT beneficiary reference
{% enddocs %}

{% docs stg_deel_payments__payment__intermediary_swift %}
SWIFT intermediary reference
{% enddocs %}

{% docs stg_deel_payments__payment__method_id %}
References the method (from the payments.Method table) the payment was generated with.
{% enddocs %}

{% docs stg_deel_payments__payment__method_uuid %}
References the method (from the payments.Method table) the payment was generated with.
{% enddocs %}

{% docs stg_deel_payments__payment__paysend_global_id %}
UUID provided by Paysend and used for checking the status of the payment.
{% enddocs %}

{% docs stg_deel_payments__payment__jpm_ach_trace_id %}
A trace number is a 15-digit number used to track inbound and outbound ACH transfers.
{% enddocs %}

{% docs stg_deel_payments__payment__status %}
The status of the payment:
* NEW - The payment has been newly created. The payment provider was not called yet.
* PENDING - The payment provider has received the payout request but the payment hasn''t reached its destination yet. The providerRef is set.
* PROCESSING - The payment provider has received the payout request and is now being processed. Only for paypal.
* FAILED - The payment was attempted and failed. This is a terminal state.
* SUCCEEDED - The request has been attempted and was successful.
{% enddocs %}

{% docs stg_deel_payments__payment__provider %}
Represents the external PSP and API in which the payment was made. Examples: 'bts', 'coinbase', 'dlocal', 'jpmorgan', 'payoneer', 'paypal', 'paysend', 'revolut', 'wise'
{% enddocs %}

{% docs stg_deel_payments__payment__currency %}
The currency that the payment was made. Uses ISO-4217 format.
{% enddocs %}

{% docs stg_deel_payments__payment__to_currency %}
Payment fees currency
{% enddocs %}

{% docs stg_deel_payments__payment__fx_rate_currency %}
FX rate for the payment currency to payment fee currency (to_currency)
{% enddocs %}

{% docs stg_deel_payments__payment__settlement_currency %}
The currency that the payment settled in. Uses ISO-4217 format.
Currency Deel actually used for this transaction from Deel account.
{% enddocs %}

{% docs stg_deel_payments__payment__bank_data_currency %}
Bank data currency
{% enddocs %}

{% docs stg_deel_payments__payment__country %}
Country of payment
{% enddocs %}

{% docs stg_deel_payments__payment__legal_type %}
Legal type
{% enddocs %}

{% docs stg_deel_payments__payment__account_type %}
Account type
{% enddocs %}

{% docs stg_deel_payments__payment__payment_type %}
Payment type
{% enddocs %}

{% docs stg_deel_payments__payment__payment_method_aba %}
American banks association
{% enddocs %}

{% docs stg_deel_payments__payment__uetr %}
A Unique End-to-end Transaction Reference is a string of 36 unique characters featured in all payment instruction messages carried over SWIFT.
{% enddocs %}

{% docs stg_deel_payments__payment__amount %}
The amount of money to be transferred in the currency specified by the currency column. Payment amount.
{% enddocs %}

{% docs stg_deel_payments__payment__settlement_amount %}
The total amount that was charged to deel by the provider in the currency specified by the settlement_currency column.
Amount Deel actually used for this transaction from Deel account.
{% enddocs %}

{% docs stg_deel_payments__payment__fees_exchange_fixed %}
Fixed part of fee charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_exchange_variable %}
Variable part of fee charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_exchange_total %}
Variable and fixed part of fee charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_fx_spread %}
Spread charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_fixed %}
Total fixed fee from the provider
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_variable %}
Total variable fee from the provider
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_cost_transaction %}
Partial cost charged by bank/PSP to Deel
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_cross_border %}
Fee associated with cross border transactions
{% enddocs %}

{% docs stg_deel_payments__payment__fees_user_rate %}
Fx rate used by Deel to operate the transaction (post Fx spread)
{% enddocs %}

{% docs stg_deel_payments__payment__is_error %}
Whether or not the result is an error
{% enddocs %}

{% docs stg_deel_payments__payment__error_message %}
Reason for error
{% enddocs %}

{% docs stg_deel_payments__payment__is_wire %}
Is wire
{% enddocs %}

{% docs stg_deel_payments__payment__created_at %}
Timestamp of when the payment was created
{% enddocs %}

{% docs stg_deel_payments__payment__updated_at %}
Timestamp of when the payment was last updated
{% enddocs %}

{% docs stg_deel_payments__payment__result %}
JSON object with return data from provider payment attempt
{% enddocs %}

{% docs stg_deel_payments__payment__fees %}
JSON object with payment fees. Usually a payout will have 3 sets of fees:
Provider fees: Fees to reflect how much a provider charges deel to perform the payout, for some providers like wise provide an API to calculate the fees, however for the rest we use internal formulas to estimate this.
Exchange fees: Fees taken to perform an exchange between currencies, usually calculated from a flat fee + variable fee.
Fx fees: Usually hidden fees taken to mitigate exchange risk.

* `currency`: Transaction currency matching the `public.transaction.currency`
* `fxSpread`: Total amount in `Payment.fees.currency` to mitigate money exchange risk
* `exchangeFixed`: Total fixed fee in `Payment.fees.currency` taken as exchange fee
* `exchangeVariable`: Total variable fee in `Payment.fees.currency` taken as exchange fee 
* `exchangeTotal`: Sum of `exchangeVariable` + `exchangeFixed`
* `providerFixed`: Total fixed provider fee in `Payment.fees.currency` taken as provider fee
* `providerVariable`: Total variable provider fee in `Payment.fees.currency` taken as provider fee
* `providerTotal`: Sum of `providerFixed` + `providerVariable`
* `providerCostBilledUSD`: Equivalent of provider cost in USD
* `providerCostTransaction`: Equivalent of how much deel was charged for the transaction in `Payment.fees.currency`
{% enddocs %}

{% docs stg_deel_payments__payment__data %}
JSON object with payment details. i.e: address, account information
{% enddocs %}

{% docs stg_deel_payments__payment__exceeded_limits %}
JSON object with exceeded limit data. Exceeded limit is calculated from `PaymentLimits` table.
{% enddocs %}

{% docs stg_deel_payments__payment__manual_provider %}
Payment provider identifier that was used to send the money for this payment manually in the psp portal
{% enddocs %}

{% docs stg_deel_payments__payment__initiated_at %}
the date when the payment was initiated by API
{% enddocs %}

{% docs stg_deel_payments__payment__debtor_details %}
debtor details extracted from data json
{% enddocs %}

{% docs stg_deel_payments__manual_provider %}
Payment provider identifier that was used to send the money for this payment manually in the psp portal
{% enddocs %}
