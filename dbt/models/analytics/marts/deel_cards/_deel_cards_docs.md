# dim_card

{% docs dim_card__num_approved_transactions %}
Number of approved transactions made to the card
{% enddocs %}


# monthly_cards_costs

{% docs monthly_cards_costs__primary_key %}
Primary surrogate key of month and contractor id
{% enddocs %}

{% docs monthly_cards_costs__month %}
Month the cost was incurred
{% enddocs %}

{% docs monthly_cards_costs__contractor_id %}
Link to profile table where profile_type = 'contractor'
{% enddocs %}

{% docs monthly_cards_costs__amount_usd %}
Total cost in USD
{% enddocs %}
