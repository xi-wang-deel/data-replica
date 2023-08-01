# general

{% docs stg_salesforce_deel__partition_date %}
For daily snapshot, at the end of the day when the snapshot was taken. Since we take the snapshot at the end of the day, 
objects created on the partition date itself will be included
{% enddocs %}

# stg_salesforce_deel__accounts

{% docs stg_salesforce_deel_accounts__account_id %}
Identifier for an account in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__organization_id %}
ID of an organization; a higher level entity above Salesforce account
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_owner_id %}
User ID of the account owner, mapping to Salesforce Users
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_onboarding_manager_id %}
User ID of the account's onboarding manager, mapping to Salesforce Users
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_alliance_manager_id %}
User ID of the account's alliance manager, mapping to Salesforce Users
{% enddocs %}

{% docs stg_salesforce_deel_accounts__record_type_id %}
Identifier of a record type
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_name %}
Name of an account in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_website %}
The company's website
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_billing_country_name %}
The name of the account's billing country
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_type %}
The type of partner associated with the account:
- Perk
- Reseller
- Referral
- P3 Program Referral
- Revenue Share
- Affiliate
{% enddocs %}

{% docs stg_salesforce_deel_accounts__partner_priority %}
Prioity of partner associated with the account, 1-3 or null
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_company_size %}
Employee count of the company, as registered on account level in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_industry %}
The industry the account's company is in
{% enddocs %}

{% docs stg_salesforce_deel_accounts__account_initial_mrr %}
The initial MRR agreed for the account when they became a customer of Deel
{% enddocs %}

{% docs stg_salesforce_deel_accounts__is_reseller %}
True if the account represents a re-seller
{% enddocs %}

{% docs stg_salesforce_deel_accounts__created_at %}
Time when the account was created
{% enddocs %}

# stg_salesforce_deel__users_daily

{% docs stg_salesforce_deel_users_daily__user_id %}
Identifier for a user (Deel employee) in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__name %}
The user's name
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__email %}
The user's email
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__title %}
The user's title
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__country %}
The user's country
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__region %}
The user's region (note: stamped when the user was created; regional definitions can change over time)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__sub_region %}
The user's sub_region (note: based on current value; regional definitions can change over time)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__deel_department %}
The user's department
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__sub_department %}
The users sub_department (note: currently utilized by CS team to distinguish between teams)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__segment %}
The user's sales segment (note: based on current value; regional definitions can change over time)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__team %}
The user's current team
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__sales_lead %}
The lead of the user's current sales org
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__manager %}
The user's current manager
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__role %}
The user's current role
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__seniority_level %}
The user's current seniority level
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__products %}
The products the user is currently responsible (EG EOR/IC)
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__region_tier %}
The tier of the user's current region
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__is_manager %}
True if the user currently holds a managerial position
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__user_created_at %}
The time when the user was created
{% enddocs %}

{% docs stg_salesforce_deel_users_daily__user_last_modified_at %}
The time when the user was last modified (eg team / region changed)
{% enddocs %}
