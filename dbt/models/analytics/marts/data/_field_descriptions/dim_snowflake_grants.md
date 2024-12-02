# dim_snowflake_grants

{% docs dim_snowflake_grants__unique_key %}
A unique has key generated based on the fields role_id, grantee_name and role_type.
{% enddocs %}

{% docs dim_snowflake_grants__grantee_type %}
Snowflake grantee type, at this column we can observe the values ROLE and USER.
{% enddocs %}

{% docs dim_snowflake_grants__is_grantee_disabled %}
A boolean flag the indicates if the Snowflake grant is currently valid.
{% enddocs %}


