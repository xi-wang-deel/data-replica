
## stg_looker_deel_users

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
A user identified as a Looker employee.
{% enddocs %}

{% docs stg_looker_deel_users__is_verified_looker_employee %}
User is identified as an employee of Looker who has been verified via Looker corporate authentication.
{% enddocs %}

{% docs stg_looker_deel_users__email_login_at %}
Max timestamp for the last user login using email address.
{% enddocs %}

{% docs stg_looker_deel_users__google_login_at %}
Max timestamp for the last user login using google account.
{% enddocs %}

{% docs stg_looker_deel_users__saml_login_at %}
Max timestamp for the last user login using third part SAML provider.
{% enddocs %}


{% docs stg_looker_deel_users__max_login_at %}
Max timestamp from the 3 login values: google_login_at, email_login_at, saml_login_at.
{% enddocs %}

{% docs stg_looker_deel_users___fivetran_synced %}
Max timestamp from when data was synched by Fivetran.
{% enddocs %}
