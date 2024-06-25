# stg_deel_public__repayments

{% docs stg_deel_public__repayments__repayment_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__repayments__advance_id %}
References public.advances.id
{% enddocs %}

{% docs stg_deel_public__repayments__advance_external_repayment_id %}
References public.advance_external_repayments.id
{% enddocs %}

{% docs stg_deel_public__repayments__left_to_pay %}
Left to pay
{% enddocs %}

{% docs stg_deel_public__repayments__exchange_fees %}
JSON of exchange fee. Kept as JSON because one repayment_id might have more than one exchange fee.
{% enddocs %}

{% docs stg_deel_public__repayments__currency_rates %}
JSON of currency exchange rates
{% enddocs %}

{% docs stg_deel_public__repayments__created_at %}
Timestamp when the repayments record was created
{% enddocs %}

{% docs stg_deel_public__repayments__updated_at %}
Timestamp when the repayments record was last updated
{% enddocs %}