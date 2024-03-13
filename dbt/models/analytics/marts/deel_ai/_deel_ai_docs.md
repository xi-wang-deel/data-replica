# fact_deel_ai_users_activity

{% docs fact_deel_ai_users_activity__is_active_today %}
Flag whether this user was active on a given day.
{% enddocs %}

{% docs fact_deel_ai_users_activity__is_active_l7_days %}
Flag whether this user was active within the last 7 days.
{% enddocs %}

{% docs fact_deel_ai_users_activity__is_active_l14_days %}
Flag whether this user was active within the last 14 days.
{% enddocs %}

{% docs fact_deel_ai_users_activity__is_active_l30_days %}
Flag whether this user was active within the last 30 days.
{% enddocs %}

# fact_deel_ai_conversations

{% docs fact_deel_ai_conversations__conversation_pk_id %}
Unique ID of the record 
{% enddocs %}

{% docs fact_deel_ai_conversations__user_category %}
User category who initiated the chat. // client, employee, internal, unknown (profile_type was added in Feb 2024 and there were no values before that. Unknown refers to a deel user could be an employee or client)
{% enddocs %}

{% docs fact_deel_ai_conversations__channel %}
Channel where the chat was conducted. // slack, zapier, app
{% enddocs %}