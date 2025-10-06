# rpt_dbc_expiry_events_forecast

{% docs rpt_dbc_expiry_events_forecast__estimated_future_grants %}
Estimated future DBC grants for the organization.
For organizations that have shown past payment compliance (`pct_paid_due >= 0.75`), the estimate is `total_future_due_prepaid_invoices`. Otherwise it is `0`.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__estimated_future_spending %}
Forecasted DBC spending between the current date and the next batch expiry date. Calculated as the organization's `last_month_credit_consumption` multiplied by `months_until_next_batch_expiry`.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__expiry_amount_capped_by_forecasted_balance %}
The DBC expiry amount, but capped by the forecasted DBC balance on the expiry date.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__forecasted_expiry_amount %}
The final forecasted amount of DBC expected to expire for the organization on the expiry date, after considering estimated future grants, spending, other forecast expires, but capped by the forecasted balance.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__last_month_credit_consumption %}
The total amount of DBC consumed (spent) by the organization in the previous full month. Used as a basis for forecasting future spending.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__months_until_next_batch_expiry %}
number of mass invoicing events (~24th of each month) between now and the next batch expiry date.
This represents the number of months of invoices that the organization will spend DBCs before the expiry.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__pbc_balance_today %}
The current prepaid billing credits balance for the organization as of today.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__pct_paid_due %}
The percentage of due prepaid invoices that have been paid. Calculated as the ratio of paid due amounts to total due amounts. Used to estimate the likelihood of future grants being realized.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__total_future_due_prepaid_invoices %}
The total value of prepaid invoices that are not yet due but are expected to become due before the next batch expiry date, where the credits granted from these invoices would also expire on dbc_expiry_date. These represent potential future DBC grants if paid.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__forecasted_balance_on_expiry_date %}
The forecasted DBC balance for the organization on the expiry date, calculated as the current balance plus estimated future grants minus estimated future spending. Used to cap the expiry amount.
{% enddocs %}

{% docs rpt_dbc_expiry_events_forecast__next_batch_expiry_date %}
The date of the next scheduled batch expiry event for the organization.
Since the DBC expiry is a monthly process, the actual expiry will occur on this date instead.
{% enddocs %}