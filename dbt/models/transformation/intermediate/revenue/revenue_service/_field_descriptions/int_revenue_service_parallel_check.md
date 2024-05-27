# int_revenue_service_parallel_check

{% docs int_revenue_service_parallel_check__revenue_unique_key %}
Primary key using invoice_id, revenue_stream_id and revenue date
{% enddocs %}

{% docs  int_revenue_service_parallel_check__revenue_stream_id %}
Revenue stream being checked between fact_revenues and revenue_service
{% enddocs %}

{% docs int_revenue_service_parallel_check__invoice_id %}
Invoice_id being checked between fact_revenues and revenue_service
{% enddocs %}

{% docs  int_revenue_service_parallel_check__revenue_date %}
Revenue date being checked between fact_revenues and revenue_service
{% enddocs %}

{% docs int_revenue_service_parallel_check__source %}
Source of this revenue. If the revenue shows in revenue service and fact_revenues it will show both, othersise will show 
where this revenue is coming from.
{% enddocs %}

{% docs  int_revenue_service_parallel_check__revenue_fr %}
Total amount of revenue in the fact revenues side 
{% enddocs %}

{% docs int_revenue_service_parallel_check__revenue_rs %}
Total amount of revenue in the revenue service side 
{% enddocs %}

{% docs int_revenue_service_parallel_check__revenue_delta %}
Difference in revenues from both side (fact revenues subtract revenue service)  
{% enddocs %}

{% docs  int_revenue_service_parallel_check__revenue_match %}
Boolean saying if revenue numbers match using a threshold of 5 cents since we might have slight difference due to fx rate
{% enddocs %}

{% docs  int_revenue_service_parallel_check__revenue_estimate %}
A singular field to estimate the revenue. Uses the fact revenues side first, but if that is missing, uses the revenue service side -- a loose assumption that fact revenues is correct  
{% enddocs %}