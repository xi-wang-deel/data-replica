{% docs int_marketing_campaigns__unique_key %}
Surrogate key of source, medium and campaign, unique identifier for our advertising campaigns
{% enddocs %}

{% docs int_marketing_campaigns__campaign_join_key %}
The field used to join different traffic sources to marketing_campaigns. This will match the entity sent as utm_campaign 
for each networks, either the name or ID of the campaign
{% enddocs %}
