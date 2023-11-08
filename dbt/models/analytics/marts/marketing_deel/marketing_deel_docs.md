{% docs marketing_deel_emails__sent_at %}
The time an email was sent
{% enddocs %}

{% docs marketing_deel_emails__delivered_at %}
The time an email was delivered
{% enddocs %}

{% docs marketing_deel_emails__opened_at %}
The first time an email was opened
{% enddocs %}

{% docs marketing_deel_emails__clicked_at %}
The first time a link in an email was clicked
{% enddocs %}

{% docs marketing_deel_emails__bounced_at %}
The first time an email bounced
{% enddocs %}

{% docs marketing_deel_emails__opted_out_at %}
The first time a user opted out from being contacted from an email
{% enddocs %}

{% docs marketing_deel_emails__marked_spam_at %}
The first time a user marked an email as spam
{% enddocs %}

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

# salesforce_opportunities
{% docs salesforce_opportunities__opportunity_owner_id_opportunity_creation %}
User ID of the owner of the opportunity at the time it was created
{% enddocs %}

{% docs salesforce_opportunities__opportunity_main_contact_id_opportunity_creation %}
User ID of the main contact at the time of opportunity creation
{% enddocs %}

{% docs salesforce_opportunities__opportunity_sdr_owner_id_opportunity_creation %}
User ID of the SDR Owner at the time of opportunity creation
{% enddocs %}

{% docs salesforce_opportunities__total_arr_forecast %}
The total amount of forecasted revenue; any stage name
{% enddocs %}

{% docs salesforce_opportunities__open_pipeline %}
The amount of forecasted revenue that doesn't have one of the stage names 'Closed Won' or 'Closed Lost'
{% enddocs %}

{% docs salesforce_opportunities__closed_won_arr_forecast %}
The total amount of forecasted revenue for closed won opportunities
{% enddocs %}

{% docs salesforce_opportunities__closed_lost_arr_forecast %}
The total amount of forecasted revenue for closed lost opportunities
{% enddocs %}

# salesforce_accounts
{% docs salesforce_accounts__account_owner_id_current %}
User ID of the current account owner
{% enddocs %}

{% docs salesforce_accounts__account_owner_id_account_creation %}
User ID of the account owner at the time when the account was created
{% enddocs %}

# salesforce_activities
{% docs salesforce_activities__minutes_since_last_activity %}
The number of minutes since the previous activity on the same account
{% enddocs %}

{% docs salesforce_activities__is_past %}
True if the activity start time is in the past
{% enddocs %}

{% docs salesforce_activities__contact_id %}
User ID of the contact related to the activity
{% enddocs %}

# unsubscribe_list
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

# marketing_deel_paid_channels_targets

{% docs marketing_deel_paid_channels_targets__channel_month_id %}
Primary key
{% enddocs %}