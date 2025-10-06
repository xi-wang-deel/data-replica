# stg_payspace_s3__revenue_line_stats

{% docs stg_payspace_s3__revenue_line_stats__unique_key %}
Unique key for each row in the table
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__payspace_organization_id %}
Org ID for the Payspace Company Group ID field
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats_payspace_entity_id %}
Entity ID for the Payspace Company ID field
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__payspace_entity_name %}
Name of the Payspace customer entity
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__revenue_type %}
Categorical field indicating what kind of revenue the row is classified as. 4 possible options: Recurring, Once Off, Periodic, -.
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__line_item_description %}
Categorical field for line items. 85 possible values in our dataset
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__amount_local %}
Local amount of the revenue record
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__transaction_month %}
Month of record
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__is_main_payment_option %}
Boolean indicating whether the revenue record is the main payment record for the entity in that month. This is used to filter the Payslips metric to only include main cycles.
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__is_deposit %}
Boolean indicating whether the line item contains the keyword 'deposit' in the line item description manual field.
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__payslips_billed %}
Indicates number of payslips related to the revenue record
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__line_item_description_manual %}
Manual entry on the line item record for additional details about the line item.
{% enddocs %}

{% docs stg_payspace_s3__revenue_line_stats__ingested_at %}
Ingestion date from s3
{% enddocs %}
