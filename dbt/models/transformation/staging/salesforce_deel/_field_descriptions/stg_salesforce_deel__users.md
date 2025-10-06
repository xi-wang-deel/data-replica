# stg_salesforce_deel__users

{% docs stg_salesforce_deel_users__user_id %}
Identifier of an internal user on Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_users__manager_id %}
ID of the user's manager
{% enddocs %}

{% docs stg_salesforce_deel_users__name %}
Name of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__username %}
Username of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__email %}
The user's Deel email address
{% enddocs %}

{% docs stg_salesforce_deel_users__title %}
The user's title
{% enddocs %}

{% docs stg_salesforce_deel_users__country %}
Country where the user is based
{% enddocs %}

{% docs stg_salesforce_deel_users__region %}
The sales region the user is supporting
{% enddocs %}

{% docs stg_salesforce_deel_users__sub_region %}
Sales subregion the user is supporting
{% enddocs %}

{% docs stg_salesforce_deel_users__region_tier %}
Tier of the user's region
{% enddocs %}

{% docs stg_salesforce_deel_users__deel_department %}
Internal department of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__sub_department %}
The user's sub-department
{% enddocs %}

{% docs stg_salesforce_deel_users__segment %}
Segment the user is supporting, mapped to SMB / MM / ENT. In case of multiple segments specified "no_business_unit_attributed" will be used 
{% enddocs %}

{% docs stg_salesforce_deel_users__sub_segment %}
Indicates the specific subcategory within the broader sales segment that the user is supporting (e.g., SMB I, SMB II, MM, ENT).  
{% enddocs %}

{% docs stg_salesforce_deel_users__sales_lead %}
Sales lead of the user's team
{% enddocs %}

{% docs stg_salesforce_deel_users__manager %}
Deprecated field for manager, mixes IDs and names. TODO: Clean up Looker content depending on this field and delete
{% enddocs %}

{% docs stg_salesforce_deel_users__seniority_level %}
The user's seniority level
{% enddocs %}

{% docs stg_salesforce_deel_users__role %}
The user's role in Deel
{% enddocs %}

{% docs stg_salesforce_deel_users__products %}
List of Products the user is supporting 
{% enddocs %}

{% docs stg_salesforce_deel_users__department %}
Internal department of the user
{% enddocs %}

{% docs stg_salesforce_deel_users__user_timezone %}
Internal department of the user, e.g. "America/Los_Angeles" 
{% enddocs %}

{% docs stg_salesforce_deel_users__hours_to_utc %}
Time diff in hours from a user's time zone and UTC (e.g. -7 for "America/Los_Angeles" )
{% enddocs %}

{% docs stg_salesforce_deel_users__user_created_at %}
Time when the user was created
{% enddocs %}

{% docs stg_salesforce_deel_users__is_manager %}
True if the user is currently a people manager
{% enddocs %}

{% docs stg_salesforce_deel_users__is_currently_active %}
True if the user is currently employed at Deel (for analysis of old cohorts we include past employees as well in our datasets)
{% enddocs %}

{% docs stg_salesforce_deel_users__user_last_modified_at %}
Time when the user was last modified in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_users__team %}
Team the user is in
{% enddocs %}

{% docs stg_salesforce_deel_users__sales_role %}
Mapping of different versions of roles to current sales teams (e.g. Account Executive > AE). Based on info from @Mario Benitez, long term we want to get this from Salesforce directly
{% enddocs %}

{% docs stg_salesforce_deel_users__segment_detailed %}
Original value of the user_sales_segment_c field in Salesforce (for alignment 'segment' applies mapping to SMB / MM / ENT)
{% enddocs %}

{% docs stg_salesforce_deel_users__role_group %}
Custom field to group roles into categories SDR, AE etc. for Qualifying Source Category logic
{% enddocs %}

{% docs stg_salesforce_deel_users__cs_role %}
Standardized classification of CS-related job titles based on the `title` field.
This field maps raw titles to consistent role categories such as 'csm', 'senior_csm', 'cs_director', etc., 
using keyword-based logic.
{% enddocs %}