{% docs deel_marketing_int_new_business_attribution__unique_key %}
Surrogate key of touchpoint_id, account_id and primary_product, unque identifier for our new business attribution model
{% enddocs %}

{% docs int_new_business_attribution__accounts_marketing_qualified %}
The number of accounts with at least one marketing qualified contact 
{% enddocs %}

{% docs int_new_business_attribution__accounts_demo_occurred %}
The number of accounts with at least one demo occurred contact 
{% enddocs %}

{% docs int_new_business_attribution__accounts_sales_ready %}
The number of accounts with at least one sales ready contact 
{% enddocs %}

{% docs int_new_business_attribution__accounts_sales_working %}
The number of accounts with at least one sales working contact 
{% enddocs %}

{% docs int_new_business_attribution__pipeline_arr_generated %}
Total attributed $ pipeline (ARR forecast for all closed + closed opportunities)
{% enddocs %}

{% docs int_new_business_attribution__estimated_arr_forecast %}
Estimation of Attributed $ Closed Won ARR forecast based on # SQO, last 30 day win rate + deal size
{% enddocs %}

{% docs int_new_business_attribution__closed_won_arr %}
Attributed $ Closed Won ARR
{% enddocs %}

{% docs int_new_business_attribution__first_contact_created_at %}
Timestamp when the account's first contact was created 
{% enddocs %}

{% docs int_new_business_attribution__last_new_business_opportunity_created_at %}
Timestamp when the account's latest New Business opportunity was created. Note: Using last opportunity instead of the first
ensures that we will not cut off relevant touchpoints due to historic opps that were closed lost
{% enddocs %}

{% docs int_new_business_attribution__first_sales_qualified_date %}
Timestamp when the account's first sales qualified opportunity was created
{% enddocs %}

{% docs int_new_business_attribution__product_account_multiplier %}
1 / number of product line items for new business opportunities under the account in question, used to be able to sum 
non-additive metrics in our account level attribution models
{% enddocs %}

{% docs int_new_business_attribution__account_multiplier %}
% of accounts attributed to the touchpoint in question, according to an even touch attribution model (i.e. all an account's 
touchpoints will get the same share, so 1 / # touchpoints)
{% enddocs %}

{% docs int_new_business_attribution__marketing_program %}
The program the marketing campaign belongs to, see https://docs.google.com/spreadsheets/d/1h0k6xhrMPNZnaJ1224e5o0F6zC1OnvtUlVo7Efidl3w/edit?gid=1488863523#gid=1488863523
{% enddocs %}

{% docs int_new_business_attribution__marketing_team %}
The team owning the budget for the campaign, e.g. "Paid"
{% enddocs %}

{% docs int_new_business_attribution__funnel_stage %}
Lifecycle stage the campaign is targeting, e.g. "awareness", "conversion"
{% enddocs %}
