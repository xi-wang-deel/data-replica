# int_paid_platforms

{% docs deel_marketing_int_paid_platforms__campaign_id %}
Identifier for an ad campaign where the concept exists, null otherwise. For Facebook Adset is used
{% enddocs %}

{% docs deel_marketing_int_paid_platforms__campaign_name %}
Identifier for an ad campaign where the concept exists. Special cases:
- For Facebook and Quora we use adset 
- For Capterra we map from Category on the platform to a handwritten list
- For Blind we use "line_item"
- For Quora we use ad group
- For Tiktok we use ad group
{% enddocs %}

{% docs int_paid_platforms__date_campaign_country_id %}
Surrogate key of date, source, medium, campaign join key (name or ID), ad name and country, to test uniqueness of the 
int_paid_platforms table 
{% enddocs %}

{% docs int_paid_platforms__budget_team %}
Which marketing subteam owns the budget of channel or campaign. Values: paid, event, international, lifecycle
{% enddocs %}

{% docs int_paid_platforms__platform_medium %}
The UTM medium of the paid platform, e.g. paid search, social, etc.
{% enddocs %}

{% docs int_paid_platforms__platform_source %}
The UTM source of the paid platform, e.g. google, facebook, etc.
{% enddocs %}

{% docs int_paid_platforms__campaign_join_key %}
The join key of the campaign.
{% enddocs %}

{% docs int_paid_platforms__campaign_name %}
The name of the campaign.
{% enddocs %}

{% docs int_paid_platforms__campaign_id %}
The ID of the campaign.
{% enddocs %}

{% docs int_paid_platforms__is_free_spend %}
Flag indicating whether the spend is free due to a partnership or gift from platform.
{% enddocs %}
