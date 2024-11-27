# ic_actual_vs_expected_billing

{% docs ic_actual_vs_expected_billing__unique_key %}
Unique key
{% enddocs %}

{% docs ic_actual_vs_expected_billing__month %}
Month that the billing information is calculated
{% enddocs %}

{% docs ic_actual_vs_expected_billing__organization_id %}
Id of the organization
{% enddocs %}

{% docs ic_actual_vs_expected_billing__legal_entity_id %}
Id of the legal entity
{% enddocs %}

{% docs ic_actual_vs_expected_billing__company_name %}
Name of the company
{% enddocs %}

{% docs ic_actual_vs_expected_billing__expected_revenue %}
Revenue that was expected to/should be paid for that legal entity for the analyzed month
{% enddocs %}

{% docs ic_actual_vs_expected_billing__actual_revenue %}
Revenue that was actually paid for that legal entity for the analyzed month
{% enddocs %}

{% docs ic_actual_vs_expected_billing__revenue_difference_previous_month %}
Difference in actual and expected revenue per legal entity in USD for the analysed (previous) month.
{% enddocs %}

{% docs ic_actual_vs_expected_billing__should_send_alert %}
True if the expected revenue is at least 10 USD more than the actual paid revenue.
Determines if the slack alert should be sent for that legal entity.
{% enddocs %}
