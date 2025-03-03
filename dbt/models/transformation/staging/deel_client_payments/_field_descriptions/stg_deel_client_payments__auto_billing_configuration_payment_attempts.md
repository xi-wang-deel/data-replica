# stg_deel_client_payments__auto_billing_configuration_payment_attempts

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__auto_billing_configuration_id %}
Foreign key referencing the auto_billing_configurations table.
{% enddocs %}

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__payment_attempt_id %}
Primary key.
{% enddocs %}

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__payment_statement_id %}
Foreign key referencing the payment_statement table.
{% enddocs %}

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__failure_reason %}
Message explaining why the payment failed.
{% enddocs %}

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__success %}
If the configuration payment succeeded or not.
{% enddocs %}

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__created_at %}
Timestamp when the payment method vendor was created.
{% enddocs %}

{% docs stg_deel_client_payments__auto_billing_configuration_payment_attempts__updated_at %}
Timestamp when the payment method vendor was last updated.
{% enddocs %}
