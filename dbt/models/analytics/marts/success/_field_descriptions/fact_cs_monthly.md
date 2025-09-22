# fact_cs_monthly

{% docs fct_cs_monthly__reporting_month %}
Reporting month based on: 
- last day of month for completed months
- most recent date available in `fct_cs_daily` for current month
{% enddocs %}

{% docs fct_cs_monthly__is_at_risk %}
Flag that indicates whether or not the organization is considered 'at risk' (1 month without SaaS revenue).
{% enddocs %}

{% docs fct_cs_monthly__is_churn %}
Flag that indicates whether or not the organization has churned (2 months without SaaS revenue).
{% enddocs %}

{% docs fct_cs_monthly__is_flat %}
Flag that indicates whether or not the organization is considered 'flat' (stable SaaS revenue this month, indicating no growth or decline in revenue).
{% enddocs %}

{% docs fct_cs_monthly__is_price_down %}
Flag that indicates whether or not the organization decreased SaaS revenue this month.
{% enddocs %}

{% docs fct_cs_monthly__is_price_up %}
Flag that indicates whether or not the organization increased SaaS revenue this month.
{% enddocs %}

{% docs fct_cs_monthly__is_new_business %}
Flag that indicates whether or not the organization is flagged as 'new' (having SaaS revenue for the first time).
{% enddocs %}

{% docs fct_cs_monthly__is_return %}
Flag that indicates whether or not the organization is flagged as 'returning' (returned to active SaaS this month after previously being 'at risk').
{% enddocs %}

{% docs fct_cs_monthly__is_win_back %}
Flag that indicates whether or not the organization is flagged as 'won back' (won back this month after having previously churned).
{% enddocs %}

{% docs fct_cs_monthly__overdue_invoices_count %}
Count of overdue invoices (due date in the reporting month).
{% enddocs %}

{% docs fct_cs_monthly__overdue_invoices_amount %}
Amount in USD of overdue invoices (due date in the reporting month).
{% enddocs %}

{% docs fct_cs_monthly__monthly_avg_csat %}
Monthly average CSAT score (1 - 5) for the organization, based on all survey answers submitted up to the Reporting Month.
{% enddocs %}

{% docs fct_cs_monthly__rolling_12m_avg_csat %}
Rolling average (12 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to the Reporting Month.
{% enddocs %}