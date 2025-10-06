# stg_deel_time_off__events

{% docs deel_time_off_events__time_off_event_id %}
Event table primary key
{% enddocs %}

{% docs deel_time_off_events__time_off_id %}
FK to "time_offs", the owner of this event
{% enddocs %}

{% docs deel_time_off_events__profile_id %}
'FK to "Profile", the one which this event refers to
{% enddocs %}

{% docs deel_time_off_events__policy_id %}
FK to "Policy", the one whose balance is affected by this event
{% enddocs %}

{% docs deel_time_off_events__uid %}
{% enddocs %}

{% docs deel_time_off_events__type %}
Event type that determines how this event impacts the policy balance
{% enddocs %}

{% docs deel_time_off_events__description %}
Description of event detail
{% enddocs %}

{% docs deel_time_off_events__tracking_period %}
First day of the tracking cycle
{% enddocs %}

{% docs deel_time_off_events__amount %}
The amount of tracking units this event impacts the policy balance
{% enddocs %}

{% docs deel_time_off_events__event_date %}
{% enddocs %}

{% docs deel_time_off_events__expiration_date %}
{% enddocs %}

{% docs deel_time_off_events__accrual_date %}
The date the accrual happened
{% enddocs %}

{% docs deel_time_off_events__created_at %}
Creation date for event
{% enddocs %}

{% docs deel_time_off_events__updated_at %}
Last updated at for event
{% enddocs %}