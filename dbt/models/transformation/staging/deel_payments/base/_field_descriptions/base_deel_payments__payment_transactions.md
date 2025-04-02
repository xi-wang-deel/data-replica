# base_deel_payments__payment_transactions

{% docs base_deel_payments__payment_transactions__amount %}
Transaction amount, multiplied by -1
{% enddocs %}

{% docs base_deel_payments__payment_transactions__fixerio_rate %}
Conversion rate for transaction currency to USD (divide)
{% enddocs %}

{% docs base_deel_payments__payment_transactions__hours_to_first_status_change_by_agent %}
Number of hours from created to first status change by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__hours_to_completed_by_agent %}
Number of hours from created to completed by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_first_status_change_duration_sla_breached %}
Whether or not the time to first status change by agent breaches SLA
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_completed_duration_sla_breached %}
Whether or not the time to completed by agent breaches SLA
{% enddocs %}

{% docs base_deel_payments__payment_transactions__first_status_change_by_agent_timestamp %}
Timestamp of first status change by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_completed_timestamp %}
Timestamp when status changed to completed by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_in_progress_timestamp %}
Timestamp when status changed to in progress by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_skipped_timestamp %}
Timestamp when status changed to skipped by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__status_changed_by_agent_to_pending_timestamp %}
Timestamp when status changed to pending by agent
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_manually_reviewed %}
True if transaction was reconciled with invoice manually. Logic provided by payments dev team —> it looks at two points:
    a) legacy approach used mostly before September 2024 —> 0 profile events because transaction was linked via reconciliation tool
    b) new approach where on/after September 2024 —> transaction was fully manually reconciled with invoice(s)
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_partially_manually_reviewed %}
True if transaction was reconciled with invoice partially manually. This happens with one invoice transaction was reconciled by auto rules with some invoices, but remaining amount was reconciled manually by agent.
{% enddocs %}

{% docs base_deel_payments__payment_transactions__is_org_to_be_allocated_since_2024 %}
True if the org hast at least 1 payment transaction such that: payment_type = client_payment, allocation_status in
('UNALLOCATED', 'PARTIALLY_ALLOCATED') and payment transaction created after 2024 
{% enddocs %}
