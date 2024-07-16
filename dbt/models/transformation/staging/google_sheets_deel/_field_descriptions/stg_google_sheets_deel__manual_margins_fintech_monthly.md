# stg_google_sheets_deel__manual_margins_fintech_monthly

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__transaction_id %}
transaction_id
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__amount_usd %}
usd amount
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__currency %}
currency of transaction
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__description %}
description of transaction
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__is_updated %}
boolean which illustrates whether a field has been updated. This should be false if field has not been updated. We also filter out TRUE values to prevent duplication of records
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__month %}
Month (truncated to show the first of each month)
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__provider %}
financial provider
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__sub_type %}
cards_margin, payin_margin, contractor_withdrawal_margin, wise_interco_margin, other, unmapped_jpm_costs
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__transaction_type %}
payout_margin, payin_margin, other
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__type %}
cost or revenue
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly__unique_key %}
surrogate key comprised of month, transaction_type, sub_type, type and provider
{% enddocs %}

{% docs stg_google_sheets_deel__manual_margins_fintech_monthly___fivetran_synced %}
timestamp when fivetran synced record
{% enddocs %}
