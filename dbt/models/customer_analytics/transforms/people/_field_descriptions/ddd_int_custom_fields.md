# ddd_int_custom_fields.md

{% docs ddd_int_custom_fields__unique_key %}
Unique Identifier each row, either unique on hris_profile_id or contract_id
{% enddocs %}

{% docs ddd_int_custom_fields__hris_profile_id %}
Numeric hris profile id for a worker
{% enddocs %}

{% docs ddd_int_custom_fields__contract_id %}
Numeric contract id for a contract
{% enddocs %}

{% docs ddd_int_custom_fields__type %}
Indicates whether the row is at the contract id grain or hris profile id grain
{% enddocs %}

{% docs ddd_int_custom_fields__custom_fields %}
json object with every custom field name and value
{% enddocs %}
