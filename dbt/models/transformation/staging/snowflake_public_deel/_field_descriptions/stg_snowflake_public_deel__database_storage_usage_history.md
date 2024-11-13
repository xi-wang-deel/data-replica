# stg_snowflake_public__columns

{% docs stg_snowflake_public_deel__database_storage_usage_history__unique_key %}
A composed hashed unique key generated based on the following fields: usage_date, account_name,
organization_name and database_id.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__usage_date %}
The reference usage date, which represents the day of the Snowflake database storage state.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__account_name %}
The readable name of the Snowflake account to which the database belongs to.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__region %}
The AWS region where the Snowflake account is hosted.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__account_locator %}
An account locator is an identifier assigned by Snowflake when the account is created.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__database_id %}
The Snowflake database identifier.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__database_name %}
The Snowflake database name associated to the record's storage metric.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__average_database_bytes %}
The size of the Database in bytes for the record's usage_date, every record represents the current size
of the database for the given date.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__average_failsafe_bytes %}
The size of the Database Failsafe in bytes for the record's usage_date, every record represents the current
size of the database for the given date. Fail-safe is a data recovery service that is provided on a best effort 
basis and is intended only for use when all other recovery options have been attempted,  It is for use only by Snowflake 
to recover data that may have been lost or damaged due to extreme operational failures.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__average_database_gigabytes %}
The size of the Database in gigabytes for the record's usage_date, every record represents the current
size of the database for the given date.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__average_failsafe_gigabytes %}
The size of the Database Failsafe in gigabytes for the record's usage_date, every record represents the current
size of the database for the given date. Fail-safe is a data recovery service that is provided on a best effort 
basis and is intended only for use when all other recovery options have been attempted,  It is for use only by Snowflake 
to recover data that may have been lost or damaged due to extreme operational failures.
{% enddocs %}

{% docs stg_snowflake_public_deel__database_storage_usage_history__deleted %}
The data when the database was deleted from Snowflake, it's used because even a database is deleted we still might
have failsafe data.
{% enddocs %}
