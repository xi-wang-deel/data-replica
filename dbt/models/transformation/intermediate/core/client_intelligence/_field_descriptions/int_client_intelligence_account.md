# int_client_intelligence_account

{% docs int_client_intelligence_account__last_activity_id_gwc_sdr %}
ID of the last activity (call, meeting, email) a contact of the account had with a GWC SDR
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_id_ae %}
ID of the last activity (call, meeting, email) a contact of the account had with an AE
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_id_gwc %}
ID of the last activity (call, meeting, email) a contact of the account had with a GWC
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_id_sdr %}
ID of the last activity (call, meeting, email) a contact of the account had with an SDR
{% enddocs %}

{% docs int_client_intelligence_account__access_email_list %}
A concatenated list with email addresses of all users in the managerial chain of any team member listed on the account. This
can be used to control account level access in reporting tools
{% enddocs %}

{% docs int_client_intelligence_account__account_type %}
'prospect' - if the account has never had any SaaS revenue
'customer' - if the account has had SaaS revenue in the last 6 months
'churned' - if the account has had SaaS revenue before, but none in the last 6 months
{% enddocs %}

{% docs int_client_intelligence_account__last_revenue_date %}
The last date when the account had SaaS revenue
{% enddocs %}
