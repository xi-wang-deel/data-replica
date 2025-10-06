# int_gong_call_product_enriched

{% docs int_gong_call_product_enriched__opportunity_id %}
The opportunity ID is connected to the conversation by Gong. In this code we take the opportunity in the earliest stage only as this will give us an idea of when the call happens in the sales cycle. 
{% enddocs %}

{% docs int_gong_call_product_enriched__min_stage_name %}
The opportunity stage. If there are multiple opportunities associated with a call then it's the earliest stage. 
{% enddocs %}

{% docs int_gong_call_product_enriched__total_call_duration_minutes %}
Total call duration in minutes calculated from the start and end date
{% enddocs %}

{% docs int_gong_call_product_enriched__total_attendees %}
The total number of attendees on the call. We only include calls which have >1 and at least 1 non deel attendee (not a deel email address)
{% enddocs %}

{% docs int_gong_call_product_enriched__total_deel_attendees %}
All attendees with deel.com in their email adress
{% enddocs %}

{% docs int_gong_call_product_enriched__total_product_mentions %}
The sum of all mentions on the call under tracker names grouped into the primary product
{% enddocs %}

