# paid_search_keywords
{% docs marketing_deel_paid_search_keywords__date_campaign_keyword %}
Primary key for the model, consisting of: date, utm_source, campaign_id, keyword
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__traffic_date %}
The date on which there was traffic / cost on the keyword / campaign
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__utm_medium %}
The utm_medium of the channel (hard coded to 'paid-search')
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__utm_source %}
The utm_source of the channel (hard coded to 'bing' or 'google')
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__campaign_id %}
The campaign_id associated with the keyword
{% enddocs %}
  
{% docs marketing_deel_paid_search_keywords__keyword %}
The keyword searched for
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__primary_product_code %}
The primary product code of the product. Mapping done via seed (search_keywords_business_units_product_code_mapping)
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__business_unit %}
The business unit associated with the primary product code
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__cost %}
The marketing cost for the that keyword
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__num_impressions %}
The number of impressions for the keyword
{% enddocs %}

{% docs marketing_deel_paid_search_keywords__num_clicks %}
The number of clicks for the keyword
{% enddocs %}
