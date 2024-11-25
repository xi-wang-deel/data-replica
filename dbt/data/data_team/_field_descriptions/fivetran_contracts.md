## fivetran_contracts

{% docs data_team__fivetran_contracts__contract_id %}
    A sequential number, manually generated to uniquely identify a Fivetran contract record.
{% enddocs %}

{% docs data_team__fivetran_contracts__contract_start_date %}
    The first day of validity of a Fivetran contract.
{% enddocs %}

{% docs data_team__fivetran_contracts__contract_end_date %}
    The last day of validity of a Fivetran contract.
{% enddocs %}

{% docs data_team__fivetran_contracts__contract_commitment %}
    The commitment value in USD of a Fivetran contract.
{% enddocs %}

{% docs data_team__fivetran_contracts__enabled %}
    A boolean flag that indicates if it's a valid Fivetran contract.
    Where a valid contract means a non-canceled contract.
{% enddocs %}

{% docs data_team__fivetran_contracts__previous_contract_balance %}
    Previous contract remaining balance to be sum to current Fivetran
    contract.
{% enddocs %}
