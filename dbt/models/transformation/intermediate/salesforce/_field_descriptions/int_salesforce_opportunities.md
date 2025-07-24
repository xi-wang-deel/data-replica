# int_salesforce_opportunities

{% docs int_salesforce_opportunity_revenue__pipeline_arr_generated %}
The sum of sales' ARR forecasts for all opportunities, regardless of stage (pre-qualification excluded) 
{% enddocs %}

{% docs int_salesforce_opportunity_revenue__pipeline_arr_open %}
The sum of sales' ARR forecasts for opportunities that are not Closed
{% enddocs %}

{% docs int_salesforce_opportunity_revenue__realized_revenue %}
Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the 
opportunity  
{% enddocs %}

{% docs int_salesforce_opportunities__estimated_sqo_arr_forecast %}
An estimate of Closed Won ARR based on historical SQO > Closed Won conversion rate (we use dates between 12 months ago 
and 4 months ago) multiplied by total pipeline generated
{% enddocs %}

{% docs deel_marketing_int_salesforce_opportunities__closed_won_date %}
The date an opportunity was Closed Won
{% enddocs %}

{% docs int_salesforce_opportunities__lifecycle_opportunity_type %}
Opportunity level information about what part of the customer's lifecycle the opportunity represents:
- New Business - Opportunity Type is 'New Business'
- Expansion - The account has had a previous opportunity with the same products as the line items in the current opportunity, but are not adding any new ones
- Cross-Sell - The account is adding on at least one new product that's not part of their previous opportunities
{% enddocs %}

{% docs int_salesforce_opportunities__is_superseding_quote %}
Flags if the order form is superseding the original one for the Account
{% enddocs %}

{% docs int_salesforce_opportunities__num_products %}
Number of primary products in total on all the opportunity's line items, excluding DHR
{% enddocs %}

{% docs int_salesforce_opportunities__is_multi_product %}
True if the opportunity's line items have more than one primary product, excluding DHR
{% enddocs %}

{% docs int_salesforce_opportunities__has_dhr %}
True if the opportunity has a dhr product on the opportunity_line_item
{% enddocs %}

{% docs int_salesforce_opportunities__has_quote %}
True if there is a quote connected to the opportunity, via opportunity_id
{% enddocs %}

{% docs int_salesforce_opportunities__opportunity_won_date %}
For order forms with deal_room_status = WON, the date that the order form was signed (fallback is opportunity_close_date)
For Closed Won opps without order forms, opportunity_close_date
{% enddocs %}

{% docs int_salesforce_opportunities__first_quote_approval_at %}
The first time the quote connected to the opportunity was approved
{% enddocs %}

{% docs int_salesforce_opportunities__last_quote_approval_at %}
The last time the quote connected to the opportunity was approved
{% enddocs %}

{% docs int_salesforce_opportunities__first_quote_approver %}
The first user who approved the quote connected to the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__last_quote_approver %}
The last user who approved the quote connected to the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_sqo %}
Number of days between the Sales Qualified Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_evaluation %}
Number of days between the Evaluation Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_proposal %}
Number of days between the Proposal / Negotiation Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_mutual_agreement %}
Number of days between the Mutual Agreement Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__days_in_onboarding %}
Number of days between the Onboarding Date and the Next Stage Date.
{% enddocs %}

{% docs int_salesforce_opportunities__is_winn_ai_opp %}
Boolean Field to determine if the opp is being enriched by WINN.AI
{% enddocs %}

{% docs int_salesforce_opportunities__closed_won_arr_ratio_last_month %}
For estimated ARR calculation - the closed won ARR for opportunities in the same group in the last month
{% enddocs %}

{% docs int_salesforce_opportunities__closed_arr_last_month %}
For estimated ARR calculation - the closed ARR for opportunities in the same group in the last month
{% enddocs %}

{% docs int_salesforce_opportunities__closed_won_arr_last_month %}
For estimated ARR calculation - the closed ARR ratio for opportunities in the same group in the last month
{% enddocs %}

{% docs int_salesforce_opportunities__estimated_arr_category %}
The category the opportunity falls under for estimated ARR calculation, based on opportunity type, deal size <> $3000, whether it has GP
{% enddocs %}
