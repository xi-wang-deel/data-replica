# rpt_dbc_expiry_events_no_contracts_remaining

{% docs rpt_dbc_expiry_events_no_contracts_remaining__unique_key %}
Unique key made of organization_id and prepaid_contract_valid_to.
{% enddocs %}

{% docs rpt_dbc_expiry_events_no_contracts_remaining__prepaid_contract_valid_to %}
The last day a contract was still valid.
In the next 7 days (buffer to give customer the benefit of the doubt), the organization would have no active order forms remaining.
{% enddocs %}