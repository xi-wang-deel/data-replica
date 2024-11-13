# snowflake_database_storage_usage_daily

{% docs snowflake_database_storage_usage_daily__is_sandbox_db %}
A boolean flag that indicates if the record refers to a SANDBOX database, this calculation
is done checking if the database name has the prefix "SAND_".
{% enddocs %}

{% docs snowflake_database_storage_usage_daily__is_pr_db %}
A boolean flag that indicates if the record refers to a PR CI testing database, this calculation
is done checking if the database name has the prefix "PR".
{% enddocs %}
