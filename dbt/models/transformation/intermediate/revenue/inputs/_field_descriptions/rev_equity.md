# rev_equity

{% docs rev_equity__recognition_date %}
The date when revenue is recognized for accounting purposes. For annual subscription fees, this is the month 
when revenue should be recognized. For one-time fees (implementation, EOR per-head, maintenance), this is 
the invoice issue date.
{% enddocs %}

{% docs rev_equity__report_id %}
Unique identifier from the service reports table that links to the specific equity service report.
{% enddocs %}

{% docs rev_equity__transaction_id %}
Unique identifier for the financial transaction. Can come from either the transactions table (if linked via item_id) 
or directly from the invoice.
{% enddocs %}

{% docs rev_equity__invoice_id %}
Unique identifier for the invoice that contains the equity service charges.
{% enddocs %}

{% docs rev_equity__invoice_oid %}
External identifier for the invoice in the source system.
{% enddocs %}

{% docs rev_equity__root_invoice_id %}
Identifier for the parent invoice if this is a child invoice in a hierarchical structure.
{% enddocs %}

{% docs rev_equity__invoice_description %}
Human-readable description of the invoice contents and purpose.
{% enddocs %}

{% docs rev_equity__contract_id %}
Contract identifier (currently null as equity services use contract_id -233).
{% enddocs %}

{% docs rev_equity__contract_oid %}
External contract identifier (currently null).
{% enddocs %}

{% docs rev_equity__contract_type %}
Type of contract (currently null).
{% enddocs %}

{% docs rev_equity__profile_id %}
Identifier for the HR profile associated with the equity service.
{% enddocs %}

{% docs rev_equity__team_id %}
Identifier for the team within the organization that the equity service is associated with.
{% enddocs %}

{% docs rev_equity__organization_id %}
Unique identifier for the organization/client using the equity service.
{% enddocs %}

{% docs rev_equity__paid_at %}
Timestamp when the invoice was paid by the client.
{% enddocs %}

{% docs rev_equity__issued_at %}
Timestamp when the invoice was issued to the client.
{% enddocs %}

{% docs rev_equity__type %}
Type of equity service fee. Includes:
- equity_annual_subscription_fee: Annual subscription divided into monthly amounts
- equity_implementation_fee: One-time setup fee
- equity_eor_per_head_fee: Per-employee fee for EOR equity services
- equity_maintenance_fee: Ongoing maintenance fee
{% enddocs %}

{% docs rev_equity__status %}
Current status of the invoice (pending, preprocessing, processing, paid, open).
{% enddocs %}

{% docs rev_equity__currency %}
Currency code for the transaction. Always 'USD' as equity service reports only work in USD.
{% enddocs %}

{% docs rev_equity__rate %}
Foreign exchange rate applied to convert from the transaction currency to USD.
{% enddocs %}

{% docs rev_equity__fx_risks %}
Currency-specific foreign exchange risk factor applied to the rate.
{% enddocs %}

{% docs rev_equity__fx_risk %}
General foreign exchange risk factor when currency-specific risk is not available.
{% enddocs %}

{% docs rev_equity___fx_rate %}
Calculated final foreign exchange rate including risk adjustments: rate * (1 + fx_risks or fx_risk).
{% enddocs %}

{% docs rev_equity__equity_monthly_fee_usd %}
Monthly fee amount in USD. For annual subscriptions, this is the annual amount divided by 12. 
For other fee types, this is the full amount as they are one-time charges.
{% enddocs %}
