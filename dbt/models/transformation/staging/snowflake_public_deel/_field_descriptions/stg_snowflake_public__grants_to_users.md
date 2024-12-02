# stg_snowflake_public__grants_to_users.md

{% docs stg_snowflake_public__grants_to_users__role_name %}
Snowflake role name which was granted to a user.
{% enddocs %}

{% docs stg_snowflake_public__grants_to_users__grantee_name %}
The user which received the Snowflake role usage grant.
{% enddocs %}

{% docs stg_snowflake_public__grants_to_users__granted_by %}
The name of the Snowflake user that has granted access to the grantee.
{% enddocs %}

{% docs stg_snowflake_public__grants_to_users__granted_on %}
A timestamp that represents the date when the access was granted to the user.
{% enddocs %}

{% docs stg_snowflake_public__grants_to_users__is_active %}
A boolean flag that indictes if the grant is currently active, this field is
true when revoked_on is null and false when revoked_on has a value.
{% enddocs %}

{% docs stg_snowflake_public__grants_to_users__revoked_on %}
A timestamp that represents the date when the access was revoked to the user.
{% enddocs %}
