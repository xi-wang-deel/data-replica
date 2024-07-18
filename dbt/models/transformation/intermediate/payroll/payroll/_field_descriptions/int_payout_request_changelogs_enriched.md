# int_payout_request_changelogs_enriched

{% docs int_payout_request_changelogs_enriched__payout_request_changelogs_id %}
Table PK
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__payout_request_id %}
Reference to payout request ID
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__user_id %}
The id associated with a user's account which can contain more than a user profile id 
associated with it. This is only used in the back-end of the app
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__action %}
Action done by user ID in the payout request
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__user_email %}
Email for the action's user
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__payout_request_action_created_at %}
Date when the payout changelog was created
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__payout_request_action_deleted_at %}
Date when the payout changelog was deleted
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__is_prm %}
TRUE if the action's owner is PRM on the month of the payout request 
{% enddocs %}

{% docs int_payout_request_changelogs_enriched__is_cfm %}
TRUE if the action's owner is CFM on the month of the payout request
{% enddocs %}
