# stg_deel_public__payment_cycle

{% docs stg_deel_public__payment_cycle__payment_cycle_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__payment_cycle__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__payment_cycle__is_reminder_sent %}
true is a reminder was sent to client to pay
{% enddocs %}

{% docs stg_deel_public__payment_cycle__status %}
cycle status: 
active - current cycle (can be only 1), 
completed - finished cycle, 
overdue - past cycle which was not paid yet, 
deleted - cancelled cycle
{% enddocs %}

{% docs stg_deel_public__payment_cycle__disable_withholding_tax %}
Whether or not to disable witholding tax
{% enddocs %}

{% docs stg_deel_public__payment_cycle__completed_by_amendment %}
Whether or not completed by amendment
{% enddocs %}

{% docs stg_deel_public__payment_cycle__start_at %}
Payment cycle start date
{% enddocs %}

{% docs stg_deel_public__payment_cycle__end_at %}
Payment cycle end date
{% enddocs %}

{% docs stg_deel_public__payment_cycle__due_at %}
Payment cycle due date. When contractor should get their money
{% enddocs %}

{% docs stg_deel_public__payment_cycle__issue_at %}
when invocie for this cycle should be issued (usually ~5 days before end date)
{% enddocs %}

{% docs stg_deel_public__payment_cycle__created_at %}
Timestamp when payment cycle record was created
{% enddocs %}

{% docs stg_deel_public__payment_cycle___fivetran_deleted %}
Whether or not the payment cycle record is deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__payment_cycle___fivetran_synced %}
Timestamp when payment cycle record was synced via Fivetran
{% enddocs %}
