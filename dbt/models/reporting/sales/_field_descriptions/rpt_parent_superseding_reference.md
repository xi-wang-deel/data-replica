# rpt_parent_superseding_reference

{% docs rpt_parent_superseding_reference__child %}
The opportunity_id/sync_reference in the prepaid_billing_client_contracts table.
{% enddocs %}

{% docs rpt_parent_superseding_reference__parent %}
The maximal superseding opportunity_id/sync_reference.
If there is no superseding reference, the child and parent are the same opportunity_id.
{% enddocs %}

{% docs rpt_parent_superseding_reference__parent_prepaid_billing_client_contract_id %}
Singular prepaid_billing_client_contract_id for the parent opportunity_id/sync_reference.
This is chosen by minimum start_date, or the maximum end_date if the start_dates are all the same.
{% enddocs %}

{% docs rpt_parent_superseding_reference__level %}
Depth of recursion. Minimum level is 1.
{% enddocs %}