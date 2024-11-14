{% docs int_marketing_campaigns__unique_key %}
Surrogate key of source, medium and campaign, unique identifier for our advertising campaigns
{% enddocs %}

{% docs int_marketing_campaigns__campaign_join_key %}
The field used to join different traffic sources to marketing_campaigns. This will match the entity sent as utm_campaign 
for each networks, either the name or ID of the campaign
{% enddocs %}

{% docs int_marketing_campaigns__marketing_team %}
The team owning the budget for the campaign, e.g. "Paid"
{% enddocs %}

{% docs int_marketing_campaigns__marketing_program %}
The program the marketing campaign belongs to, see https://docs.google.com/spreadsheets/d/1h0k6xhrMPNZnaJ1224e5o0F6zC1OnvtUlVo7Efidl3w/edit?gid=1488863523#gid=1488863523 
{% enddocs %}
