# stg_data_observability__looker_data_dictionary

{% docs stg_data_observability_looker_data_dictionary__pk %}
Table Primary Key
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__model_name %}
Indicates the name of the data model to which the Looker field item belongs.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__explore_name %}
Indicates the name of the explore associated with the field. An explore in Looker allows users to query and analyze data from a specific view or set of views.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__original_view %}
Specifies the original view from which the field is derived.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__view_name %}
Specifies the new view name assigned to the table in the join.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__view_label %}
Represents the label or display name of the view to which the Looker field belongs. View labels provide a human-readable identifier for views within Looker.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__snowflake_source_table %}
Indicates  the Snowflake table sourcing the lookml view.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_category %}
Categorizes the field into Dimensions or Measures based on its characteristics or purpose. Field categories help organize and classify fields for easier navigation and analysis.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_type %}
Describes the data type of the field. Field types specify the kind of data that can be stored in a particular field, such as text, numeric, date, etc.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_full_name %}
Presents the full name or identifier of the field in Looker (view + field name)
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_original_full_name %}
Presents the full original name or identifier of the field in Looker (original view name + field name)
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_name %}
Denotes the name or identifier of the field. Field names are used to reference specific fields when querying or analyzing data.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_description %}
Provides a description or explanation of the purpose and meaning of the field. Field descriptions help users understand the significance of each field.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_full_label %}
Represents the full label or display name of the field.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_short_label %}
Indicates a shortened or abbreviated label for the field.
{% enddocs %}
          
{% docs stg_data_observability_looker_data_dictionary__macro_label_short %}
Refers to a shortened or abbreviated label to be used by the create_lookml macro. 
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_group_label %}
Specifies the label or category under which the field is grouped.
{% enddocs %}
          
{% docs stg_data_observability_looker_data_dictionary__macro_field_group_label %}
Refers to a the field_group label to be used by the create_lookml macro.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_sql %}
Contains the SQL code or expression associated with the field .
{% enddocs %}
          
{% docs stg_data_observability_looker_data_dictionary__lookml_link %}
Provides a link or reference to the LookML definition associated with the field.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_lookml_layer %}
LookML layering allows for organizing code into flexible layers, enabling dimensions and logic to be defined and refined across multiple views. This field defines the `field_layer` which can be base, refinements, or extended layers, enhancing code readability and modularity within Looker projects.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_view_lookml_directory %}
View Directory in the Looker project.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_view_lookml_link %}
View Lookml Link in the Looker project
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__num_times_historically_used %}
ndicates the number of times the field has been used within Looker reports, dashboards, or queries. This metric helps assess the popularity and relevance of the field in data analysis.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__is_field_hidden %}
Flags whether the field is hidden or not visible by default in Looker interfaces, such as reports or dashboards. Hidden fields are typically used for internal calculations or intermediate steps.
{% enddocs %}
          
{% docs stg_data_observability_looker_data_dictionary__is_field_primary_key %}
Indicates whether the field serves as a primary key within the associated table or dataset. Primary keys uniquely identify each record in a table and are essential for data integrity.
{% enddocs %}

{% docs stg_data_observability_looker_data_dictionary__field_inserted_at %}
Specifies the timestamp or date when the field was inserted or added to the table.
{% enddocs %}
          
{% docs stg_data_observability_looker_data_dictionary__field_tags %}
Contains tags or metadata associated with the field. Field tags provide additional context or classification for organizing and searching fields.
{% enddocs %}
