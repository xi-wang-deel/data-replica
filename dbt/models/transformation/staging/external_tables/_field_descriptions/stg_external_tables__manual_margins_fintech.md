# stg_external_tables__manual_margins_fintech

{% docs stg_external_tables__manual_margins_fintech__unique_key %}
surrogate key comprised of month, transaction_type, sub_type, type and provider
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__transaction_id %}
transaction_id
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__amount_lc %}
local currency amount
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__amount_usd %}
usd amount
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__currency %}
currency of transaction
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__description %}
description of transaction
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__is_updated %}
boolean which illustrates whether a field has been updated. This should be false if field has not been updated. We also filter out TRUE values to prevent duplication of records
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__month %}
Month (truncated to show the first of each month)
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__provider %}
financial provider
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__sub_type %}
cards_margin, payin_margin, contractor_withdrawal_margin, wise_interco_margin, other, unmapped_jpm_costs
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__transaction_type %}
payout_margin, payin_margin, other
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__type %}
cost or revenue
{% enddocs %}

{% docs stg_external_tables__manual_margins_fintech__updated_date %}
date in which the record was manually filled out in the spreadsheet - not the date it was updated in dbt
{% enddocs %}
