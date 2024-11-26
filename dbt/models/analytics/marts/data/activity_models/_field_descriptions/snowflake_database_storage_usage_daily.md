# snowflake_database_storage_usage_daily

{% docs snowflake_database_storage_usage_daily__is_sandbox_db %}
A boolean flag that indicates if the record refers to a SANDBOX database, this calculation
is done checking if the database name has the prefix "SAND_".
{% enddocs %}

{% docs snowflake_database_storage_usage_daily__is_pr_db %}
A boolean flag that indicates if the record refers to a PR CI testing database, this calculation
is done checking if the database name has the prefix "PR".
{% enddocs %}

{% docs snowflake_database_storage_usage_daily__is_month_final_state %}
A boolean flag that represents if the record is the month latest state snapshot.
{% enddocs %}

{% docs snowflake_database_storage_usage_daily__group_database_name %}
A calculated String which groups the databased by its general types, where
databases that have is_pr_db equals to true are grouped as "PR", while databases which
have is_sandbox_db equals to true will be grouped as "SANDBOX" all the other databases will
use its original database name. 
{% enddocs %}

{% docs snowflake_database_storage_usage_daily__average_total_storage_gigabytes %}
A sum of average_database_gigabytes and average_failsafe_gigabytes.
{% enddocs %}


