# int_contract_deposits

{% docs int_contract_deposits__contract_id %}
Numerical contract D from Deel platform
{% enddocs %}

{% docs int_contract_deposits__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs int_contract_deposits__organization_id %}
organization id
{% enddocs %}

{% docs int_contract_deposits__deposit_amount_usd %}
aggregated deposit amount in USD for contract deposit position
{% enddocs %}

{% docs int_contract_deposits__deposit_refund_repayment_amount_usd %}
aggregated refund returned amount in USD
{% enddocs %}

{% docs int_contract_deposits__deposit_standard_accrual_amount_usd %}
aggregated standard accrual deposit amount in USD
{% enddocs %}

{% docs int_contract_deposits__deposit_standard_amount_usd %}
aggregated standard deposit amount in USD
{% enddocs %}

{% docs int_contract_deposits__net_amount_usd %}
aggregated deposit and refund amount in USD for contract net position
{% enddocs %}

{% docs int_contract_deposits__refund_amount_usd %}
aggregated refund amount in USD for contract 
{% enddocs %}

{% docs int_contract_deposits__refund_before_contract_termination_amount_usd %}
aggregated refund amount in USD before end of contract
{% enddocs %}

{% docs int_contract_deposits__refund_for_contract_termination_amount_usd %}
final refund based on termination / end of contract
{% enddocs %}

{% docs int_contract_deposits__type %}
this will be helpful for downstream models - set to GP for all EOR related deposits and refunds
{% enddocs %}

{% docs int_contract_deposits__first_deposit_date %}
date of first deposit made by client
{% enddocs %}

{% docs int_contract_deposits__first_refund_date %}
date of first refund made to client
{% enddocs %}

{% docs int_contract_deposits__last_deposit_date %}
date of last deposit made by client
{% enddocs %}

{% docs int_contract_deposits__last_refund_date %}
date of last refund made to client
{% enddocs %}

{% docs int_contract_deposits__refund_for_contract_termination_from_date %}
Date after which deposit's refunds from contract end are expected.
{% enddocs %}
