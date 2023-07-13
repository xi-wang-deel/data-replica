{% docs deel_marketing_int_salesforce_prospects__prospect_id %}
Hash of contact_id and lead_id, representing an individual who has connected with our marketing content in some way
{% enddocs %}

{% docs deel_marketing_int_salesforce_prospects__prospect_created_at %}
The time a prospect was created, whichever one is earlier of the created_at timestamps on the associated lead/contact
{% enddocs %}

{% docs deel_marketing_int_salesforce_prospects__lead_source_type %}
Category of lead sources:
- Inbound 
- Outbound
- Partner
- Other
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

{% docs deel_marketing_int_attribution_prospects__touchpoint_category %}
- `Only Touch - Heap` when the prospect only has one touch, coming from Heap
- `Only Touch - Salesforce` when the prospect only has one touch, coming from Salesforce
- `Awareness` when it's a user's first tracked interaction with Deel
- `Conversion Touch` when the user generates a conversion tracked in Salesforce (demo/trial)
- `Consideration Touch` when the user performes a form-fill tracked on Salesforce (except demo/trial)
- `Reactivation` when it's the user's first interaction after being inactive for >7 days
- `Consideration Session` a session from a user who has filled out a form on our website in the past
- `Engagement Session` a session from a user who has seen our website before but not filled out a form
{% enddocs %}


{% docs deel_marketing_int_attribution_opportunities__sales_qualified %}
1 if the opportunity has become sales qualified, 0 if not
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

{% docs deel_marketing_int_attribution__sf_campaign_id %}
Identifier of a campaign on Salesforce (i.e. set up on Salesforce and stored in the Campaign object, i.e. not an ad 
campaign sent in the URL)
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

