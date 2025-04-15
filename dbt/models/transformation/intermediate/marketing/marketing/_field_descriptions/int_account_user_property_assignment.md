# int_account_user_property_assignment

{% docs int_account_user_property_assignment__unique_key %}
Surrogate key based on account_user_id | property_assigned_at | property
{% enddocs %}

{% docs int_account_user_property_assignment__property %}
The property assignment of the account user e.g., marketing_qualified reason
{% enddocs %}

{% docs int_account_user_property_assignment__property_assigned_at %}
The timestamp of when the account user stamped with the property assigned.
{% enddocs %}

{% docs int_account_user_property_assignment__property_value %}
The context of the property assigned e.g., Content Download, Website Direct Demo
{% enddocs %}

{% docs int_account_user_property_assignment__property_event_payload %}
The payload of last event that triggered the property assignment.
{% enddocs %}

{% docs int_account_user_property_assignment__products_of_interest %}
The primary products the user has shown interest in at the time of a propery being assigned
{% enddocs %}
