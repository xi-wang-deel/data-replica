{% docs int_region_gtm_monthly__date %}
Month the GTM activity happened
{% enddocs %}

{% docs int_region_gtm_monthly__unique_key %}
This is a unique md5 hash for the grain of GTM monthly models (headcount, accounts, opportunities etc): 
- activity_month
- region
- sub_region
- segment
- business_unit
- primary_product_code
{% enddocs %}


{% docs int_region_gtm_monthly__reporting_month %}
Anchor month for reporting, e.g. Opportunity Close Date for opportunity_closed_ metrics
{% enddocs %}
