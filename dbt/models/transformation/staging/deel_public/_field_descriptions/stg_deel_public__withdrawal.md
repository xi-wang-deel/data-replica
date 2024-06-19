# stg_deel_public__withdrawal

{% docs stg_deel_public__withdrawal__withdrawal_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__withdrawal__automation_rule_id %}
Link to automation rule table
{% enddocs %}

{% docs stg_deel_public__withdrawal__transaction_id %}
Link to transaction table
{% enddocs %}

{% docs stg_deel_public__withdrawal__external_transaction_id %}
Link to transaction table or external transaction id ref
{% enddocs %}

{% docs stg_deel_public__withdrawal__withdrawal_method %}
Link to withdrawal method table
{% enddocs %}

{% docs stg_deel_public__withdrawal__client_method %}
Link to client method table
{% enddocs %}

{% docs stg_deel_public__withdrawal__account_number %}
Withdrawal account number
{% enddocs %}

{% docs stg_deel_public__withdrawal__payments_method_uuid %}
References method in payments service payment.method.uuid
{% enddocs %}

{% docs stg_deel_public__withdrawal__status %}
Withdrawal status: 'cancelled', 'failed', 'paid', 'pending', 'processing'
{% enddocs %}

{% docs stg_deel_public__withdrawal__reference %}
Text withdrawal reference
{% enddocs %}

{% docs stg_deel_public__withdrawal__payment_method %}
PAyment method: 'bank_transfer', 'coinbase', 'deel_card', 'eth', 'pay_pal', 'payoneer', 'revolut', 'transferwise'
{% enddocs %}

{% docs stg_deel_public__withdrawal__used_psp %}
Used payment service provider - Transaction PSP if used
{% enddocs %}

{% docs stg_deel_public__withdrawal__purpose %}
Withdrawal purpose: 'client_refund' or 'contractor_payment'
{% enddocs %}

{% docs stg_deel_public__withdrawal__approval_required_reason %}
If approval is required, why
{% enddocs %}

{% docs stg_deel_public__withdrawal__type %}
Type of payment
{% enddocs %}

{% docs stg_deel_public__withdrawal__city %}
Withdrawal address city
{% enddocs %}

{% docs stg_deel_public__withdrawal__state %}
Withdrawal address state
{% enddocs %}

{% docs stg_deel_public__withdrawal__post_code %}
Withdrawal address postal code
{% enddocs %}

{% docs stg_deel_public__withdrawal__country %}
Withdrawal address country
{% enddocs %}

{% docs stg_deel_public__withdrawal__currency %}
Withdrawal currency
{% enddocs %}

{% docs stg_deel_public__withdrawal__settlement_currency %}
Currency used to pay for withdrawal - Currency Deel actually used for this transaction from Deel account
{% enddocs %}

{% docs stg_deel_public__withdrawal__beneficiary_name %}
Name of the beneficiary of the withdrawal
{% enddocs %}

{% docs stg_deel_public__withdrawal__ict_card_brand %}
Brand of card used for instant_card_transfer (ict) payment method

VISA, MC (i.e. Mastercard), masked_card_number, null
masked_card_number is labelled when the card number that is ingested is masked/redacted, e.g. "**** **** **** 1234", and so we are unable to label otherwise.
{% enddocs %}

{% docs stg_deel_public__withdrawal__settlement_amount %}
Amount of sent money - Amount Deel actually used for this transaction from Deel account
{% enddocs %}

{% docs stg_deel_public__withdrawal__revenue %}
Amount of revenue - revenue generated (manual field)
{% enddocs %}

{% docs stg_deel_public__withdrawal__skip_fees %}
If the fees should be skipped in payment service
{% enddocs %}

{% docs stg_deel_public__withdrawal__paid_at %}
Timestamp when the withdrawal was paid out
{% enddocs %}

{% docs stg_deel_public__withdrawal__created_at %}
Timestamp when the withdrawal record was created
{% enddocs %}

{% docs stg_deel_public__withdrawal__updated_at %}
Timestamp when the withdrawal record was last updated
{% enddocs %}

{% docs stg_deel_public__withdrawal__payload %}
JSON of withdrawal info
{% enddocs %}

{% docs stg_deel_public__withdrawal__rates %}
JSON of conversion rates
{% enddocs %}