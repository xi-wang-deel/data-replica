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

{% docs int_dbt_models__table_reference %}
Combined string using table database, schema, and name
{% enddocs %}

{% docs int_dbt_models__num_columns_defined %}
The number of columns that are defined on a model yml file
{% enddocs %}

{% docs int_dbt_models__num_columns_described %}
The number of defined columns with a description present
{% enddocs %}

{% docs int_dbt_models__num_columns_undescribed %}
The difference between columns defined and columns described
{% enddocs %}

{% docs int_dbt_models__is_group_assigned %}
Returns TRUE if the model has a dbt group assigned
{% enddocs %}

{% docs int_dbt_models__is_testing_required %}
Returns TRUE if a model is either in the staging directory or containing multiple model dependencies
{% enddocs %}
