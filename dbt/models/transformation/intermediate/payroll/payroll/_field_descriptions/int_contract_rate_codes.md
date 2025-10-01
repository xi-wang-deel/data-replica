# int_contract_rate_codes

{% docs int_contract_rate_codes__contract_id %}
Reference the contract ID that has the rate code assignment
{% enddocs %}

{% docs int_contract_rate_codes__contract_rate_code_id %}
Primary key
{% enddocs %}

{% docs int_contract_rate_codes__legal_entity_id %}
Reference to the legal entity ID
{% enddocs %}

{% docs int_contract_rate_codes__organization_id %}
Reference to the organization ID
{% enddocs %}

{% docs int_contract_rate_codes__rate_code_id %}
Primary key of the model
{% enddocs %}

{% docs int_contract_rate_codes__code %}
Unique code identifier for the rate
{% enddocs %}

{% docs int_contract_rate_codes__is_contract_rate_code_active %}
Indicates if the rate code is still active
{% enddocs %}

{% docs int_contract_rate_codes__is_contract_rate_code_primary %}
Indicates if the rate code is the main or primary rate applied to the contract
{% enddocs %}

{% docs int_contract_rate_codes__rate %}
Numeric rate value
{% enddocs %}

{% docs int_contract_rate_codes__rate_code_label %}
Role/position label associated with the rate code
{% enddocs %}

{% docs int_contract_rate_codes__contract_rate_created_at %}
Contract rate creation timestamp
{% enddocs %}

{% docs int_contract_rate_codes__contract_rate_effective_date %}
Timestamp when the assignment of rate code becomes effective for the contract
{% enddocs %}

{% docs int_contract_rate_codes__rate_code_created_at %}
Rate code creation timestamp
{% enddocs %}

