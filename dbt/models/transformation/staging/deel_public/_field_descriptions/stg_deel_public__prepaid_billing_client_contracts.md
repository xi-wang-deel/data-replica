# stg_deel_public__prepaid_billing_client_contracts

{% docs stg_deel_public__prepaid_billing_client_contracts__prepaid_billing_client_contract_id %}
Primary Key for the table
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__organization_id %}
Reference to the organization that owns the contract
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__invoice_id %}
Reference to the invoice created to charge the client
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__contract_pdf_url %}
URL to the place where pdf contract signed by client is saved
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__currency %}
Currency on which the client have to paid the prepaid amount
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__status %}
At the creation of the contract it will be active, when the end date is reached it will be completed, if the contract is cancelled at any moment before completion it will be cancelled
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__prepaid_amount_total %}
How much the client agreed to pay for the whole contract, it will be forecasted by sales depending on products usage
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__amount_granted %}
The total amount granted to the client, the client will receive this amount plus the prepaid as credit for fees
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__loyalty_credits %}
Credits offered to clients who bundle multiple products, used to drive product adoption and revenue expansion
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__partner_credits %}
Credits offered to new clients that were referred by participating partners
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__start_date %}
The contract is going to have this date as start date. At this date the invoice must be created. It could be the same or after the creation date
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__end_date %}
Contracts have a duration length, the end date is calculated from the start date
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__auto_renewal_opt_out_date %}
If the order form has auto renewal, this is the last date at which the client can give notice not to renew
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__created_at %}
Timestamp when the agreement record was created
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__canceled_at %}
Timestamp when the agreement was canceled
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__updated_at %}
Timestamp when the agreement record was last updated
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__client_billing_entity_id %}
Client legal entity id used for billing
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__billing_frequency %}
The frequency with which the prepaid billing statement is issued
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__invoices_per_year %}
Number of prepaid invoices per year, calculated based on the `billing_frequency`.
`Null` for `CUSTOM` billing frequencies.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__sync_reference %}
The Salesforce synchronization reference key to match each contract with its opportunity
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__creation_method %}
Can get two values AUTOMATICALLY and MANUALLY
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__superseding_sync_reference %}
The Salesforce synchronization reference key of the superseded deal to match each contract with its opportunity. Only applicable when `is_superseding` is `true`.
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__is_superseding %}
Boolean that marks if the contract is originated by a superseding deal
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__has_auto_renewal %}
Boolean for whether the contract has the auto-renewal clause in the order form terms
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__auto_renewal_opt_out_days %}
Number of days of notice that the client must give to opt out of auto-renewing this contract
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__has_credit_rollover %}
Boolean for whether the contract has the credit rollover clause in the order form terms 
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__credit_rollover_percent %}
Specifies the percentage of the yearly order form cost than can be rolled over into the next year. Value is between 0 and 1.
{% enddocs %}