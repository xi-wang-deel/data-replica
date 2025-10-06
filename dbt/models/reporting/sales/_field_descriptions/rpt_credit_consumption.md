# rpt_credit_consumption

{% docs rpt_credit_consumption__unique_key %}
Unique key made from organization_id and credit_valid_to.
{% enddocs %}

{% docs rpt_credit_consumption__organization_id %}
Organization ID.
{% enddocs %}

{% docs rpt_credit_consumption__consumption_delta %}
The consumption_threshold minus fee_consumption_to_date.
A positive number means the org underspent their consumption_threshold, and there are credits that can be expired.
{% enddocs %}

{% docs rpt_credit_consumption__consumption_threshold %}
Up to and including the prepaid_credit_valid_to, what is the cumulative expected consumption based on paid credits.
{% enddocs %}

{% docs rpt_credit_consumption__credit_rollover_percent %}
The max credit rollover percent of the order forms where the credits expires on prepaid_credit_valid_to.
This is a simplification for orgs with multiple order forms with the same expiry date but have different rollover percentages (likely an error).
{% enddocs %}

{% docs rpt_credit_consumption__elected_to_rollover %}
Amount of credits that were rolled over into the next year. This is capped by max_credit_rollover_amount.
This is a calculated amount, and the client does not need to perform any actions for this to occur.
{% enddocs %}

{% docs rpt_credit_consumption__expiry_order_number %}
The order of expiry in the organization sorted by prepaid_credit_valid_to ascending.
Starts at 1.
{% enddocs %}

{% docs rpt_credit_consumption__fee_consumption_in_period %}
Between the current and previous prepaid_credit_valid_to, how many credits were consumed.
{% enddocs %}

{% docs rpt_credit_consumption__has_credit_rollover %}
True if any of the org's order forms has the credit rollover clause and the credits expires prepaid_credit_valid_to.
This is a simplification for orgs with multiple order forms with the same expiry date but only some have the credit rollover clause (likely an error).
{% enddocs %}

{% docs rpt_credit_consumption__max_credit_rollover_amount %}
Max amount of credits that can be rolled over. This is calculated as a percent of paid-in credits.
{% enddocs %}

{% docs rpt_credit_consumption__paid_prepaid_credits_in_period %}
How many credits were paid for that has an expiry date of prepaid_credit_valid_to.
{% enddocs %}

{% docs rpt_credit_consumption__prepaid_credit_valid_to %}
The date which that the prepaid credits are valid until. 
{% enddocs %}

{% docs rpt_credit_consumption__elected_to_rollover_to_date %}
Running total of credits that were rolled over to-date.
{% enddocs %}

{% docs rpt_credit_consumption__fee_consumption_to_date %}
Consumed credits up to and including the prepaid_credit_valid_to date.
The fee balance transaction types are one of the following: ('PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_REFUND', 'DEEL_CREDIT_SPENDING').
{% enddocs %}
