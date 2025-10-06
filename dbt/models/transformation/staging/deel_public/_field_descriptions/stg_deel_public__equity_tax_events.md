# stg_deel_public__equity_tax_events

{% docs stg_deel_public__equity_tax_events__equity_tax_event_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__organization_id %}
FK to organization table
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__equity_grant_event_id %}
Reference to the equity grant event entity
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__equity_exercise_request_id %}
Reference to the equity exercise request entity
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__equity_grant_id %}
Reference to the equity grant entity
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__contract_id %}
Reference to the contract entity
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__plan_currency %}
The unique 3-letter currency code for the equity plan
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__tax_jurisdiction %}
Country code Alpha-2 of the country of the contract. This is what will be used for the payroll.
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__method_of_tax_coverage %}
The method used to cover tax withholding this event
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__note %}
A note for the equity tax event
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__verification_status %}
Verification status of the tax event
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__payroll_currency %}
The unique 3-letter currency code for the payroll based on jurisdiction
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__source %}
The source system of the tax event
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__gross_value %}
Unit FMV * Quantity Exercised/Reelased
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__total_exercise_price %}
Exercise Price * Quantity Exercised
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__transaction_fees %}
Transaction Fees or residual difference handled at source
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__quantity_exercised_or_released %}
Quantity of stock options/RSUs/etc exercised or released at time of event
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__quantity_remaining %}
Quantity exercised - quantity withhold
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__unit_fmv %}
Company/Token FMV on Event Date
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__tax_rate %}
Applied tax rate
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__fx_rate %}
FX rate to be used, else the settlement date must be chosen to determine FX rate
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__sale_price %}
Unit sale price
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__benefit_in_kind_local_currency %}
BIK calculation (in local payroll)
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__quantity_withheld_or_sold %}
Quantity of stock options/RSUs/etc withheld or sold at time of event
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__taxable_gain_or_loss %}
Gross value - total exercise price
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__exercise_price %}
Price per individual stock/RSU/etc
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__withheld_tax_local_currency %}
Taxes to be applied (in local payroll)
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__total_taxes_withheld %}
The total taxes which need to be withheld
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__is_archived %}
Flag to indicate if the tax event is archived
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__event_date %}
The date that the event occured
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__settlement_date %}
The date when the event settled
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__archived_at %}
Date when the tax event was archived
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__created_at %}
Timestamp when the record is created
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__updated_at %}
Timestamp when the record is updated
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__sent_for_processing_at %}
The date when the event was sent for processing
{% enddocs %}

{% docs stg_deel_public__equity_tax_events__created_by %}
Creator of the Equity tax event (Admin or Client)
{% enddocs %}
