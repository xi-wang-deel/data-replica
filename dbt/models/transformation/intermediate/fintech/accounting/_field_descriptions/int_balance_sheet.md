# int_balance_sheet

{% docs int_balance_sheet__account_balance_usd %}
Cumulative USD account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations
{% enddocs %}

{% docs int_balance_sheet__fx_reevaluation_reversal_balance_usd %}
USD amount reversed due to FX revaluation, accumulated up to the balance date
{% enddocs %}

{% docs int_balance_sheet__fx_reevaluation_standard_balance_usd %}
Cumulative USD balance from standard FX revaluation entries (excluding reversals) up to the balance date
{% enddocs %}

{% docs int_balance_sheet__je_reversal_balance_usd %}
Cumulative USD balance from reversal journal entries up to the balance date
{% enddocs %}

{% docs int_balance_sheet__je_standard_balance_usd %}
Cumulative USD balance from standard journal entries up to the balance date
{% enddocs %}

{% docs int_balance_sheet__balance_date %}
Reference balance date, set as the last day of the month.
{% enddocs %}