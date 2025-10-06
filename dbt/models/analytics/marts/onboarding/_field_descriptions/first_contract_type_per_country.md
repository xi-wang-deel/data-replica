# first_contract_type_per_country.sql

{% docs first_contract_type_per_country__organization_id %}
Unique identifier for the organization
{% enddocs %}

{% docs first_contract_type_per_country__country %}
Country where the contract is applicable or where the organization operates
{% enddocs %}

{% docs first_contract_type_per_country__first_contract_activated_at %}
The first timestamp any contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__hris_first_contract_activated_at %}
The first timestamp any hris contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__gp_first_contract_activated_at %}
The first timestamp any gp contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__eor_first_contract_activated_at %}
The first timestamp any eor contract was activated for the organization
{% enddocs %}

{% docs first_contract_type_per_country__ic_first_contract_activated_at %}
The first timestamp any ic contract was activated for the organization (any contract that is not eor, hris or gp)
{% enddocs %}
