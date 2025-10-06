{% docs int_sessions_daily__unique_key %}
This is a unique md5 hash on date + session + product level
{% enddocs %}

{% docs int_sessions_daily__event_date %}
Date when the session happened
{% enddocs %}

{% docs int_sessions_daily__website_sessions %}
Number of sessions (sequences of events with at an interval of at least 30 minutes since the last events)
{% enddocs %}

{% docs int_sessions_daily__user_sessions %}
Number of sessions table for a logged-in user (user_id is filled in on Amplitude)
{% enddocs %}

{% docs int_sessions_daily__mobile_app_sessions %}
Number of sessions where event_area = Native (the session happens in our mobile app as opposed to our website)
{% enddocs %}

{% docs int_sessions_daily__demo_booked_sessions %}
Number of sessions where the user booked a demo
{% enddocs %}

{% docs int_sessions_daily__call_booked_sessions %}
Number of sessions where the user booked a call
{% enddocs %}

{% docs int_sessions_daily__resource_download_sessions %}
Number of sessions where the user downloaded a resource
{% enddocs %}

{% docs int_sessions_daily__num_events %}
Total number of events in website/app sessions
{% enddocs %}

{% docs int_sessions_daily__num_pages_viewed %}
Total number of website pages viewed
{% enddocs %}

