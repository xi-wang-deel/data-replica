# int_account_user_marketing_qualification

{% docs int_account_user_marketing_qualification__unique_key %}
Surrogate key based on account_user_id | property_assigned_at | property
{% enddocs %}

{% docs int_account_user_marketing_qualification__marketing_qualified_at %}
The timestamp of when the account user was marketing qualified
{% enddocs %}

{% docs int_account_user_marketing_qualification__marketing_qualified_reason %}
The reason the user is considered marketing qualified, e.g., Content Download, Website Direct Demo
{% enddocs %}

{% docs int_account_user_property_assignment__property_event_payload %}
The payload of last event that triggered the property assignment.
{% enddocs %}

{% docs int_account_user_marketing_qualification__products_of_interest %}
The primary products the user has shown interest in at the time of a propery being assigned
{% enddocs %}
