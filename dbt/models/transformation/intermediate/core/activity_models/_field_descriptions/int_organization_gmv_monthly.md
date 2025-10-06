{% docs int_organization_gmv_monthly__unique_key %}
Unique id for a record. A surrogate key created from month, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_gmv_monthly__reporting_month %}
The month that the organization had GMV activity. For metrics with the by_issue_date prefix we use the Invoice Issued timestamp.
For metrics with the by_paid_date prefix we use the Invoice Paid At Timestamp.
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_amount_usd_by_issue_date %}
Total amount of Gross Merchandise Value tied to paid, pending, processing, and open invoices by issued at timestamp
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_paid_amount_usd_by_issue_date %}
Total amount of Gross Merchandise Value tied to paid invoices by issued at timestamp
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_processing_amount_usd_by_issue_date %}
Total amount of Gross Merchandise Value tied to processing invoices by issued at timestamp
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_pending_amount_usd_by_issue_date %}
Total amount of Gross Merchandise Value tied to pending invoices by issued at timestamp
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_open_amount_usd_by_issue_date %}
Total amount of Gross Merchandise Value tied to open invoices by issued at timestamp
{% enddocs %}


{% docs int_organization_gmv_monthly__gmv_amount_usd_by_paid_date %}
Total amount of Gross Merchandise Value tied to paid, processing invoices by paid at timestamp
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_paid_amount_usd_by_paid_date %}
Total amount of Gross Merchandise Value tied to paid invoices  by paid at timestamp
{% enddocs %}

{% docs int_organization_gmv_monthly__gmv_processing_amount_usd_by_paid_date %}
Total amount of Gross Merchandise Value tied to processing invoices  by paid at timestamp
{% enddocs %}
