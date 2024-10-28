{% docs int_dbt_models__parent_directory %}
Parent directory for all models within the models/analytics or models/transformation directories (ie. marts, intermediate, staging)
{% enddocs %}

{% docs int_dbt_models__sub_directory %}
Sub directory within the marts, intermediate, and staging directories
{% enddocs %}

{% docs int_dbt_models__num_model_dependencies %}
Number of dependencies, specifically the node dependency object
{% enddocs %}

{% docs int_dbt_models__model_dependencies %}
Array of nodes that the parent node is dependent on
{% enddocs %}

{% docs int_dbt_models__child_references %}
Array of downstream nodes that reference the given node
{% enddocs %}

{% docs int_dbt_models__num_child_references %}
Number of downstream models that reference the given node
{% enddocs %}

{% docs int_dbt_models__table_reference %}
Combined string using table database, schema, and name
{% enddocs %}

{% docs int_dbt_models__num_columns %}
The number of columns that are active present in the Snowflake Information Schema
{% enddocs %}

{% docs int_dbt_models__num_columns_defined %}
The number of columns that are defined on a model yml file and active in Snowflake
{% enddocs %}

{% docs int_dbt_models__num_columns_undefined %}
The number of columns that are not defined on a model yml file, but present in the Snowflake Information Schema
{% enddocs %}

{% docs int_dbt_models__num_columns_overdefined %}
The number of columns that are defined on a model yml file, but NOT present in the Snowflake Information Schema
{% enddocs %}

{% docs int_dbt_models__num_columns_described %}
The number of defined and active columns with a description present

( we remove whitespace and cases where the description is "" or 'TBD')
{% enddocs %}

{% docs int_dbt_models__num_columns_undescribed %}
The number of columns that are active in Snowflake, but lack a description

( we remove whitespace and cases where the description is "" or 'TBD')
{% enddocs %}

{% docs int_dbt_models__is_group_assigned %}
Returns TRUE if the model has a dbt group assigned
{% enddocs %}

{% docs int_dbt_models__is_testing_required %}
Returns TRUE if a model is either in the staging directory or containing multiple model dependencies
{% enddocs %}
