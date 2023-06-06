{% docs deel_marketing_int_salesforce_prospects__prospect_id %}
Hash of contact_id and lead_id, representing an individual who has connected with our marketing content in some way
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__touchpoint_id %}
Unique identifier for a touchpoint (the event of a prospect interacting with a marketing campaign)
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__heap_id %}
Unique identifier for a user in Heap, based on browser cookies
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__touchpoint_source %}
'heap' for website sessions, 'salesforce' for on-site conversions tracked in Salesforce
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__first_touch_multiplier %}
1.0 for the first touch-point in the chain of touchpoints, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__last_touch_multiplier %}
1.0 for the last touch-point in the chain of touchpoints, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__fifty_fifty_multiplier %}
0.5 for the first touch-point, and the last before reaching Marketing Qualified/Closed Won, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__position_decay_multiplier %}
(1.0 * # touch-points) / touch-point rank position descending
{% enddocs %}

{% docs deel_marketing_int_attribution_prospects__even_touch_multiplier %}
1.0 / # touch-points for each prospect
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

{% docs deel_marketing_int_attribution_prospects__prospect_created_at %}
The time a prospect was created, whichever one is earlier of the created_at timestamps on the associated lead/contact
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__sales_qualified %}
1 if the opportunity has become sales qualified, 0 if not
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__closed_won %}
1 if the opportunity was closed won, 0 if lost or still open
{% enddocs %}

{% docs deel_marketing_int_attribution_touchpoints__touched_at %}
The time the user was influenced by the campaign in question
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
