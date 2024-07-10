# Snowflake Column Usage 

{% docs snowflake_column_usage__query_id %}
Unique ID of the query
{% enddocs %}

{% docs snowflake_column_usage__user_name %}
Snowflake user who accessed the table/column. If the query is a Looker query, shows the Snowflake user name of the Looker
user who ran the query.
{% enddocs %}

{% docs snowflake_column_usage__user_name_raw %}
Actual Snowflake user who accessed the table/column. For Looker queries, user_name_raw = 'LOOKER_USER'.
{% enddocs %}

{% docs snowflake_column_usage__user_email %}
Email of the user who accessed the table/column. If the query is a Looker query, shows the email of the Looker
user who ran the query.
{% enddocs %}

{% docs snowflake_column_usage__query_start_time %}
Query Start Time
{% enddocs %}

{% docs snowflake_column_usage__reference %}
Full name of the table including database, schema, and table name proper.
{% enddocs %}

{% docs snowflake_column_usage__db %}
Database of the table queried
{% enddocs %}

{% docs snowflake_column_usage__table_schema %}
Schema of the table queried
{% enddocs %}

{% docs snowflake_column_usage__table_name %}
Name of the table queried
{% enddocs %}

{% docs snowflake_column_usage__column_name %}
Name of the column queried
{% enddocs %}

{% docs snowflake_column_usage__is_looker_query %}
Boolean indiciating whether the query was run via Looker.
{% enddocs %}

{% docs snowflake_column_usage__is_sensitive %}
Boolean indiciating whether a column holds sensitive information.
{% enddocs %}

{% docs snowflake_table_usage__is_sensitive %}
Boolean indiciating whether a table holds sensitive information. Returns true if at least one column in the table is sensitive.
{% enddocs %}

{% docs snowflake_column_usage__is_explicit_select %}
Boolean indiciating whether the column was explicitly used in the query. If FALSE, column was selected as part of a "select *".
Note: May incorrectly appear as TRUE if a column of the same name from a different table was selected as part of the query.
{% enddocs %}

{% docs snowflake_column_usage__is_human_user %}
Column indicating if query was performed by an actual human user, and not one of Deel's automated mechanisms (e.g. DBT, Airflow)
{% enddocs %}
