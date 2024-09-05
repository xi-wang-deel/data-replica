# braze_users

{% docs braze_users__payload %}
A list of JSONs with all properties that have changed since the last sync. E.g. if the users last_name has changed:
[{
    "last_name": 'New Last Name'
}]
{% enddocs %}

{% docs braze_users__internally_updated_at %}
The last timestamp when our intermediate table was updated for the user in question. That is, one of their properties 
was changed in our internal database
{% enddocs %}

{% docs braze_users__updated_at %}
The last timestamp when the user's row in braze_users was changed. That is, the last time we sent data for this user to 
Braze
{% enddocs %}