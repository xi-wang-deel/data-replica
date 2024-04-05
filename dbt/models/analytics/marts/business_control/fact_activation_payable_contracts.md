{% docs fact_activation_payable_contracts__payable_activation_key %}
Surrogate key using date_month, contract_id and revenue stream id as to have a primary key avoiding duplicates
{% enddocs %}

{% docs fact_activation_payable_contracts__date_month %}
Payable month based on the issue date of an invoice
{% enddocs %}

{% docs fact_activation_payable_contracts__contract_id %}
Contract_id of a given organization 
{% enddocs %}

{% docs fact_activation_payable_contracts__is_payable %}
is_payable flag. It will be true once that contract has an issued invoice in a given month
{% enddocs %}

{% docs fact_activation_payable_contracts__is_payable_activated %}
is_activated flag. It will be true once the last month that contract didn't have an invoice issued. Important to mention that's not related to the contract status
{% enddocs %}

{% docs fact_activation_payable_contracts__is_payable_deactivated %}
is_deactivated flag. It will be true once next month this contract don't have invoice issued. Important to mention that this is not related to when the contract is completed
{% enddocs %}

