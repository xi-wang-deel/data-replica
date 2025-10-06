
# int_fivetran_contracts

{% docs int_fivetran_contracts__is_currently_active %}
A boolean flag that indicates if the records refers to the current fivetran contract, this field is defined
by checking if the current date is between contract start date and contract end date.
{% enddocs %}

{% docs int_fivetran_contracts__remaining_contract_commitment %}
The remaining fivetran contract commitment based on a sum of contract commitment and the previous
contract reamaining balance.
{% enddocs %}
