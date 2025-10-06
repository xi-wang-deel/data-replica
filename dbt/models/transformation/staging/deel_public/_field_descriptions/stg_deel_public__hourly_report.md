# stg_deel_public__hourly_report

{% docs stg_deel_public__hourly_report__hourly_report_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__hourly_report__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__invoice_id %}
References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__shield_source_invoice_id %}
References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__shield_source_contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__reporter_profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__reviewer_profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__remover_profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__deposit_id %}
References public.deposits.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__payment_cycle_id %}
References public.payment_cycle.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__recurring_report_id %}
References public.recurringreports.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__invoice_report_category_id %}
References public.invoice_report_category.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__service_report_id %}
References public.servicereports.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__description %}
Description
{% enddocs %}

{% docs stg_deel_public__hourly_report__status %}
Report status
{% enddocs %}

{% docs stg_deel_public__hourly_report__currency %}
Currency
{% enddocs %}

{% docs stg_deel_public__hourly_report__filename %}
Filename
{% enddocs %}

{% docs stg_deel_public__hourly_report__title %}
Title
{% enddocs %}

{% docs stg_deel_public__hourly_report__review_reason %}
Review reason
{% enddocs %}

{% docs stg_deel_public__hourly_report__type %}
Type
{% enddocs %}

{% docs stg_deel_public__hourly_report__delete_reason %}
Reason for deletion
{% enddocs %}

{% docs stg_deel_public__hourly_report__bonus_amount %}
Bonus amount
{% enddocs %}

{% docs stg_deel_public__hourly_report__amount %}
Amount
{% enddocs %}

{% docs stg_deel_public__hourly_report__total %}
Total amount
{% enddocs %}

{% docs stg_deel_public__hourly_report__revenue %}
column to track revenue on invoices
{% enddocs %}

{% docs stg_deel_public__hourly_report__deel_commission %}
Deel commission
{% enddocs %}

{% docs stg_deel_public__hourly_report__is_confirmed %}
Whether or not the line item is confirmed
{% enddocs %}

{% docs stg_deel_public__hourly_report__was_amount_edited %}
Whether or not the amount was edited
{% enddocs %}

{% docs stg_deel_public__hourly_report__reported_at %}
When line item was reported
{% enddocs %}

{% docs stg_deel_public__hourly_report__reviewed_at %}
Timestamp when hourly report record reviewed
{% enddocs %}

{% docs stg_deel_public__hourly_report__created_at %}
Timestamp when hourly report record was created
{% enddocs %}

{% docs stg_deel_public__hourly_report__deleted_at %}
Timestamp when hourly report record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__hourly_report___fivetran_deleted %}
Whether or not the hourly report record was deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__hourly_report___fivetran_synced %}
Timestamp when the hourly report record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__hourly_report__accounting_integrations_data %}
Accounting integrations data JSON
{% enddocs %}

{% docs stg_deel_public__hourly_report__deposit_accrual_type %}
Defines accrual type; standard or severance
{% enddocs %}

{% docs stg_deel_public__hourly_report__adjustment_service_id %}
External key to adjustments.Adjustment.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__approval_request_id %}
Requst if of the line item approval flow
{% enddocs %}

{% docs stg_deel_public__hourly_report__hourly_report_uuid %}
UUID of hourly report
{% enddocs %}

{% docs stg_deel_public__hourly_report__hourly_report_preset_id %}
Unique Identifier of Hourly Report Preset
{% enddocs %}

{% docs stg_deel_public__hourly_report__service_period %}
Month/Year related to when the service related to the charge was done
{% enddocs %}