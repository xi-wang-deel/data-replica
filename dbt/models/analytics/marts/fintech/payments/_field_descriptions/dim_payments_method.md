# dim_payments_method

{% docs dim_payments_method__active_methods_count %}
The number of distinct payment_method_chain_id per profile_id where is_active_version = true and archived_at is null.
{% enddocs %}

{% docs dim_payments_method__is_auto_withdraw_enabled %}
When true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds
{% enddocs %}

{% docs dim_payments_method__has_more_than_one_active_method %}
True if the number of active methods per profile > 1.
{% enddocs %}
