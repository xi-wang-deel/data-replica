# stg_deel_earned_wage_access__withdrawals

{% docs stg_deel_earned_wage_access__withdrawals__ewa_withdrawals_id %}
Can be used to join to:
    1. Withdrawal Reports
    2. Withdrawal Requests
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__method_uuid %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__organization_id %}
FK used to join to ewa: Organizations
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__payment_id %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__payment_request_id %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__payroll_event_id %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__payroll_report_item_id %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__worker_id %}
FK used to join to ewa: Workers
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__amount %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__currency %}
Withdrawal currency
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__statement_name %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__statement_s3_url %}

{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__status %}
PENDING_APPROVAL: a worker has created a withdrawal, pending approval from org/entity admin
APPROVED: an org/entity admin has approved the worker's request
REJECTED: an org/entity admin has rejected the worker's request
PROCESSING: the withdrawal has been approved, and is processing
SUCCEEDED : the withdrawal processing succeeded
FAILED : the withdrawal succeeded failed
{% enddocs %}

{% docs stg_deel_earned_wage_access__withdrawals__off_cycle_payroll_event_id %}

{% enddocs %}
