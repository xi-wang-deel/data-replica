# int_contract_country_mapping

{% docs int_contract_country_mapping__contract_country %}
Country where the contract is legally based (employment country). 
IC contracts will show tax residency country as a proxy as they don't have this concept.
{% enddocs %}

{% docs int_contract_country_mapping__contract_state %}
State where the contract is legally based (employment country). 
This information is collected only for some countries like US or CA etc.
{% enddocs %}

{% docs int_contract_country_mapping__worker_residential_country %}
The main address worker resides.
{% enddocs %}

{% docs int_contract_country_mapping__worker_tax_residence_country %}
Tax residency country of the worker. This can sometimes be different than contract_country for edge cases.
Only 1 tax residency country is asked on platform.
{% enddocs %}

{% docs int_contract_country_mapping__worker_citizen_country %}
Country of citizenship. If worker has multiple nationalities, then just one of them is displayed here.
{% enddocs %}

{% docs int_contract_country_mapping__worker_citizen_country_array %}
An array field to hold all country of citizenships a worker have/might have.
{% enddocs %}

{% docs int_contract_country_mapping__contract_owning_legal_entity_id %}
The legal entity id that the contract is legally tied to.
Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types.
{% enddocs %}

{% docs int_contract_country_mapping__contract_owning_legal_entity_country %}
Country of the legal entity that the contract is legally tied to.
Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types.
{% enddocs %}

{% docs int_contract_country_mapping__client_legal_entity_id %} 
This is the legal entity id that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types.
{% enddocs %}

{% docs int_contract_country_mapping__client_legal_entity_country %}
Country of the legal entity that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types.
{% enddocs %}
