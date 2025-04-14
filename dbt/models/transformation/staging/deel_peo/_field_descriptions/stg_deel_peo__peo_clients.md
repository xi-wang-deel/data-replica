# stg_deel_peo__peo_clients

{% docs deel_peo_clients__id %}
Timestamp when the contract was deactivated
{% enddocs %}

{% docs deel_peo_clients__deel_client_address_id %}
Deel address id to have the relation between the backend Deel address and the prisma hr client
{% enddocs %}

{% docs deel_peo_clients__prism_client_id %}
PrismHR generated client id, can be null if the PrismHR sync is not executed or failed
{% enddocs %}

{% docs deel_peo_clients__deel_entity_id %}
Deel Organization Entity id to represent the relation between the backend Deel Organization Entity and the PrismHR Client
{% enddocs %}

{% docs deel_peo_clients__primary_peo %}
Primary PEO for this client
{% enddocs %}

{% docs deel_peo_clients__status_code %}
Client current status
{% enddocs %}

{% docs deel_peo_clients__payroll_rep %}
Payroll representee for the client
{% enddocs %}

{% docs deel_peo_clients__service_type %}
Client service type
{% enddocs %}

{% docs deel_peo_clients__deliver_checks %}
The client delivery checks
{% enddocs %}

{% docs deel_peo_clients__corporation_type %}
The client corporation type
{% enddocs %}

{% docs deel_peo_clients__fed_id_number %}
The client fedId number
{% enddocs %}

{% docs deel_peo_clients__client_name %}
The client name on PrismHR
{% enddocs %}

{% docs deel_peo_clients__peo_client_id %}
ID of the PEO Client
{% enddocs %}

{% docs deel_peo_clients__legal_name %}
The legal name on PrismHR
{% enddocs %}

{% docs deel_peo_clients__created_at %}
Date of the record creation
{% enddocs %}

{% docs deel_peo_clients__updated_at %}
Date of the record last update
{% enddocs %}

{% docs deel_peo_clients__prism_synced_at %}
Null if the record has been never created on PrismHR, if not it will show the last date and time in which the data was sync
{% enddocs %}

{% docs deel_peo_clients__status_updated_at %}
When the client status is going to be apply
{% enddocs %}

{% docs deel_peo_clients__activated_at %}
Timestamp when PEO client was activated
{% enddocs %}

{% docs deel_peo_clients__deactivated_at %}
Timestamp when PEO client was deactivated
{% enddocs %}

{% docs deel_peo_clients__is_active %}
Flag (T/F) indicating if PEO client is currently active
{% enddocs %}

{% docs deel_peo_clients__is_new_instance %}
Flag to know if the client is a new prism instance
{% enddocs %}