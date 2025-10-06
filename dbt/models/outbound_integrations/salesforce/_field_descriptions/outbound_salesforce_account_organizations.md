# outbound_salesforce_account_organizations

{% docs outbound_salesforce_account_organizations__account_id %}
The account to sync the new organization_id to; either currently having a null org ID on Salesforce or one that clashes 
with the one the account is linked to in admin
{% enddocs %}

{% docs outbound_salesforce_account_organizations__organization_id %}
The organization that should be written to the account in question; the one the account is listed on in admin
{% enddocs %}

{% docs outbound_salesforce_account_organizations__old_account_id %}
Account ID in Salesforce that's currently linked to the organization ID being sent; this needs to be overwritten with null
to avoid the org being linked to multiple accounts, which is not allowed in Salesforce
{% enddocs %}
