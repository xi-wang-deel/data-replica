# rev_common_fields.md

{% docs rev_common_fields__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id 
{% enddocs %}

{% docs rev_common_fields__line_item_id %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}

{% docs rev_common_fields__revenue_stream_id %}
Identifier of a revenue stream 
{% enddocs %}

{% docs rev_common_fields__line_item_type %}
Always null once this revenue stream use the invoice itself as a source and not the invoice line item
{% enddocs %}
