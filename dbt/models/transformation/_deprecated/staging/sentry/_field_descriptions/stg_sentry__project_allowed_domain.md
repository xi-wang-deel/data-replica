# stg_sentry__project_allowed_domain

{% docs stg_sentry__project_allowed_domain__project_id %}
Unique identifier for the Sentry project. This ID is used to associate allowed domains with a specific project.
{% enddocs %}

{% docs stg_sentry__project_allowed_domain__allowed_domain %}
The domain that is allowed to access the associated Sentry project. This field ensures that only users from specified domains can access the project.
{% enddocs %}

{% docs stg_sentry__project_allowed_domain___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__project_allowed_domain___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}
