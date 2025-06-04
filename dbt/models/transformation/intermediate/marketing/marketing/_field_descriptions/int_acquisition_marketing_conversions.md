# int_acquisition_marketing_conversions

{% docs int_acquisition_marketing_conversions__unique_key %}
Surrogate key of based on table's grain, unique identifier of the table
{% enddocs %}

{% docs int_acquisition_marketing_conversions__reporting_date %}
The date the activity happened, e.g. for Sales Qualified Opportunities the day when they got sales qualified, for advertising cost
the day when the clicks/impressions we paid for happened
{% enddocs %}

{% docs int_acquisition_marketing_conversions__traffic_source %}
The source that generated the traffic in question, e.g. a third party advertising tool or an ad network
{% enddocs %}

{% docs int_acquisition_marketing_conversions__prospects %}
Number of prospects with lifecycle status marked as `New`.
{% enddocs %}

{% docs int_acquisition_marketing_conversions__prospects_sales_ready %}
Number of prospects deemed as ready to be contacted by our sales team
{% enddocs %}

{% docs int_acquisition_marketing_conversions__prospects_sales_working %}
Number of prospects having been worked by our sales team
{% enddocs %}

{% docs int_acquisition_marketing_conversions__prospects_demo_occurred %}
Number of prospects that have had a demo with our sales team
{% enddocs %}

{% docs int_acquisition_marketing_conversions__prospects_demo_occurred_marketing_direct %}
Number of prospects that have had a demo with our sales team, only counting those with MQL reason = Website Direct Demo
{% enddocs %}

{% docs int_acquisition_marketing_conversions__prospects_demo_occurred_marketing_influenced %}
Number of prospects that have had a demo with our sales team, only counting those with MQL reason != Website Direct Demo
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_sales_qualified %}
Number of sales qualified opportunities
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_sales_qualified_marketing_direct %}
Number of sales qualified opportunities attributed to the Marketing horseman
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_closed_won %}
Number of closed won opportunities
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_closed_won_marketing_direct %}
Number of closed won opportunities attributed to the Marketing horseman
{% enddocs %}

{% docs int_acquisition_marketing_conversions__pipeline_mrr %}
Total $ Pipeline MRR generated
{% enddocs %}

{% docs int_acquisition_marketing_conversions__pipeline_mrr_marketing_direct %}
$ Pipeline MRR attributed to the Marketing horseman
{% enddocs %}

{% docs int_acquisition_marketing_conversions__estimated_arr_forecast %}
$ Estimated ARR, based on eMMR for the opportunity and recent win rate 
{% enddocs %}

{% docs int_acquisition_marketing_conversions__estimated_arr_forecast_marketing_direct %}
$ Estimated ARR attributed to the Marketing horseman, based on eMMR for the opportunity and recent win rate 
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_sales_qualified_for_total %}
Multiplier for total number of sales qualified opportunities across all products 
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_sales_qualified_marketing_direct_for_total %}
Multiplier for total number of sales qualified opportunities (Marketing Direct) across all products
{% enddocs %}

{% docs int_acquisition_marketing_conversions__opportunities_closed_won_marketing_direct_for_total %}
Multiplier for total number of closed won opportunities (Marketing Direct) across all products
{% enddocs %}
