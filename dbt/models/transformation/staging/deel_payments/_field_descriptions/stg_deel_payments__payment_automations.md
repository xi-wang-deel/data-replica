# stg_deel_payments__payment_automations

{% docs stg_deel_payments__payment_automations__payment_automation_id %}
sequential internal id
{% enddocs %}

{% docs stg_deel_payments__payment_automations__payment_id %}
id of payment to automate, references payments.“Payment”
{% enddocs %}

{% docs stg_deel_payments__payment_automations__is_dry_run %}
binary payment automation type (dry run automations do not lead to actual payment initiation)
{% enddocs %}

{% docs stg_deel_payments__payment_automations__is_initial_automation %}
indicates if it is initial automation
{% enddocs %}

{% docs stg_deel_payments__payment_automations__result %}
free-form metadata on payment automation result
{% enddocs %}

{% docs stg_deel_payments__payment_automations__status %}
status of payment automation
{% enddocs %}

{% docs stg_deel_payments__payment_automations__created_at %}
created at timestamp of record
{% enddocs %}

{% docs stg_deel_payments__payment_automations__initiation_date %}
date when payment should be initiated
{% enddocs %}

{% docs stg_deel_payments__payment_automations__updated_at %}
timestamp in which record was updated at
{% enddocs %}

{% docs stg_deel_payments__automation_result_error_code %}
Automation error code
{% enddocs %}

{% docs stg_deel_payments__automation_result_message %}
message extracted from result json
{% enddocs %}

{% docs stg_deel_payments__automation_result_name %}
name extracted from result json
{% enddocs %}

{% docs stg_deel_payments__automation_result_reason %}
reason extracted from result json
{% enddocs %}
