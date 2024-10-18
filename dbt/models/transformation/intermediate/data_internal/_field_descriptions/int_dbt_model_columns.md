{% docs int_dbt_model_columns__column_name %}
The name of the column on the dbt model
{% enddocs %}

{% docs int_dbt_model_columns__description %}
The contents of the dbt column description
{% enddocs %}

{% docs int_dbt_model_columns__has_unique_test %}
Returns TRUE if a the column has a unique test set up
{% enddocs %}

{% docs int_dbt_model_columns__has_not_null_test %}
Returns TRUE if the column has a not_null test set up
{% enddocs %}

{% docs int_dbt_model_columns__is_primary_key_tested %}
Returns TRUE if a column has both unique and not_null testing applied
{% enddocs %}

{% docs int_dbt_model_columns__is_column_defined %}
Returns TRUE if a column is defined on a model yml file
{% enddocs %}

{% docs int_dbt_model_columns__is_column_described %}
Returns TRUE if a column is defined and has a description present

( we remove whitespace and cases where the description is "" or 'TBD')
{% enddocs %}

{% docs int_dbt_model_columns__is_column_active %}
Returns TRUE if a column is actively present in the Snowflake Information Schema
{% enddocs %}

{% docs int_dbt_model_columns__column_tests %}
Array of the tests applied to a give column
{% enddocs %}

{% docs int_dbt_model_columns__column_test_type %}
Array of the test types applied to a given column (ie. unique, not_nul)
{% enddocs %}
