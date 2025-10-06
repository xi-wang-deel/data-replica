{% docs deel_payments_payment__id %}
Standard auto incrementing identifier.
{% enddocs %}

{% docs deel_payments_payment__amount %}
The amount of money to be transferred in the currency specified by the currency column. Payment amount.
{% enddocs %}

{% docs deel_payments_payment__fees %}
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

    {% docs deel_payments_payment__fees_currency %}
    Payment fees currency
    {% enddocs %}
    
    {% docs deel_payments_payment__fees_exchangeRate %}
    FX rate for the payment currency to payment fee currency (to_currency)
    {% enddocs %}

    {% docs deel_payments_payment__fees_fxSpread %}
    Spread charged by Deel (revenue)
    {% enddocs %}

    {% docs deel_payments_payment__fees_exchangeFixed %}
    Fixed part of fee charged by Deel (revenue)
    {% enddocs %}

    {% docs deel_payments_payment__fees_exchangeVariable %}
    Variable part of fee charged by Deel (revenue)
    {% enddocs %}

    {% docs deel_payments_payment__fees_exchangeTotal %}
    Variable and fixed part of fee charged by Deel (revenue)
    {% enddocs %}

    {% docs deel_payments_payment__fees_providerCostTransaction %}
    Partial cost charged by bank/PSP to Deel
    {% enddocs %}

    {% docs deel_payments_payment__fees_userRate %}
    Fx rate used by Deel to operate the transaction (post Fx spread)
    {% enddocs %}

{% docs deel_payments_payment__data %}
JSON object with payment details. i.e: address, account information
{% enddocs %}

    {% docs deel_payments_payment__data_address_country %}
    Country of payment
    {% enddocs %}

    {% docs deel_payments_payment__data_method_data_bic %}
    SWIFT beneficiary reference
    {% enddocs %}

    {% docs deel_payments_payment__data_method_data_int_bic %}
    SWIFT intermediary reference
    {% enddocs %}

    {% docs deel_payments_payment__data_method_data_bank_data_currency %}
    null
    {% enddocs %}

    {% docs deel_payments_payment__data_legal_type %}
    {% enddocs %}

    {% docs deel_payments_payment__data_method_data_account_type %}
    Account type
    {% enddocs %}

    {% docs deel_payments_payment__data_method_data_type %}
    Payment type
    {% enddocs %}

    {% docs deel_payments_payment__data_method_data_aba %}
    American banks association
    {% enddocs %}

{% docs deel_payments_payment__client_ref %}
References the transaction.id and withdrawal.internal_tx_id from public schema.
{% enddocs %}

{% docs deel_payments_payment__created_at %}
{% enddocs %}

{% docs deel_payments_payment__deleted_at %}
{% enddocs %}

{% docs deel_payments_payment__provider_ref %}
An unique payment reference from one of the external providers. External provider transaction ref.
{% enddocs %}

{% docs deel_payments_payment__settlement_currency %}
The currency that the payment settled in. Uses ISO-4217 format.
Currency Deel actually used for this transaction from Deel account.
{% enddocs %}

{% docs deel_payments_payment__result %}
JSON object with return data from provider payment attempt
{% enddocs %}

    {% docs deel_payments_payment__result_error_message %}
    Reason for error
    {% enddocs %}

    {% docs deel_payments_payment__result_is_error %}
    0/1 (should be True/False)
    {% enddocs %}

    {% docs deel_payments_payment__result_product_group_wire %}
    Is wire (True/False)
    {% enddocs %}

{% docs deel_payments_payment__updated_at %}
{% enddocs %}

{% docs deel_payments_payment__provider %}
Represents the external PSP and API in which the payment was made. Examples: 'bts', 'coinbase', 'dlocal', 'jpmorgan', 'payoneer', 'paypal', 'paysend', 'revolut', 'wise'
{% enddocs %}

{% docs deel_payments_payment__settlement_amount %}
The total amount that was charged to deel by the provider in the currency specified by the settlement_currency column.
Amount Deel actually used for this transaction from Deel account.
{% enddocs %}

{% docs deel_payments_payment__currency %}
The currency that the payment was made. Uses ISO-4217 format.
{% enddocs %}

{% docs deel_payments_payment__exceeded_limits %}
JSON object with exceeded limit data. Exceeded limit is calculated from `PaymentLimits` table.
{% enddocs %}

{% docs deel_payments_payment__status %}
The status of the payment:
* NEW - The payment has been newly created. The payment provider was not called yet.
* PENDING - The payment provider has received the payout request but the payment hasn''t reached its destination yet. The providerRef is set.
* PROCESSING - The payment provider has received the payout request and is now being processed. Only for paypal.
* FAILED - The payment was attempted and failed. This is a terminal state.
* SUCCEEDED - The request has been attempted and was successful.
{% enddocs %}

{% docs deel_payments_payment__method_id %}
References the method (from the payments.Method table) the payment was generated with.
{% enddocs %}

{% docs deel_payments_payment__method_uuid %}
References the method (from the payments.Method table) the payment was generated with.
{% enddocs %}

{% docs deel_payments_payment__paysend_global_id %}
UUID provided by Paysend and used for checking the status of the payment.
{% enddocs %}

{% docs deel_payments_payment__jpm_ach_trace_id %}
A trace number is a 15-digit number used to track inbound and outbound ACH transfers.
{% enddocs %}

{% docs deel_payments_payment__uetr %}
A Unique End-to-end Transaction Reference is a string of 36 unique characters featured in all payment instruction messages carried over SWIFT.
{% enddocs %}
