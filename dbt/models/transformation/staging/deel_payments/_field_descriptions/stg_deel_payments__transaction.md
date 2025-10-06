# stg_deel_payments__transaction

{% docs stg_deel_payments__transaction__payment_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__transaction__provider %}
Represents the external PSP and API in which the payment was made.
{% enddocs %}

{% docs stg_deel_payments__transaction__provider_ref %}
`SENSITIVE` An unique payment reference from one of the external providers.
{% enddocs %}

{% docs stg_deel_payments__transaction__type %}
Direction of a transaction. Can be either OUTGOING or INCOMING. Incoming transactions are used for client payments to reconcile bank transfers with root invoices, OUTGOING transactions can reflect payouts (withdrawals), manual/automated refunds or any payout made via the payment providers portals.
{% enddocs %}

{% docs stg_deel_payments__transaction__account %}
`SENSITIVE` Deel account number used for the specific provider
{% enddocs %}

{% docs stg_deel_payments__transaction__amount %}
The amount of money transferred in the currency specified by the currency column.
{% enddocs %}

{% docs stg_deel_payments__transaction__currency %}
The currency that the payment was made. Uses ISO-4217 format.
{% enddocs %}

{% docs stg_deel_payments__transaction__description %}
`SENSITIVE` Description of a transaction given by a PSP.
{% enddocs %}

{% docs stg_deel_payments__transaction__data %}
Json of transaction details, some useful keys include:
  - data -> 'narrativeText' ->> 'YOUR REF    '
  - data ->> 'transactionRef' as transaction_ref,
  - data -> 'bankReferenceSearchable' ->> 'searchValue'
  - data -> 'bankReferenceSearchable' ->> 'standardValue'
  - data -> 'customerReferenceSearchable' ->> 'searchValue'
  - data -> 'customerReferenceSearchable' ->> 'standardValue'
{% enddocs %}

{% docs stg_deel_payments__transaction__created_at %}
Timestamp when the transaction record was created
{% enddocs %}