# stg_deel_public__equity_grant_events

{% docs stg_deel_public__equity_grant_events__equity_grant_event_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__file_id %}
Reference to the csv file that containes the event
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__external_payroll_event_id %}
The external id of the payroll event fetched from payroll team
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__contract_id %}
Reference to the contract entity
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__client_withholding_tax_invoice_id %}
Invoice of withholding client tax related to the event
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__equity_payroll_cycle_id %}
Reference to the equity payroll cycle entity
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__organization_id %}
FK to the organization table
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__note %}
Optional note for the equity grant event
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__status %}
The status of the equity grant event
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__payroll_currency %}
The unique 3-letter currency code for payroll based on the jurisdiction, foreign key to the currency table
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__tax_jurisdiction_id %}
Country code Alpha-2 of the country of the contract. This is what will be used for the payroll.
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__plan_currency %}
The unique 3-letter currency code for the equity plan, foreign key to the currency table
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__method_of_tax_coverage %}
The method used to cover tax withholding this event
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__fx_rate %}
FX rate to be used, else the settlement date must be chosen to determine FX rate
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__benefit_in_kind_local_currency %}
BIK calculation (in local payroll)
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__taxable_gain_or_loss %}
Gross value minus exercise price
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__total_taxes_withheld %}
The total taxes which need to be withheld
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__withheld_tax_local_currency %}
Taxes to be applied (in local payroll)
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__settlement_date %}
The date when the event occured
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__created_at %}
Timestamp when this record was created
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__processed_at %}
Date when the event was processed at.
{% enddocs %}

{% docs stg_deel_public__equity_grant_events__updated_at %}
Timestamp when this record was updated
{% enddocs %}
