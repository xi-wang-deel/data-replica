# int_gong_call_speakers

{% docs int_gong_call_speakers__user_id %}
The Gong user Id of the speaker on the call. We only include speakers who have a user Id within Gong in this table. 
{% enddocs %}

{% docs int_gong_call_speakers__sales_role %}
The salesforce user role (AE, GWC, SDR or null) this is used to determine if the speaker on the call is a sales rep or not. We count AE & GWC as sales reps in this case. 
{% enddocs %}

{% docs int_gong_call_speakers__user_time_talking_seconds %}
The total amount of time this user spoke on the call
{% enddocs %}

{% docs int_gong_call_speakers__call_duration_in_seconds %}
The total amount of time the call lasted in seconds. This is calculated in the code, not a provided field. 
{% enddocs %}

{% docs int_gong_call_speakers__proportion_time_user_talking %}
The proportion of time this user spoke on the call vs total call time in seconds
{% enddocs %}

{% docs int_gong_call_speakers__role_mapping %}
Mapped as sales_user or non_sales_user. We use the sales_role from salesforce to determine this and it's used downstream to look at the proprotion of speaking time per sales/non sales speaker
{% enddocs %}

{% docs int_gong_call_speakers__user_role_speaking_rank %}
Ranking the amount of time each user speaks by their role. Needed to grab the primary speaker per sales/non sales role
{% enddocs %}

