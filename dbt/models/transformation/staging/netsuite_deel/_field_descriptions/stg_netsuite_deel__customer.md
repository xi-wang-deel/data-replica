# stg_netsuite_deel__customer

{% docs stg_netsuite_deel__customer__customer_id %}
NetSuite customer_id
{% enddocs %}

{% docs stg_netsuite_deel__customer__details_external_id %}
Concatenated string containing the external ID type and the external ID, providing context about the nature of the ID
Example: CONTRACTOR:999208
{% enddocs %}

{% docs stg_netsuite_deel__customer__external_id %}
External identifier for the customer, extracted from the full details_external_id. This ID is used in conjunction with external_id_type to clarify whether it represents a profile, organization, or legal entity
{% enddocs %}

{% docs stg_netsuite_deel__customer__company_name %}
Customer company name
{% enddocs %}

{% docs stg_netsuite_deel__customer__email %}
Customer email
{% enddocs %}

{% docs stg_netsuite_deel__customer__external_id_type %}
Indicates the type of external ID referenced in the external_id field (profile, organization, legal_entity)
{% enddocs %}

{% docs stg_netsuite_deel__customer__name %}
Customer name
{% enddocs %}

{% docs stg_netsuite_deel__customer___fivetran_synced %}
The UTC timestamp when Fivetran last successfully synced the row.
{% enddocs %}
