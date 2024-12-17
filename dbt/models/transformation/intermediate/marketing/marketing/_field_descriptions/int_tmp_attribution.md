# int_tmp_attribution

{% docs int_tmp_attribution__unique_key %}
Surrogate key of touchpoint_id, account_id and primary_product, unque identifier for our new business attribution model
{% enddocs %}

{% docs int_tmp_attribution__opportunity_owner_sub_region %}
The sum of opportunities ARRs from opportunity line item
{% enddocs %}

{% docs int_tmp_attribution__opportunity_owner_segment %}
The sum of opportunities ARRs from opportunity line item
{% enddocs %}

{% docs int_tmp_attribution__opportunity_owner_region %}
The sum of opportunities ARRs from opportunity line item
{% enddocs %}

{% docs int_tmp_attribution__pipeline_arr_generated %}
The sum of opportunities ARRs from opportunity line item
{% enddocs %}

{% docs int_tmp_attribution__estimated_arr_forecast %}
Estimation of Attributed $ Closed Won ARR forecast based on # SQO, last 30 day win rate + deal size
{% enddocs %}

{% docs int_tmp_attribution__closed_won_arr %}
Attributed $ Closed Won ARR
{% enddocs %}

{% docs int_tmp_attribution__is_marketing_direct %}
Flag to identify whether the opportunity is qualified through direct marketing.
Defined as qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Product')
{% enddocs %}

{% docs int_tmp_attribution__is_marketing_influenced %}
Flag to identify whether the opportunity is qualified through marketing influence.
Defined as qualifying_source_category in ('Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo')
{% enddocs %}

{% docs int_tmp_attribution__sales_qualified %}
Flag to identify whether the opportunity is sales qualified.
{% enddocs %}

{% docs int_tmp_attribution__closed_won %}
Flag to identify whether the opportunity is closed won.
{% enddocs %}

{% docs int_tmp_attribution__qualifying_source_category %}
Qualifying source category of the opportunity e.g., Inbound Marketing Direct, Inbound Product
{% enddocs %}

{% docs int_tmp_attribution__sales_qualified_date %}
Timestamp when the opportunity becomes sales qualified
{% enddocs %}

{% docs int_tmp_attribution__opportunity_won_date %}
Timestamp when the opportunity is won
{% enddocs %}

{% docs int_tmp_attribution__product_opportunity_multiplier %}
1 / number of product line items of the opportunity, ensures an opportunity with multiple products is counted appropriately across product dimensions
{% enddocs %}

{% docs int_tmp_attribution__opportunity_multiplier %}
1 / number of touchpoints of the opportunity, ensures proportionally distribution of credit among all contributing touchpoints
{% enddocs %}

{% docs int_tmp_attribution__marketing_program %}
The program the marketing campaign belongs to, see https://docs.google.com/spreadsheets/d/1h0k6xhrMPNZnaJ1224e5o0F6zC1OnvtUlVo7Efidl3w/edit?gid=1488863523#gid=1488863523
{% enddocs %}

{% docs int_tmp_attribution__marketing_team %}
The team owning the budget for the campaign, e.g. "Paid"
{% enddocs %}

{% docs int_tmp_attribution__funnel_stage %}
Lifecycle stage the campaign is targeting, e.g. "awareness", "conversion"
{% enddocs %}
