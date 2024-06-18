# stg_deel_public__invoices_payment_cycles

{% docs stg_deel_public__invoices_payment_cycles__unique_key %}
Primary surrogate key, by combining invoice id and payment cycle id
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles__invoice_id %}
Foreign key. References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles__payment_cycle_id %}
Foreign key. References public.payment_cycle.id
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles___fivetran_deleted %}
Whether or not the record is (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}