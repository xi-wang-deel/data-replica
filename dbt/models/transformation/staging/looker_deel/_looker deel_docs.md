# stg_looker_deel_role

{% docs stg_looker_deel_role__role_id %}
The Looker assigned ID value for the role
{% enddocs %}

{% docs stg_looker_deel_role__role_name %}
The name for the Looker user role
{% enddocs %}

{% docs stg_looker_deel_role__role_price %}
The current cost attributed to each role, based on Deel's contract with Looker:
| Role(s)                                      | Price  |
|----------------------------------------------|--------|
| admin, sub_admin, developer, edit dashboards | $64.61 |
| user                                         | $37.48 |
| download permission, alternate_login, viewer | $3.23  |
{% enddocs %}


# stg_looker_deel_users

{% docs stg_looker_deel_users__user_id %}
Looker user ID
{% enddocs %}

{% docs stg_looker_deel_users__email %}
Email associated to the Looker user's account
{% enddocs %}

{% docs stg_looker_deel_users__is_disabled %}
Returns TRUE if the Looker user is disabled
{% enddocs %}

{% docs stg_looker_deel_users__is_presumed_looker_employee %}
TBD
{% enddocs %}

{% docs stg_looker_deel_users__is_verified_looker_employee %}
TBD
{% enddocs %}

{% docs stg_looker_deel_users__max_login_at %}
Max timestamp from the 3 login values: google_login_at, email_login_at, saml_login_at 
{% enddocs %}


# stg_looker_deel__user_credential_embed

{% docs stg_looker_deel__user_credential_embed__is_embedded_user %}
The user is an embedded user and appears in the user_credential_embed table
{% enddocs %}
