# rpt_dbc_expiry_events

{% docs rpt_dbc_expiry_events__unique_key %}
Unique key made from organization_id and dbc_expiry_date.
{% enddocs %}

{% docs rpt_dbc_expiry_events__dbc_expiry_amount %}
The calculated amount of DBCs to expire on the dbc_expiry_date.
If the contracts has no contracts remaining, then we can expiry their remaining PBC balance (pbc_balance_on_expiry_date).
Otherwise, we only expire the calculated_yearly_expiry.
{% enddocs %}

{% docs rpt_dbc_expiry_events__expiry_event_type %}
'no_contracts_remaining' if the organization will not have an active order form after this date.
'yearly' if there is a yearly expiry.
{% enddocs %}

{% docs rpt_dbc_expiry_events__has_no_contracts_remaining %}
As of dbc_expiry_date, the organization does not have an active contract, and their DBCs can expired.
{% enddocs %}

{% docs rpt_dbc_expiry_events__dbc_expiry_date %}
The date which the DBC expiry can occur.
This is 1 day after the prepaid_credit_valid_to or prepaid_contract_valid_to, to allow clients to use
their balance on the last date of the contract.
{% enddocs %}

{% docs rpt_dbc_expiry_events__pbc_balance_max_transaction_date %}
The maximum created_at for the fee_balance_transaction's that are included in the pbc_balance_on_expiry_date.
{% enddocs %}

{% docs rpt_dbc_expiry_events__pbc_balance_on_expiry_date %}
The PBC balance of the organization at noon of the expiry date.
{% enddocs %}