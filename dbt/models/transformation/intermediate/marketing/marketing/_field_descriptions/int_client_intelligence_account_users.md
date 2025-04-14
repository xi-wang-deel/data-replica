# int_client_intelligence_account_users

{% docs int_client_intelligence_account_users__account_user_last_marketing_qualified_reason %}
The most recent marketing_qualified reason assigned to account user.
{% enddocs %}

{% docs int_client_intelligence_account_users__account_user_last_marketing_qualified_at %}
The most recent marketing_qualified time stamped to account user.
{% enddocs %}

{% docs int_client_intelligence_account_users__account_user_event_history %}
A record of the account user's interactions over time.
{% enddocs %}

{% docs int_client_intelligence_account_users__prospect_id %}
Surrogate key composed of contact ID | lead ID.
{% enddocs %}

{% docs int_client_intelligence_account_users__account_user_lifecycle_status %}
Indicates whether the account user was classified as `new` or `existing` at the time of the creation.
A user is considered `existing` if their account generated revenue within the 6 months preceding the user's creation; otherwise, they are classified as `new`.
{% enddocs %}

{% docs int_client_intelligence_account_users__account_user_last_product_of_interest %}
The product from the most recent property assignment of user, used for efficient routing.
{% enddocs %}

{% docs int_client_intelligence_account_users__account_user_products_of_interest %}
The list of products reconciled from all marketing interactions of the account user.
{% enddocs %}
