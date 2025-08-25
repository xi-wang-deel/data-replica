# stg_sentry__project_access

{% docs stg_sentry__project_access__pk %}
Surrogate PK to associate access permissions with a specific project.
{% enddocs %}

{% docs stg_sentry__project_access__project_id %}
Unique identifier for the Sentry project. This ID is used to associate access permissions with a specific project.
{% enddocs %}

{% docs stg_sentry__project_access__access %}
The level of access granted to a user or group for the associated Sentry project. Common access levels include read, write, and admin privileges.
{% enddocs %}

{% docs stg_sentry__project_access___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__project_access___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}
