# stg_deel_public__invoice_payments_transactions

{% docs stg_deel_public__invoice_payments_transactions__unique_key %}
Primary surrogate key, by combining invoice_id and payments_transaction_id
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__invoice_id %}
Foreign key. References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__payments_transaction_id %}
Foreign key. References public.transaction.id
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__amount %}
transaction amount
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions___fivetran_deleted %}
Whether or not the record has been (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__deleted_at %}
Timestamp when the record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}