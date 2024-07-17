## int_organization_gmv_daily

{% docs int_organization_gmv_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_gmv_daily__reporting_date %}
Day that the organization's GMV activity occurred, for GMV we report activity by the invoice issued_at value
{% enddocs %}

{% docs int_organization_gmv_daily__organization_id %}
Deel organization identifier, sourced from the teams object joining to invoice
{% enddocs %}

{% docs int_organization_gmv_daily__count_invoices %}
Number of invoices issued in a given day to an organization 
{% enddocs %}

{% docs int_organization_gmv_daily__count_invoices_paid %}
Number of paid invoices that were issued in a given day to an organization
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_amount_usd %}
Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_paid_amount_usd %}
Total amount of Gross Merchandise Value tied to paid invoices
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_processing_amount_usd %}
Total amount of Gross Merchandise Value tied to processing invoices
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_pending_amount_usd %}
Total amount of Gross Merchandise Value tied to pending invoices
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_open_amount_usd %}
Total amount of Gross Merchandise Value tied to open invoices
{% enddocs %}
