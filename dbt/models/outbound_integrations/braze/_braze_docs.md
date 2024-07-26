{% docs braze_users_organizations__property_changed %}
True if the property has been changed since the last sync, and should be updated in the braze_users table
{% enddocs %}

{% docs braze_users_organizations__role %}
The user's role in the organization, e.g. ORGANIZATION_ADMIN
{% enddocs %}

{% docs braze_users_organizations__is_eligible_for_deel_advance %}
True if the profile is eligible for Deel advance
{% enddocs %}

{% docs braze_users_organizations__active_eor_country_list %}
List of countries where the organization has at least one active EOR contract 
{% enddocs %}

{% docs braze_users_organizations__active_ic_country_list %}
List of countries where the organization has at least one active IC contract 
{% enddocs %}

{% docs braze_users_organizations__active_gp_country_list %}
List of countries where the organization has at least one active GP contract 
{% enddocs %}

{% docs braze_users_organizations__active_immigration_country_list %}
List of countries where the organization has at least one active immigration contract 
{% enddocs %}

{% docs braze_users_organizations__has_active_immigration %}
True if the organization has at least one active immigration contract 
{% enddocs %}

{% docs braze_users_organizations__max_num_eors_by_country %}
What's the highest number of EORs the organizations has in the same country
{% enddocs %}

{% docs braze_users_organizations__has_had_timeoff_request %}
True if the organization has had a time-off request
{% enddocs %}

{% docs braze_users_organizations__has_used_workflows %}
True if the organization has used the workflows feature
{% enddocs %}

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

{% docs braze_users_organizations__account_owner_name %}
Account owner of organization in salesforce
{% enddocs %}

{% docs braze_users_organizations__account_owner_email_alias %}
Email alias of account owner of organization in salesforce
{% enddocs %}

{% docs braze_users_organizations__dhr_setup_date %}
Date of Deel HR setup. Setup is defined as the moment an organization moves all workers to Deel HR
{% enddocs %}

{% docs braze_users_organizations__dhr_aha_date %}
Date of organization's aha moment.
Aha moment is defined as the moment an organization approves a time-off request for the first time
{% enddocs %}

{% docs braze_users_organizations__dhr_habit_date %}
Date at which an organization is considered to be habitually using Deel HR. 
Organizations are considered to be habitual users once they have completed 5 Deel HR actions
{% enddocs %}