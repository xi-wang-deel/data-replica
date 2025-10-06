# stg_deel_treasury__fx_orders
{% docs deel_treasury__fx_orders__fx_orders_id %}
Fx orders unique id
{% enddocs %}

{% docs deel_treasury__fx_orders__approver_id %}
Approved by id 
{% enddocs %}

{% docs deel_treasury__fx_orders__compensating_order_id %}
HEDGE FX Order id, compensating this CLIENT FX Order
{% enddocs %}

{% docs deel_treasury__fx_orders__creator_id %}
Creator id
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_currency_id %}
Destination Currency
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_financial_account_id %}
Destination Financial Account
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_transaction_id %}
FK to a transaction that represents money we get from the FX
{% enddocs %}

{% docs deel_treasury__fx_orders__fee_currency_id %}
The currency of applied fees on order
{% enddocs %}

{% docs deel_treasury__fx_orders__invoice_id %}
References the public.invoice.id if the FX Order was created to reflect contractor's invoice involving FX
{% enddocs %}

{% docs deel_treasury__fx_orders__payment_id %}
References the payments.Payment.id if the FX Order was created to reflect contractor's withdrawal involving FX
{% enddocs %}

{% docs deel_treasury__fx_orders__source_currency_id %}
Source Currency
{% enddocs %}

{% docs deel_treasury__fx_orders__source_financial_account_id %}
Source Financial Account
{% enddocs %}

{% docs deel_treasury__fx_orders__source_transaction_id %}
FK to a transaction that represents money we use to buy the FX
{% enddocs %}

{% docs deel_treasury__fx_orders__withdrawal_id %}
References the public.withdrawal.id if the FX Order was created to reflect contractor's withdrawal involving FX
{% enddocs %}

{% docs deel_treasury__fx_orders__country %}
Country code where the money were sent
{% enddocs %}

{% docs deel_treasury__fx_orders__creator_type %}
FX Creator type
{% enddocs %}

{% docs deel_treasury__fx_orders__kind %}
Kind of the order; can be one of: CLIENT (internal) or HEDGE (external)
{% enddocs %}

{% docs deel_treasury__fx_orders__product %}
Product used for payment type (GP, Contractors, EOR, General)
{% enddocs %}

{% docs deel_treasury__fx_orders__region %}
Region for the trade (EMEA, APAC, NA, AFRICA, LATAM)
{% enddocs %}

{% docs deel_treasury__fx_orders__status %}
FX status: Approved, Reversed, In-Progress, Pending-Correction, Under-Review, Reconciled, Requested, Booked
{% enddocs %}

{% docs deel_treasury__fx_orders__trading_platform %}
The platform used for trading
{% enddocs %}

{% docs deel_treasury__fx_orders__trading_side %}
Buy or sell fx operation
{% enddocs %}

{% docs deel_treasury__fx_orders__destination_amount %}
Buy Amount
{% enddocs %}

{% docs deel_treasury__fx_orders__exchange_rate %}
FX Exchange Rate
{% enddocs %}

{% docs deel_treasury__fx_orders__fee_amount %}
The amount of applied fees on order
{% enddocs %}

{% docs deel_treasury__fx_orders__fixer_rate %}
Fixer FX Rate
{% enddocs %}

{% docs deel_treasury__fx_orders__fixer_source_amount %}
Fixer Converted Amount
{% enddocs %}

{% docs deel_treasury__fx_orders__source_amount %}
Sell Amount
{% enddocs %}

{% docs deel_treasury__fx_orders__created_at %}
FX created at date
{% enddocs %}

{% docs deel_treasury__fx_orders__cycle %}
In what cycle (month and year) we want to make the trade
{% enddocs %}

{% docs deel_treasury__fx_orders__trade_date %}
When we want to make the trade
{% enddocs %}

{% docs deel_treasury__fx_orders__value_date %}
The date when the value was determined
{% enddocs %}

{% docs deel_treasury__fx_orders__execute_trade_result %}
Execute Trade Result
{% enddocs %}

{% docs deel_treasury__fx_orders__quotes %}
Trades quotes
{% enddocs %}