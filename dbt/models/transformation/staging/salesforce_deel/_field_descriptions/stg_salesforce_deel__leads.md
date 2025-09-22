# stg_salesforce_deel__leads

{% docs stg_salesforce_deel_leads__lead_id %}
Identifier for a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__converted_contact_id %}
Identifier for a contact in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__email %}
Email address of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__email_domain %}
The email domain of the email address of the contact
{% enddocs %}

{% docs stg_salesforce_deel_leads__name %}
Full name
{% enddocs %}

{% docs stg_salesforce_deel_leads__first_name %}
First name of the lead
{% enddocs %}

{% docs stg_salesforce_deel_leads__last_name %}
Last name of the lead
{% enddocs %}

{% docs stg_salesforce_deel_leads__title %}
The lead's title
{% enddocs %}

{% docs stg_salesforce_deel_leads__company %}
The lead's company
{% enddocs %}

{% docs stg_salesforce_deel_leads__industry %}
The industry of the lead's company
{% enddocs %}

{% docs stg_salesforce_deel_leads__country_name %}
The country of the lead, written out in lower case
{% enddocs %}

{% docs stg_salesforce_deel_leads__website %}
The company's website
{% enddocs %}

{% docs stg_salesforce_deel_leads__phone %}
The lead's phone number, if we have it
{% enddocs %}

{% docs stg_salesforce_deel_leads__mql_reason %}
Reason for a lead being given its marketing_qualified status
{% enddocs %}

{% docs stg_salesforce_deel_leads__mql_reason_details %}
Reason details for a lead being given its marketing_qualified status
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_params %}
Coalesce of utm_medium_c, utm_source_c, utm_campaign_c, utm_content_c, utm_term_c, utm_place_c from Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_campaign %}
UTM Campaign of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_medium %}
UTM Medium of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_source %}
UTM Source of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_content %}
UTM Content of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_term %}
UTM Term of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__utm_place %}
UTM Place of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__status %}

| Lead Status         | description                                               |
|---------------------|-----------------------------------------------------------|
| Qualified           | Lead is qualified to proceed as opportunity.              |
| Unqualified         | Lead is not qualified to proceed as opportunity.          |
| New                 | Lead is newly created.                                    |
| Interested          | Lead is interested in Deel product.                       |
| Working             | An agent is working on lead.                              |
| Nurture             | -                                                         |
| Bad Contact Info    | Agent couldn't reach to lead because of bad contact info. |
| Approaching         | Agent is approaching to the lead.                         |
| Unresponsive        | Lead is not responsive.                                   |
| Converted           | Lead is converted to opportunity.                         |
| Cold / Not Started  | Sales process is not started yet.                         |

{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_source_details %}
One of:
- Gated Content
- Salary Insights
- Referral
- EOR Comparison
- Standard
- Employee Cost Calculator v2
- Roots Self-Signup
- Partner Application
- Benefits Tool
- Calculator
- Madison Logic
{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_source_assets %}
Third level details of lead source
{% enddocs %}

{% docs stg_salesforce_deel_leads__products_of_interest %}
Product that the lead has shown interest in
{% enddocs %}

{% docs stg_salesforce_deel_leads__mql_product_category %}
The product listed on the event that led to the user being marketing qualified (e.g. the product a content piece is about)
{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_company_size %}
Number of employees in the lead's company, according to form input
{% enddocs %}

{% docs stg_salesforce_deel_leads__company_size_segment %}
Mapping from lead company size to SMB(1-200) / MM(201-2000) / ENT (2001+)
{% enddocs %}

{% docs stg_salesforce_deel_leads__hubspot_id %}
Hubspot identifier of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__owner_id %}
The owner of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_sdr_owner_id %}
The SDR owner of a lead in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__qualifying_sdr_id %}
User ID of the SDR who qualified the lead
{% enddocs %}

{% docs stg_salesforce_deel_leads__amplitude_session_id %}
Actually not a unique identifier for a user session; it's just the timestamp when the session started as an int,
strangely. Can be combined with device ID as a proxy for a website session
{% enddocs %}

{% docs stg_salesforce_deel_leads__amplitude_device_id %}
Identifier for a device in Amplitude
{% enddocs %}

{% docs stg_salesforce_deel_leads__heap_id %}
User Identifier in Heap (our old events tracking platform, before Amplitude)
{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_source %}
Used for identifying inbound vs outbound leads, with some detail
{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_source_category %}
Higher level lead source info, e.g. Inbound-Marketing
{% enddocs %}

{% docs stg_salesforce_deel_leads__organic_lead_source %}
We use lead source information to detect specific sources that can be used to fill in null touchpoints coming from
Salesforce; organic, self-signup, in-app
{% enddocs %}

{% docs stg_salesforce_deel_leads__partner_lead_source %}
Used for identifying leads originating from partners
{% enddocs %}

{% docs stg_salesforce_deel_leads__sub_status %}
The reason a lead was disqualified
{% enddocs %}

{% docs stg_salesforce_deel_leads__status_details %}
The detailed reason a lead was disqualified
{% enddocs %}

{% docs stg_salesforce_deel_leads__frontier_score %}
The score set by Frontier, on lead level
{% enddocs %}

{% docs stg_salesforce_deel_leads__num_scheduled_demos %}
The number of demos scheduled for the lead
{% enddocs %}

{% docs stg_salesforce_deel_leads__num_completed_demos %}
The number of demos the lead has completed
{% enddocs %}

{% docs stg_salesforce_deel_leads__lead_created_at %}
The time the lead was created
{% enddocs %}

{% docs stg_salesforce_deel_leads__marketing_engaged_date %}
The last date the lead reached marketing_engaged status (overwritten if it happens multiple times)
{% enddocs %}

{% docs stg_salesforce_deel_leads__marketing_qualified_at %}
The last time the lead reached marketing_qualified status (overwritten if it happens multiple times)
{% enddocs %}

{% docs stg_salesforce_deel_leads__sales_ready_date %}
The first time the lead reached sales_ready status - (Sales Ready means A or B graded MQLs)
It is casted as date because logic runs once a day
{% enddocs %}

{% docs stg_salesforce_deel_leads__sales_working_at %}
The last time the lead reached sales_accepted (sales_working) status (overwritten if it happens multiple times)
{% enddocs %}

{% docs stg_salesforce_deel_leads__first_demo_date %}
The date of the last demo, could be in the past or future.
Note:
- The name is misleading, it will not be the first in case of multiples
- This field is not considered reliable by Revops, first_demo_occurred_date is preferred
{% enddocs %}

{% docs stg_salesforce_deel_leads__last_activity_date %}
The date of last touch of sales team to contact. It can be call, meeting or email.
{% enddocs %}

{% docs stg_salesforce_deel_leads__first_demo_occurred_date %}
The date of the first demo for a lead, can't be altered manually on Salesforce. Entries will be deleted and updated
automatically if a demo is cancelled/rescheduled
{% enddocs %}

{% docs stg_salesforce_deel_leads__nurtured_at %}
The last time the lead reached nurture status (overwritten if it happens multiple times)
{% enddocs %}

{% docs stg_salesforce_deel_leads__is_no_show %}
True if the user has not showed up for a scheduled meeting
{% enddocs %}

{% docs stg_salesforce_deel_leads__is_do_not_contact %}
True if the user has opted out from being contacted at all
{% enddocs %}

{% docs stg_salesforce_deel_leads__has_opted_out_of_email %}
True if the user has opted out of being contacted by email
{% enddocs %}

{% docs stg_salesforce_deel_leads__meeting_type_booked %}
Meeting type that prospect booked on our website - it is stamped by Chilipiper/Cal.com widgets - 75% populated as inbound demo
{% enddocs %}

{% docs stg_salesforce_deel_leads__linkedin_url %}
URL to the user's LinkedIn profile
{% enddocs %}

{% docs stg_salesforce_deel_leads__cognism_id %}
Cognism Id of the lead
{% enddocs %}

{% docs stg_salesforce_deel_leads__sales_accepted_date %}
The date when the lead had its first activity with our sales team after being marketing qualified
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_department %}
Target field for enriched department on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_education %}
Target field for enriched education on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_hire_date %}
Target field for enriched start date (current role) on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_job_title %}
Target field for enriched job title on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_linkedin_url %}
Target field for enriched LinkedIn URL on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_location %}
Target field for enriched country on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_phone_number %}
Target field for enriched phone number on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_previous_company %}
Target field for enriched previous company on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_seniority %}
Target field for enriched seniority on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_skills %}
Target field for enriched list of skills on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__vendor_city %}
Target field for enriched city on Salesforce. Used for checking whether current value in the enrichment engine differs
from current value on the object in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_leads__mql_type %}
The type MQL indicating the whether Expansion, Cross-sell or New Logo.
{% enddocs %}

{% docs stg_salesforce_deel_leads__is_converted %}
True if the lead has been converted and not available in Salesforce app anymore.
{% enddocs %}

{% docs stg_salesforce_deel_leads__marketing_engaged_at %}
Timestamp of the last engagement prior to the prospect's last MQL date. Populated by the Snowflake Integration
{% enddocs %}

{% docs stg_salesforce_deel_leads__never_bounce_status %}
Status assigned by the NeverBounce tool for email validation:
- invalid
- unknown
- disposable
- valid
- catchall
{% enddocs %}

{% docs stg_salesforce_deel_leads__never_bounce_verified_at %}
Timestamp when the prospect was verified with the Neverbounce email validation tool
{% enddocs %}
