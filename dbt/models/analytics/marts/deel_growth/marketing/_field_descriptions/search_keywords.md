


# search_keywords
{% docs marketing_deel_search_console__pk %}
Primary key for the model, consisting of: date, country, device, keyword, page, position
{% enddocs %}

{% docs marketing_deel_search_console__date %}
The date when a search happen (highest time-based granularity for this table)
{% enddocs %}

{% docs marketing_deel_search_console__country %}
The country when a search happened
{% enddocs %}

{% docs marketing_deel_search_console__position %}
The position at which Deel's search result was shown
{% enddocs %}

{% docs marketing_deel_search_console__keyword %}
The search term used
{% enddocs %}

{% docs marketing_deel_search_console__keyword_group %}
'deel' for navigational queries (containing the sub-string "deel"), 'other' for others
{% enddocs %}
  
{% docs marketing_deel_search_console__page %}
Page where the search happened
{% enddocs %}

{% docs marketing_deel_search_console__impressions %}
Number of impressions the search term had on the day
{% enddocs %}

{% docs marketing_deel_search_console__clicks %}
Number of clicks the search term had on the day
{% enddocs %}
