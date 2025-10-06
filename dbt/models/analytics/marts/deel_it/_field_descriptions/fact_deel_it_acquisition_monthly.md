# fact_deel_it_acquisition_monthly

{% docs fact_deel_it_acquisition_monthly__unique_key %}
Surrogate key generated using dbt_utils.generate_surrogate_key combining date_month, customer_acquisition_channel_l1, and metric_name. Ensures uniqueness across all records in the fact table.
{% enddocs %}

{% docs fact_deel_it_acquisition_monthly__date_month %}
First day of the month for which the metric is calculated. Used for time-based analysis and reporting. Truncated to month level for monthly aggregation.
{% enddocs %}

{% docs fact_deel_it_acquisition_monthly__customer_acquisition_channel_l1 %}
Top-level customer acquisition channel classification. Values include 'Inbound', 'Outbound', 'Partner', 'All Channels'. Used to segment acquisition performance by channel.
{% enddocs %}

{% docs fact_deel_it_acquisition_monthly__metric_name %}
Name of the acquisition metric being measured. Includes metrics like '1. Blended CAC (GBP)', '2. Cost Per MQL (GBP)', '3. MQL Count', '4. MQL Conversion', '5. SQL Count', '6. SQL Conversion', '7. Win Count', '8. Avg F3M TCV (GBP)', '9. Total F3M TCV (GBP)', '10. Avg F3M Registered Users', '11. Avg TCV Per Equipped User'.
{% enddocs %}

{% docs fact_deel_it_acquisition_monthly__metric_value %}
Actual measured value for the corresponding metric_name. Represents the performance value for the specific metric, channel, and time period combination.
{% enddocs %}
