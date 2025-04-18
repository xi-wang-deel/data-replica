# outbound_salesforce_contact_admin

{% docs outbound_salesforce_contact_admin__unique_key %}
Unique key for a new contact to be added, surrogate of account_id + email address
{% enddocs %}

{% docs outbound_salesforce_contact_admin__contact_source %}
Source of the Contact created on Salesforce, 'Deel Admin - Organization Admin' if the user has role = 'ORGANIZATION_ADMIN';
'Deel Admin - Other' if not
{% enddocs %}

{% docs outbound_salesforce_contact_admin__status %}
Status of the new Contact to be created, hardcoded as 'Customer'
{% enddocs %}

{% docs outbound_salesforce_contact_admin__lead_source %}
Lead source of the new Contact to be created, hardcoded as 'Deel-Admin'
{% enddocs %}
