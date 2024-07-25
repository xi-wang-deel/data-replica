{% docs int_amplitude_sessions__session_date %}
The date when the session happened. If a session spanned across multiple dates, a new row will be introduced
{% enddocs %}

{% docs int_amplitude_sessions__session_started_at %}
The time of the first event in the session
{% enddocs %}

{% docs int_amplitude_sessions__session_completed_at %}
The time of the last event in the session. End of session is defined as 30 minutes of inactivity
{% enddocs %}

{% docs int_amplitude_sessions__session_date_id %}
Unique identifier for session + date + device in Amplitude
{% enddocs %}
