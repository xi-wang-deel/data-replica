# outbound_salesforce_referral

{% docs outbound_salesforce_referral__unique_key %}
Surrogate key of organization/account + date the referral is for
{% enddocs %}

{% docs outbound_salesforce_referral__referral_name %}
Name of the referral, to be registered as 'name' on Salesforce
{% enddocs %}

{% docs outbound_salesforce_referral__signal_names %}
Name(s) of the signals triggered, can be either one or a comma list
{% enddocs %}

{% docs outbound_salesforce_referral__count_signals %}
The number of signals triggered
{% enddocs %}

{% docs outbound_salesforce_referral__unit_details %}
List of profile IDs the referral pertains to 
{% enddocs %}

{% docs outbound_salesforce_referral__profile_email_list %}
List of profile emails the referral pertains to
{% enddocs %}

{% docs outbound_salesforce_referral__additional_details %}
Free text field with additional information relevant to the referral; for upsells, this comes from the 'details' property in Amplitude
{% enddocs %}

{% docs outbound_salesforce_referral__recommended_product %}
Product the user has shown an interest in, or might be interested in based on the org's signals
{% enddocs %}

{% docs outbound_salesforce_referral__created_at %}
Time the signal was collected on Snowflake / Amplitude
{% enddocs %}

{% docs outbound_salesforce_referral__updated_at %}
Time the row was added to the aggregated outbound model, can be used to extract rows accrued since the last sync to Salesforce 
{% enddocs %}

{% docs outbound_salesforce_referral__referral_type %}
Type of upsell to be stored in Salesforce. Hardcoded as "upsell" for all outbound referrals 
{% enddocs %}

{% docs outbound_salesforce_referral__stage %}
Stage of the referral, hardcoded as 'Submitted' as there's no way to set a default value in Salesforce itself 
{% enddocs %}

{% docs outbound_salesforce_referral__record_type_id %}
Dummy value required for Salesforce to process API requests
{% enddocs %}
