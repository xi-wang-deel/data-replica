# stg_sentry__project_built_in_symbol_source

{% docs stg_sentry__project_built_in_symbol_source__project_id %}
Unique identifier for the Sentry project. This ID is used to associate built-in symbol sources with a specific project.
{% enddocs %}

{% docs stg_sentry__project_built_in_symbol_source__project_built_in_symbol_source %}
The source from which the built-in symbols are derived. This could represent a specific repository, package, or system component tied to the project.
{% enddocs %}

{% docs stg_sentry__project_built_in_symbol_source___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__project_built_in_symbol_source___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}
