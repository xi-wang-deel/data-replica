# stg_deel_public__prepaid_billing_periods

{% docs stg_deel_public__prepaid_billing_periods__prepaid_billing_period_id %}
Primary Key for the table
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__prepaid_billing_client_contract_id %}
Reference to the prepaid billing contract ID in `prepaid_billing_client_contracts` table.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__invoice_id %}
Reference to the installment invoice created to charge the client
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__amount %}
Installment amount
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__start_date %}
The start date of the period which this installment relates to. Depends on the contract's billing frequency.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__end_date %}
The end date of the period which this installment relates to. Depends on the contract's billing frequency.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__invoice_issue_date %}
Date when installment's invoice was issued
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__created_at %}
Timestamp when the installment record was created
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__updated_at %}
Timestamp when the installment record was last updated
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_periods__funded_at %}
Timestamp when the installment funds arrived
{% enddocs %}