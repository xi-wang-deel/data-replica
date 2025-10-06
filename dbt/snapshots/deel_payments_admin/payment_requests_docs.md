{% docs deel_payments_admin_payment_requests__request_id %}
Primary key
{% enddocs %}

{% docs deel_payments_admin_payment_requests__beneficiary_id %}
External beneficiary identifier, it’s upto the API user to set this field, however it often references public.Contract.oid column
{% enddocs %}

{% docs deel_payments_admin_payment_requests__amount %}
The amount of money to be transferred in the currency specified by the currency column. This amount is guaranteed to be received by the beneficiary
{% enddocs %}

{% docs deel_payments_admin_payment_requests__currency %}
Currency of the amount to send
{% enddocs %}

{% docs deel_payments_admin_payment_requests__status %}
Status of the payment request
{% enddocs %}

{% docs deel_payments_admin_payment_requests__max_arrival_time %}
Timestamp to specify max date when the money for this payment request is supposed to reach the beneficiary’s bank account. This is used mostly for filtering and running payroll however it’s NOT used for the actual payment process, so it is NOT guaranteed in any how that the money will actually arrive by this date
{% enddocs %}

{% docs deel_payments_admin_payment_requests__payroll_cycle_start %}
Filtering column to denote payroll start cycle
{% enddocs %}

{% docs deel_payments_admin_payment_requests__payroll_cycle_end %}
Filtering column to denote payroll end cycle
{% enddocs %}

{% docs deel_payments_admin_payment_requests__created_at %}
Timestamp when the payment request was created
{% enddocs %}

{% docs deel_payments_admin_payment_requests__updated_at %}
Timestamp when the payment request was last updated
{% enddocs %}

{% docs deel_payments_admin_payment_requests__deleted_at %}
Timestamp when the payment request was (soft) deleted
{% enddocs %}

{% docs deel_payments_admin_payment_requests___fivetran_deleted %}
Whether or not the payment request has been deleted via Fivetran
{% enddocs %}
