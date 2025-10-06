# unsubscribe_list

{% docs marketing_deel_unsubscribe_list__unique_key %}
Surrogate key combining email | channel | unsubscribe_time to uniquely identify a row
{% enddocs %}

{% docs marketing_deel_unsubscribe_list__email %}
Email address of a user who no longer wants to be contacted
{% enddocs %}

{% docs marketing_deel_unsubscribe_list__channel %}
The method / provider used for opting out of being contacted, e.g. sendgrid, hubspot
{% enddocs %}

{% docs marketing_deel_unsubscribe_list__unsubscribe_time %}
Timestamp when the user unsubscribed
{% enddocs %}

{% docs marketing_deel_unsubscribe_list__first_unsubscribe_time %}
The first time when the user unsubscribed (possibly via a different channel than the current row)
{% enddocs %}
