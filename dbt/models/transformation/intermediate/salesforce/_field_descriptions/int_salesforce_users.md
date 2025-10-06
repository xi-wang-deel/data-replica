# int_salesforce_users

{% docs int_salesforce_users__manager_name %}
The name of the user's manager
{% enddocs %}

{% docs int_salesforce_users__manager_email %}
The Deel internal email address of the user's manager
{% enddocs %}

{% docs int_salesforce_users__access_email_chain %}
A list of the email addresses for all users in the user's managerial chain, including themselves. This can be used for 
access control, e.g. so each user only see info for accounts owned by themselves or their direct / indirect reports
{% enddocs %}
