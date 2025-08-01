# time_off_activity

{% docs time_off_activity__id %}
"id of the profile that requested the time off"
{% enddocs %}

{% docs time_off_activity__organization_id %}
"FK to public.Organizations.id"
{% enddocs %}

{% docs time_off_activity__time_off_activity_id %}
"unique primary key"
{% enddocs %}

{% docs time_off_activity__time_off_id %}
"Id for each time off record in table"
{% enddocs %}

{% docs time_off_activity__org_churn_month %}
"the date at which the organization churned (regardless of whether they are active now), if null, the organization never churned"
{% enddocs %}

{% docs time_off_activity__requested_at %}
"Timestamp of when time off was requested by requestor"
{% enddocs %}

{% docs time_off_activity__spine_date %}
"rolling 90 day window"
{% enddocs %}

{% docs time_off_activity__active_on_day %}
"a boolean that indiciates if a time off request was made on that date"
{% enddocs %}

{% docs time_off_activity__active_on_90_following_days %}
"a boolean that indicates if a time off request was made on the spine date or within the following 90 days"
{% enddocs %}
