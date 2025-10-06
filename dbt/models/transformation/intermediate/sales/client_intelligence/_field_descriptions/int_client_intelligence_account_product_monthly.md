# int_client_intelligence_account_product_monthly

{% docs int_client_intelligence_account_product_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_client_intelligence_account_product_monthly__reporting_month %}
Month that the organization's activity occurred. We leverage multiple activity tables in building this final output, time based dimensionality may be specific to the metric included.
{% enddocs %}

{% docs int_client_intelligence_account_product_monthly__has_active_order_form %}
Organization has an active order form, meaning at least one order form line item is active in the reporting_month.
{% enddocs %}

{% docs int_client_intelligence_account_product_monthly__has_active_or_signed_order_form %}
Organization has an active or signed order form, meaning either at least one order form line item is active in the reporting_month,
or an order form that includes the product was already signed but not yet active.
{% enddocs %}