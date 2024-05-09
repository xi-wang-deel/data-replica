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

{% docs salesforce_opportunities__partner_lead_source %}
Field used to register the partner ref code linked to the accounts/opportunities that works with partnerships.
{% enddocs %}

{% docs salesforce_opportunities__order_form %}
Boolean field that indicates if the prospect is willing to make an upfront commitment to pay for for up to 7 years.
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


# sales_activities_daily

{% docs sales_activities_daily__user_id %}
Identifier for a user (Deel employee) in Salesforce
{% enddocs %}

{% docs sales_activities_daily__closed_lost_arr_forecast %}
The sum of ARR forecasts for all closed lost opportunities
{% enddocs %}

{% docs sales_activities_daily__closed_won_arr_forecast %}
The sum of ARR forecasts for all closed won opportunities
{% enddocs %}

{% docs sales_activities_daily__quantity %}
The sum of quantity for the product in question, for all opportunities
{% enddocs %}

{% docs sales_activities_daily__total_price %}
The sum of unit price for the product in question, for all opportunities
{% enddocs %}

{% docs sales_activities_daily__num_calls %}
Total number of calls made, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_calls_answered %}
Total number of calls where duration is set, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_demos %}
Total number of demos, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_emails %}
Total number of demos, according to the Salesforce Task object
{% enddocs %}

{% docs sales_activities_daily__num_stage_opportunities %}
For each day, the number of opportunities the owner in question had in that stage. For example, 
num_evaluation_opportunities = 10 means that the opportunity owner for that row had 10 opportunities with stage_name = 
'Evaluation' on the day for that row
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_closed_lost %}
The number of opportunities that were Closed Lost, but Opportunity Close Date
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_closed_won %}
The number of opportunities that were Closed Won, but Opportunity Close Date
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_created %}
The number of opportunities created, by Opportunity Created At::Date
{% enddocs %}

{% docs sales_activities_daily__num_opportunities_sales_qualified %}
The number of opportunities that were qualified by our sales team, by Sales Qualified Date
{% enddocs %}

{% docs sales_activities_daily__realized_revenue %}
"Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the 
opportunity"
{% enddocs %}

{% docs sales_activities_daily__arr_pipeline %}
For each day, the sum of ARR for opportunities in that stage. For example, total_evaluation_arr_pipeline = 1000
means that the sum of ARR for all opportunities under the owner for that row where stage_name = 
'Evaluation' adds up to $1000
{% enddocs %}

{% docs sales_activities_daily__activity_date %}
"The date when the activity happened. Note: for Events, this is the date of the created_at timestamp, but the Task 
object has its own field (also called activity_date) which is used here, and can deviate from created_at"
{% enddocs %}

# salesforce_users
{% docs salesforce_users__manager_name %}
Name of the user's manager, based on manager_id in Salesforce
{% enddocs %}

# salesforce_opportunity_line_items
{% docs salesforce_opportunity_line_items__is_first_start_year %}
True if the year of the order form start date is the first for the opportunity the line item is for
{% enddocs %}

{% docs salesforce_opportunity_line_items__is_first_invoice_year %}
True if the year of the first_invoice_date is the first for the opportunity the line item is for
{% enddocs %}

# horseman_subregion_sqo_targets
{% docs horseman_subregion_sqo_targets__horseman_subregion_month_id %}
Primary key
{% enddocs %}
