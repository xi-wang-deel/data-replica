{% docs deel_public_withdrawal__id %}
Primary Key
{% enddocs %}

{% docs deel_public_withdrawal__automation_rule_id %}
Link to automation rule table
{% enddocs %}

{% docs deel_public_withdrawal__approval_required_reason %}
If approval is required, why
{% enddocs %}

{% docs deel_public_withdrawal__client_method %}
Link to client method table
{% enddocs %}

{% docs deel_public_withdrawal__created_at %}
{% enddocs %}

{% docs deel_public_withdrawal__deleted_at %}
{% enddocs %}

{% docs deel_public_withdrawal__internal_tx_id %}
Link to transaction table
{% enddocs %}

{% docs deel_public_withdrawal__payload %}
json of withdrawal info
{% enddocs %}

    {% docs deel_public_withdrawal__payload_account_number %}
    Withdrawal account number extracted from withdrawal payload json
    {% enddocs %}

    {% docs deel_public_withdrawal__payload_city %}
    Withdrawal address city
    {% enddocs %}

    {% docs deel_public_withdrawal__payload_country %}
    Withdrawal address country
    {% enddocs %}

    {% docs deel_public_withdrawal__payload_currency %}
    Withdrawal currency
    {% enddocs %}

    {% docs deel_public_withdrawal__payload_postcode %}
    Withdrawal address postcoee
    {% enddocs %}

    {% docs deel_public_withdrawal__payload_state %}
    Withdrawal address state
    {% enddocs %}

    {% docs deel_public_withdrawal__payload_type %}
    Type of payment extracted from json payload object
    {% enddocs %}

{% docs deel_public_withdrawal__paid_at %}
When the withdrawal was paid out
{% enddocs %}

{% docs deel_public_withdrawal__payment_method %}
'bank_transfer', 'coinbase', 'deel_card', 'eth', 'pay_pal', 'payoneer', 'revolut', 'transferwise'
{% enddocs %}

{% docs deel_public_withdrawal__purpose %}
'client_refund' or 'contractor_payment'
{% enddocs %}

{% docs deel_public_withdrawal__rates %}
json of conversion rates
{% enddocs %}

{% docs deel_public_withdrawal__reference %}
Text wihdrawal reference
{% enddocs %}

{% docs deel_public_withdrawal__revenue %}
Amount of revenue - revenue generated (manual field)
{% enddocs %}

{% docs deel_public_withdrawal__settlement_amount %}
Amount of sent money - Amount Deel actually used for this transaction from Deel account
{% enddocs %}

{% docs deel_public_withdrawal__settlement_currency %}
Currency used to pay for withdrawal - Currency Deel actually used for this transaction from Deel account
{% enddocs %}

{% docs deel_public_withdrawal__skip_fees %}
If the fees should be skipped in payment service
{% enddocs %}

{% docs deel_public_withdrawal__status %}
'cancelled', 'failed', 'paid', 'pending', 'processing'
{% enddocs %}

{% docs deel_public_withdrawal__tx_id %}
Link to transaction table or external transaction id ref
{% enddocs %}

{% docs deel_public_withdrawal__updated_at %}
{% enddocs %}

{% docs deel_public_withdrawal__used_psp %}
Used payment service provider - Transaction PSP if used
{% enddocs %}

{% docs deel_public_withdrawal__withdrawal_method %}
Link to withdrawal method table
{% enddocs %}

{% docs deel_public_withdrawal__payments_method_uuid %}
References method in payments service payment.method.uuid
{% enddocs %}


