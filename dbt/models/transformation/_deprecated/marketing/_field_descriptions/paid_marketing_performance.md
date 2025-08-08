

# paid_marketing_performance
{% docs marketing_deel_paid_marketing_performance__date_campaign_country_id %}
Hash of traffic_date, utm_source, utm_medium, campaign_name + iso_country_code_2, the grain of the 
paid_marketing_performance model
{% enddocs %}

{% docs marketing_deel_paid_marketing_performance__traffic_date %}
On the platform side: the date of an ad impression. On Deel's side: the date of a marketing touchpoint
{% enddocs %}

{% docs marketing_deel_paid_marketing_performance__utm_source %}
On the platform side: the source representing and ad network (e.g. google)
On Deel's side:
- Salesforce - doc("stg_salesforce_deel_campaign_members__utm_source")
- Amplitude - doc("stg_amplitude_events__utm_source")
{% enddocs %}

{% docs marketing_deel_paid_marketing_performance__utm_medium %}
On the platform side: the medium representing and ad network (e.g. paid-search)
On Deel's side:
- Salesforce - doc("stg_salesforce_deel_campaign_members__utm_medium")
- Amplitude - doc("stg_amplitude_events__utm_medium")
{% enddocs %}

{% docs marketing_deel_paid_marketing_performance__campaign_name %}
On the platform side: doc("deel_marketing_int_paid_platforms__campaign_name")
On Deel's side:
- Salesforce - doc("stg_salesforce_deel_campaign_members__utm_campaign")
- Amplitude - doc("stg_amplitude_events__utm_campaign")
{% enddocs %}

{% docs marketing_deel_paid_marketing_performance__iso_country_code_2 %}
On the platform side: doc("stg_paid_platforms__iso_country_code_2")
On Deel's side:
- Salesforce - 2 letter country code for a prospect, given when the lead/contact was created
- Amplitude - 2 letter country code of a session
{% enddocs %}

{% docs marketing_deel_paid_marketing_performance__num_prospects %}
Number of attributed prospects, using:
doc("deel_marketing_int_attribution__prospect_multiplier")
{% enddocs %}
