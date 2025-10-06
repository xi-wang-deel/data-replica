# int_legal_entity_credit_profiles

{% docs int_legal_entity_credit_profiles__is_first_score %}
Flags if the credit score is the first one for the legal entity
{% enddocs %}

{% docs int_legal_entity_credit_profiles__is_current_score %}
Flags if the credit score is the current one, using dbt valid to is null
{% enddocs %}

{% docs int_legal_entity_credit_profiles__days_since_previous_score %}
Number of days that happened since the previous score was created
{% enddocs %}

{% docs int_legal_entity_credit_profiles__credit_score_index %}
Index of the credit score for a specific legal entity. Will keep 1 for first credit score, 2 for the second one, etc. Based on creation date.
{% enddocs %}

{% docs int_legal_entity_credit_profiles__previous_credit_score_cleaned %}
Previous value of the credit score for a legal entity id
{% enddocs %}

{% docs int_legal_entity_credit_profiles__credit_score_cleaned %}
Field that cleans the credit scores and leaves them in a letter only format.
{% enddocs %}

{% docs int_legal_entity_credit_profiles__dbt_valid_from %}
Date the row was added by the snapshot
{% enddocs %}

{% docs int_legal_entity_credit_profiles__dbt_valid_to %}
Date the row was valid until on the snapshot. When a new row is added, it will have this value as null. The value being filled means it's not the most recent row.
{% enddocs %}

{% docs int_legal_entity_credit_profiles__conversion_rate %}
Conversion rate used to transform the limit in the conversion rate currency to USD. Uses the creation date of the limit to get the rate.
{% enddocs %}

{% docs int_legal_entity_credit_profiles__credit_limit_usd %}
Value of the credit limit in USD.
{% enddocs %}