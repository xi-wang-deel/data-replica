# int_salesforce_accounts_daily

{% docs int_salesforce_accounts_daily__account_date_id %}
Surrogate key for a combo of date + account ID
{% enddocs %}

{% docs int_partition_date %}
The date to get Salesforce object stats for
{% enddocs %}

{% docs int_salesforce_accounts_daily__account_id %}
Identifier for a Salesforce account
{% enddocs %}

{% docs int_salesforce_accounts_daily__organization_id %}
Organization ID connected to the Salesforce account in admin
{% enddocs %}
    
{% docs int_salesforce_accounts_daily__stage %}
Stage of a Salesforce account
{% enddocs %}   
 
{% docs int_salesforce_accounts_daily__first_account_owner_id %}
The account's first ever owner
{% enddocs %}

{% docs int_salesforce_accounts_daily__account_owner_id %}
User ID of the account owner on the day in question
{% enddocs %}

{% docs int_salesforce_accounts_daily__account_onboarding_manager_id %}
User ID of the onboarding manager for the account on the day in question (partition_date = account_created_at::date 
for when the onboarding took place
{% enddocs %}

{% docs int_salesforce_accounts_daily__global_payroll_solutions_consultant_id %}
User ID of the GP Solutions Consultant for the account on the partition date
{% enddocs %}

{% docs int_salesforce_accounts_daily__hris_solutions_consultant_id %}
User ID of the HRIS Solutions Consultant for the account on the partition date
{% enddocs %}
