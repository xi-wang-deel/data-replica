# stg_amplitude__events

{% docs stg_amplitude_events__event_uuid %}
Unique identifier for a row in the Amplitude events table (note: it also has an event_id but this is not unique)
{% enddocs %}

{% docs stg_amplitude_events__amplitude_id %}
Identifier for a user in Amplitude as we best know it. Might map to multiple devices
{% enddocs %}

{% docs stg_amplitude_events__device_id %}
Identifier for a user's device in Amplitude as we best know it. Based on cookie for web, device ID for mobile
{% enddocs %}

{% docs stg_amplitude_events__profile_uuid %}
Profile UUID from Deel's side, can be used to connect Amplitude sessions to Deel backend data using the uuid 
from dim_user and dim_profile model.
The change from profile_id to profile_uuid happened on December 6, 2023.
{% enddocs %}

{% docs stg_amplitude_events__user_uuid %}
Front-end User ID, if used it needs to be matched with the user_uuid from the dim_user model to match Deel backend data.
The change from user_id to user_uuid happened on December 6, 2023.
{% enddocs %}

{% docs stg_amplitude_events__user_id %}
Back-end User ID, can be used to connect Amplitude events or sessions to Deel backend data
{% enddocs %}

{% docs stg_amplitude_events__session_id %}
Important: contrary to the name, this is not an identifier for a session but rather the timestamp when the session 
started. Session data is not available in Amplitude's data exports. More info here: 
https://help.amplitude.com/hc/en-us/articles/115002323627-Track-sessions-in-Amplitude
{% enddocs %}

{% docs stg_amplitude_events___session_id %}
Coheres' session start timestamp
{% enddocs %}

{% docs stg_amplitude_events__country %}
The country where the event took place, fully written out
{% enddocs %}

{% docs stg_amplitude_events__region %}
The name of the region where the event took place
{% enddocs %}

{% docs stg_amplitude_events__city %}
The name of the city where the event took place
{% enddocs %}

{% docs stg_amplitude_events__event_type %}
Type of event, eg:
- Page View
- Navigation - Menu Clicked
- Upselling - Slide visualised
{% enddocs %}

{% docs stg_amplitude_events__account_type %}
The type of account the user is on:
- CONTRACTOR
- CLIENT
- EMPLOYEE
- EOR
- DIRECT_EMPLOYEE
- HRIS_DIRECT_EMPLOYEE
- ICP
- TAX_ADVISOR
- PEO_EMPLOYEE
{% enddocs %}

{% docs stg_amplitude_events__event_category %}
Category of the event, e.g. Click, Submit, View
{% enddocs %}

{% docs stg_amplitude_events__page_domain %}
The Deel domain from the page where the event occurred
{% enddocs %}

{% docs stg_amplitude_events__page_location %}
Where on the page the user took an action
{% enddocs %}

{% docs stg_amplitude_events__page_path %}
The URL path to the page where the event happened
{% enddocs %}

{% docs stg_amplitude_events__page_url %}
The full URL of the page where the event happened
{% enddocs %}

{% docs stg_amplitude_events__page_title %}
The title of the page obtained from the HTML document
{% enddocs %}

{% docs stg_amplitude_events__utm_source %}
UTM Source sent in the URL for the event. This is parsed from the page_url, so may be different for different events in the same session
{% enddocs %}

{% docs stg_amplitude_events__utm_medium %}
UTM Medium sent in the URL for the event. This is parsed from the page_url, so may be different for different events in the same session
{% enddocs %}

{% docs stg_amplitude_events__utm_campaign %}
UTM Campaign sent in the URL for the event. This is parsed from the page_url, so may be different for different events in the same session
{% enddocs %}

{% docs stg_amplitude_events__utm_content %}
UTM Content sent in the URL for the event. This is parsed from the page_url, so may be different for different events in the same session
{% enddocs %}

{% docs stg_amplitude_events__utm_term %}
UTM Term sent in the URL for the event. This is parsed from the page_url, so may be different for different events in the same session
{% enddocs %}

{% docs stg_amplitude_events__referrer %}
Referrer that drove the user to the page. This is parsed from the page_url, so may be different for different events in the same session
{% enddocs %}

{% docs stg_amplitude_events__account_id %}
Account ID the user is logged into at the time of the event
{% enddocs %}

{% docs stg_amplitude_events__is_deel_internal %}
True if the user is a Deel employee, False if not
{% enddocs %}

{% docs stg_amplitude_events__zendesk_ticket_id %}
The Zendesk ID related to the event, for CSAT events only
{% enddocs %}

{% docs stg_amplitude_events__response_value %}
CSAT response
{% enddocs %}

{% docs stg_amplitude_events__agent_name %}
Name of the agent responsible for a Zendesk ticket
{% enddocs %}

{% docs stg_amplitude_events__agent_id %}
ID of the agent responsible for a Zendesk ticket 
{% enddocs %}

{% docs stg_amplitude_events__agent_email %}
Email address of the agent responsible for a Zendesk ticket 
{% enddocs %}

{% docs stg_amplitude_events__prompt_type %}
Categorization of a CSAT event, eg "AGENT_CSAT_SCORE", "FOLLOW_UP_ANSWER_POSITIVE"
{% enddocs %}

{% docs stg_amplitude_events__article_name %}
The name of the blog post or article from Help & Resources and FAQ pages or from the Knowledge base.
{% enddocs %}

{% docs stg_amplitude_events__contract_oid %}
Unique contract id that is part of the Page URL for the events where this one is present.
{% enddocs %}

{% docs stg_amplitude_events__category %}
Categorization of Department receiveing the CSAT
{% enddocs %}

{% docs stg_amplitude_events__event_area %}
Categorization of Channel receiving the CSAT (chat, email, etc)
{% enddocs %}

{% docs stg_amplitude_events__event_action %}
Categorization of User action when receiving the CSAT questions
{% enddocs %}

{% docs stg_amplitude_events__event_at %}
The time the event took place, in UTC
{% enddocs %}

{% docs stg_amplitude_events__client_event_at %}
The time the event took place according to the user's device
{% enddocs %}

{% docs stg_amplitude_events__profile_id %}
This is the legacy integer profile_id which connects to the BE tables
{% enddocs %}

{% docs stg_amplitude_events__entity_id %}
Entity ID related to the event, which connects to the BE tables
{% enddocs %}

{% docs stg_amplitude_events__organic_medium %}
Mapping of organic referrer channel to medium.
{% enddocs %}

{% docs stg_amplitude_events__organic_source %}
Mapping of organic referrer channel to source.
{% enddocs %}

{% docs stg_amplitude_events__page_product %}
The code of primary products associated with the page.
{% enddocs %}

{% docs stg_amplitude_events__organization_id %}
Organization ID associated with the event.
{% enddocs %}

{% docs stg_amplitude_events__event_product %}
Product name associated with the event.
{% enddocs %}

{% docs stg_amplitude_events__contract_type %}
Contract type associated with the event.
{% enddocs %}

{% docs stg_amplitude_events__feature %}
Feature associated with the event.
{% enddocs %}

{% docs stg_amplitude_events__product %}
Product associated with the event.
{% enddocs %}

{% docs stg_amplitude_events__payroll_event_id %}
Payroll event id of the payroll cycle associate with the event.
{% enddocs %}

{% docs stg_amplitude_events__optimizely_experiment_id %}
ID of the Optimizely experiment.
{% enddocs %}

{% docs stg_amplitude_events__optimizely_variation_id %}
ID of the Optimizely variation shown within the experiment.
{% enddocs %}

{% docs stg_amplitude_events__optimizely_experiment_name %}
Name of the Optimizely experiment.
{% enddocs %}

{% docs stg_amplitude_events__optimizely_variation_name %}
Name of the Optimizely variation shown within the experiment.
{% enddocs %}

{% docs stg_amplitude_events__page_url_query %}
Key-value pair attached to the end of a URL to define specific content or actions based on the data being passed.
{% enddocs %}

{% docs stg_amplitude_events__report_name %}
The report name in the Custom Report page of the App
{% enddocs %}

{% docs stg_amplitude_events__report_id %}
The report id in the Custom Report page of the App
{% enddocs %}

{% docs stg_amplitude_events__dashboard_id %}
The dashboard id in the Custom Report page of the App
{% enddocs %}