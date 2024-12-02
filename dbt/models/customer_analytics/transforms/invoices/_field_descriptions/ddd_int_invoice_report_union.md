# ddd_int_invoice_report_union

{% docs ddd_int_invoice_report_union__unique_key %}
Primary key for this table. Concat of item type and report_id.
{% enddocs %}

{% docs ddd_int_invoice_report_union__report_id %}
Unique key for the line item in the source table (ie service reports or hourly reports). It is not the unique key in this table
{% enddocs %}

{% docs ddd_int_invoice_report_union__report_public_id %}
Unique key for the line item, in alphanumeric format
{% enddocs %}

{% docs ddd_int_invoice_report_union__contract_id %}
Foreign key to the contract table, in oid form
{% enddocs %}

{% docs ddd_int_invoice_report_union__invoice_id %}
Foreign key to the related invoice
{% enddocs %}

{% docs ddd_int_invoice_report_union__type %}
Type of invoice line item
{% enddocs %}

{% docs ddd_int_invoice_report_union__description %}
Long form description of the line item
{% enddocs %}

{% docs ddd_int_invoice_report_union__amount %}
Monetary value of the line item in numeric format 
{% enddocs %}
