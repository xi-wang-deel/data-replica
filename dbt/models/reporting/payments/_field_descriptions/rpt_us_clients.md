# rpt_us_clients

{% docs rpt_us_clients__legal_entity_id %}
The id of each legal entity in deal
{% enddocs %}

{% docs rpt_us_clients__ein_status %}
Shows the status of the Employer Identification Number. Can be: not_informed, dummy, likely_invalid, likely_valid.
{% enddocs %}

{% docs rpt_us_clients__has_ubo %}
Indicates if an Ultimate Beneficial Owner (UBO), the person who ultimately owns or controls the company, has been identified.
{% enddocs %}

{% docs rpt_us_clients__is_active_in_alviere %}
A boolean flag (True/False) that indicates if the legal entity received any payments via the Alviere payment provider within the specified date range.
{% enddocs %}

{% docs rpt_us_clients__is_exceeding_alviere_limits %}
A boolean flag (True/False) that indicates if the entity had at least one payment that exceeded the Alviere single transaction limits ($250,000 for push payments, $2,500,000 for others).
{% enddocs %}

{% docs rpt_us_clients__legal_entity_name %}
The name of the legal entity
{% enddocs %}

{% docs rpt_us_clients__alviere_ach_payment_amount %}
The total sum of payments in USD made via Alviere using an 'ACH' (Automated Clearing House) or non-push method within the specified date range.
{% enddocs %}

{% docs rpt_us_clients__alviere_push_payment_amount %}
The total sum of payments in USD made via Alviere using a 'push' payment method within the specified date range.
{% enddocs %}

{% docs rpt_us_clients__total_active_contractors %}
Number of total active contractors for the client
{% enddocs %}

{% docs rpt_us_clients__total_usc_wallet_enabled %}
Number of wallets enabled in the client
{% enddocs %}

{% docs rpt_us_clients__upcoming_usc_payment %}
Total upcoming payments
{% enddocs %}

{% docs rpt_us_clients__usc_last_3_months_amount %}
Amount paid in the last 3 months
{% enddocs %}

{% docs rpt_us_clients__wallet_status %}
The status of the client-side business wallet: wallet_enabled, wallet_active, wallet_created, or no_wallet
{% enddocs %}

{% docs rpt_us_clients__has_used_bank_transfer %}
Flags if the legal entity has used bank transfer payment method to pay for any invoice
{% enddocs %}