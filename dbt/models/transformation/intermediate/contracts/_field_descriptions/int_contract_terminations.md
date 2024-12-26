# int_contract_terminations

{% docs int_contract_terminations__contract_id %}
Contract ID of contract being terminated. 
For EOR terminations, corresponds to contract where contract_type = 'eor'
{% enddocs %}

{% docs int_contract_terminations__termination_id %}
Unique identifier of the contract termination, if the contract has been terminated or is in the process of termination.
{% enddocs %}

{% docs int_contract_terminations__termination_type %}
Type of the termination
{% enddocs %} 

{% docs int_contract_terminations__termination_impact_id %}
Technical identifier of the termination impact
{% enddocs %} 

{% docs int_contract_terminations__termination_impact %}
Impact of termination, primary values are regrettable / non-regrettable
{% enddocs %} 

{% docs int_contract_terminations__contract_type_main %}
Corresponds to contract_type_main on Contracts table ('ic' or 'eor')
{% enddocs %}

{% docs int_contract_terminations__is_termination_addressable %}
True if the termination is addressable
{% enddocs %}

{% docs int_contract_terminations__termination_description %}
Human-readable termination description
{% enddocs %}

{% docs int_contract_terminations__termination_reason %}
Technical name indicating termination reason 
{% enddocs %}

{% docs int_contract_terminations__termination_created_at %}
When termination flow was created (requested)
{% enddocs %}

{% docs int_contract_terminations__termination_reason_id %}
Id of the termination reason. Doesn't exist for eor contracts.
{% enddocs %}

{% docs int_contract_terminations__termination_end_date %}
Actual end date associated with the termination object for the contract
{% enddocs %}

{% docs int_contract_terminations__termination_desired_end_date %}
Desired termination date set upon initiation of termination
{% enddocs %}

{% docs int_contract_terminations__termination_updated_at %}
When termination flow was updated
{% enddocs %}

{% docs int_contract_terminations__is_termination_executed %}
Flag indicating if termination has been executed
{% enddocs %}
