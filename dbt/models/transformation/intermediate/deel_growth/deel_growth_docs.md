{% docs deel_marketing_int_salesforce_prospects__prospect_id %}
Hash of contact_id and lead_id, representing an individual who has connected with our marketing content in some way
{% enddocs %}

{% docs deel_marketing_int_salesforce_prospects__prospect_created_at %}
The time a prospect was created, whichever one is earlier of the created_at timestamps on the associated lead/contact
{% enddocs %}

{% docs deel_marketing_sales_prospects__marketing_qualified_at %}
The time the prospect was confirmed as marketing qualified (typically defined by a form-fill or other conversion
on Salesforce)
{% enddocs %}


{% docs deel_marketing_int_attribution_touchpoints__touched_at %}
The time the user was influenced by the campaign in question
{% enddocs %}

{% docs deel_marketing_int_attribution_touchpoints__touchpoint_id %}
Unique identifier for a touchpoint (the event of a prospect interacting with a marketing campaign)
{% enddocs %}

{% docs deel_marketing_int_attribution_touchpoints__touchpoint_source %}
'heap' for website sessions, 'salesforce' for on-site conversions tracked in Salesforce
{% enddocs %}

{% docs deel_marketing_int_attribution_touchpoints__downloads %}
Number of touchpoints that belong to a Download campaign ("Download" or "Guide" in the name, case insensitive), 
meaning the user has downloaded some content
{% enddocs %}


{% docs deel_marketing_int_attribution_prospects__heap_id %}
Unique identifier for a user in Heap, based on browser cookies
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__marketing_qualified %}
1 if the prospect has a marketing qualified timestamp
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__demo_booked %}
1 if the prospect has booked a demo
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__sales_working %}
1 if a prospect has reached Sales Working status
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__qualified_meeting %}
1 if the opportunity has had a qualified meeting, 0 if not
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__sales_qualified %}
1 if the opportunity has become sales qualified, 0 if not
{% enddocs %}

{% docs deel_marketing_int_salesforce_opportunities__closed_won_date %}
The date an opportunity was Closed Won
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__closed_won %}
1 if the opportunity was closed won, 0 if lost or still open
{% enddocs %}

{% docs deel_marketing_int_attribution__prospect_fifty_fifty_multiplier %}
0.5 for the first touch-point, and the last before reaching Marketing Qualified/Closed Won, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution__prospect_multiplier %}
Multiplier to be applied to prospect level conversions. We use a position decay attribution model:
- (1.0 * # touch-points) / touch-point rank position descending. First touch is doubled in weight
- Further documentation: https://support.innertrends.com/article/53-position-decay-attribution-model
{% enddocs %}

{% docs deel_marketing_int_attribution__opportunity_fifty_fifty_multiplier %}
0.5 for the first touch-point, and the last before reaching Marketing Qualified/Closed Won, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution__opportunity_multiplier %}
Multiplier to be applied to opportunity level conversions. We use a position decay attribution model:
- (1.0 * # touch-points) / touch-point rank position descending. First touch is doubled in weight
- Further documentation: https://support.innertrends.com/article/53-position-decay-attribution-model
{% enddocs %}

{% docs deel_marketing_int_attribution__days_since_last_touch %}
Number of days since the user's last touchpoint
{% enddocs %}


{% docs int_email_events__source %}
Source of email data, one of 'hubspot' / sendgrid
{% enddocs %}

{% docs int_email_events__event %}
Type of event related to an email, one of:
- Sent
- Delivered
- Opened
- Clicked
- Bounced
- Opted Out
- Marked Spam
{% enddocs %}

{% docs int_amplitude_sessions__session_date %}
The date when the session happened. If a session spanned across multiple dates, a new row will be introduced
{% enddocs %}

{% docs int_amplitude_sessions__session_started_at %}
The time of the first event in the session
{% enddocs %}

{% docs int_amplitude_sessions__session_completed_at %}
The time of the last event in the session. End of session is defined as 30 minutes of inactivity
{% enddocs %}

# int_salesforce_accounts_daily

{% docs int_salesforce_accounts_daily__account_owner_id %}
User ID of the account owner on the day in question
{% enddocs %}

{% docs int_salesforce_accounts_daily__account_onboarding_manager_id %}
User ID of the onboarding manager for the account on the day in question (partition_date = account_created_at::date 
for when the onboarding took place
{% enddocs %}

# int_salesforce_accounts_daily
{% docs int_salesforce_accounts_daily__account_date_id %}
Surrogate key for a combo of date + account ID
{% enddocs %}

{% docs int_partition_date %}
The date to get Salesforce object stats for
{% enddocs %}

{% docs int_salesforce_accounts_daily__account_id %}
Identifier for a Salesforce account
{% enddocs %}

{% docs int_salesforce_accounts_daily__organization_id %}
Organization ID connected to the Salesforce account in admin
{% enddocs %}
    
{% docs int_salesforce_accounts_daily__stage %}
Stage of a Salesforce account
{% enddocs %}   
 
{% docs int_salesforce_accounts_daily__first_account_owner_id %}
The account's first ever owner
{% enddocs %}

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

# int_salesforce_opportunity_revenue

{% docs int_salesforce_opportunity_revenue__opportunity_revenue_usd %}
Revenue attributed to the opportunity, based on fact_revenues. Note that that table is on organization level only, so
we estimate a share for the opportunities under each organization based on total_price in Opportunity Line Items. 
{% enddocs %}

# int_partnership_managers
{% docs int_partnership_managers__partnership_manager_id %}
The account owner's User ID if their department = 'Partnerships', otherwise the manager for the account's ref code
{% enddocs %}

{% docs int_partnership_managers__partnership_team_opportunity_id %}
The partnership opportunity associated with the account, if there is one
{% enddocs %}

{% docs int_partnership_managers__opportunity_team_partnership_manager_id %}
User ID of the team member with role 'Partner Manager' on the associated partnership opportunity, if there is one. 
Otherwise, the account owner ID if they have department = 'Partnerships', otherwise the manager for the account' ref 
code 
{% enddocs %}

{% docs int_partnership_managers__account_team_partnership_manager_id %}
User ID of the team member with role 'Partner Manager' on the account in question
{% enddocs %}

{% docs int_partnership_managers__true_partner_manager_id %}
Opportunity partnership manager ID if there is one, otherwise partnership manager ID for the account
{% enddocs %}

# int_salesforce_account_products

{% docs int_salesforce_account_products__new_business_sales_qualified_date %}
Date when the account first gets sales qualified for a new business opportunity for the product in question
{% enddocs %}

{% docs int_salesforce_account_products__new_business_closed_won_date %}
Date when a new business opportunity first was closed won for the product in question
{% enddocs %}

{% docs int_salesforce_account_products__upsell_sales_qualified_date %}
Date when the account first gets sales qualified for an upsell of the product in question (an existing business opportunity
for a product that is also included in earlier opportunities under the same account)
{% enddocs %}

{% docs int_salesforce_account_products__upsell_closed_won_date %}
Date when an upsell opportunity first gets closed won the product in question (an existing business opportunity
for a product that is also included in earlier opportunities under the same account)
{% enddocs %}

{% docs int_salesforce_account_products__cross_sell_sales_qualified_date %}
Date when the account first gets sales qualified for a cross-sell of the product in question (an existing business opportunity
for a product that is not included in earlier opportunities under the same account)
{% enddocs %}

{% docs int_salesforce_account_products__cross_sell_closed_won_date %}
Date when a cross-sell opportunity first gets closed won the product in question (an existing business opportunity
for a product that is not included in earlier opportunities under the same account)
{% enddocs %}
