
# stg_snowflake_security_monitoring__users_active

{% docs stg_snowflake_security_monitoring__users_active__default_warehouse %}
The default warehouse set for the Snowflake User
{% enddocs %}

{% docs stg_snowflake_security_monitoring__users_active__default_role %}
The default role for the Snowflake user
{% enddocs %}

{% docs stg_snowflake_security_monitoring__users_active__disabled %}
Returns TRUE if the Snowflake user is disabled, meaning they are not actively used and do not count towards our Snowflake costs
{% enddocs %}

{% docs stg_snowflake_security_monitoring__users_active__created_at %}
The timestamp for when the Snowflake user was created in our database
{% enddocs %}

{% docs stg_snowflake_security_monitoring__users_active__last_success_login %}
The timestamp for the last instance that the Snowflake user signed into the platform
{% enddocs %}

{% docs stg_snowflake_security_monitoring__users_active__is_service_user %}
This is a manual label that we apply to mark a user as a service account. This is accomplished by flagging any user with no email or an email of 'deel_data@letsdeel.com' 
{% enddocs %}
