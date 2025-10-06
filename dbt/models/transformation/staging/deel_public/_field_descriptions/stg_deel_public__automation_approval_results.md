# stg_deel_public__automation_approval_results

{% docs stg_deel_public__automation_approval_results__automation_approval_result_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__resource_id %}
Reference to the resource where the automation was ran on, it could be an invoice, advance, payment notification and so on
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__previous_payment_id %}
Payment id of the previous payment
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__previous_payment_status %}
Payment status of the previous payment
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__last_payment_attempt_status %}
Status of the last payment attempt
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__limit_in_usd %}
Limit in USD
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__payment_amount_in_usd %}
Payment amount in USD
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_success %}
If the automation approval was successful or not
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__rejection_reason %}
Message explaining why the automation was rejected
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_previous_invoice_paid_or_first_time %}
Whether or not the previous invoice was paid or was first time
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_at_least_one_child_invoice %}
Whether or not there is at least one child invoice
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_eor_in_team %}
Whether or not eor is in team
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_final_payments %}
Whether or not has final payments
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_only_one_team %}
Whether or not has only one team
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_first_attempt_or_last_attempt_succeeded %}
Whether or not first attempt or last attempt succeeded
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_root_invoice %}
Whether or not is root invoice
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__deleted_at %}
Timestamp when the record was soft-deleted
{% enddocs %}

{% docs stg_deel_public__automation_approval_results___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__automation_approval_results___fivetran_deleted %}
Whether or not the record was deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__context %}
Additional variables free of form adding context about the rejection reason/approval
{% enddocs %}