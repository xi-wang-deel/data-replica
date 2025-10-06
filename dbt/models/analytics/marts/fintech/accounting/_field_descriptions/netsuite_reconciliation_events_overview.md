# netsuite_reconciliation_events_overview

{% docs netsuite_reconciliation_events_overview__unique_key %}
Surrogate key taking on date, accounting event and platform amount_usd
{% enddocs %}

{% docs netsuite_reconciliation_events_overview__date %}
Spine of model, allows day-over-day comparison 
{% enddocs %}

{% docs netsuite_reconciliation_events_overview__accounting_event %}
Accounting reconciliation events:
    revenue_parent_invoices
    accounts_recievable
    contractor_balances
    prepaid_billing_liability
    contractor_payins
    contractor_clearing
    deposits
    revenue_contractor_withdrawals
    contractor_withdrawals
    contractor_withdrawal_clearing
{% enddocs %}

{% docs netsuite_reconciliation_events_overview__platform_amount_usd %}
Platform value of event up until that given date in USD
{% enddocs %}

{% docs netsuite_reconciliation_events_overview__netsuite_amount_usd %}
Netsuite balance amount as of this date
{% enddocs %}

{% docs netsuite_reconciliation_events_overview__saved_at %}
Date at which the record was saved
{% enddocs %}