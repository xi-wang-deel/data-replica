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

# dim_custom_termination_reasons


{% docs custom_termination_reasons__custom_termination_reason_id %}
unique id of the custom termination reason
{% enddocs %}

{% docs custom_termination_reasons__organization_id %}
id of the organization that created the custom reason
{% enddocs %}

{% docs custom_termination_reasons__name %}
name given by the org to the termination reason
{% enddocs %}

{% docs custom_termination_reasons__description %}
description given by the org to the termination reason
{% enddocs %}

{% docs custom_termination_reasons__suggested_termination_reason %}
suggested termination reason used to create the termination reason
{% enddocs %}

{% docs custom_termination_reasons__created_at%}
Timestamp of record creation
{% enddocs %}

{% docs custom_termination_reasons__updated_at %}
Timestamp of record last update
{% enddocs %}

{% docs custom_termination_reasons__cancelled_at %}
Timestamp of record cancellation
{% enddocs %}

{% docs custom_termination_reasons__hiring_types %}
array with all the selected hiring types to which this termination will apply
{% enddocs %}