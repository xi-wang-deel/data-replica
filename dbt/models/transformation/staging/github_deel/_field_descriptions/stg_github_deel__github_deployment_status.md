# stg_github_deel__github_deployment_status


{% docs stg_github_deel__github_deployment_status__deployment_status_id %}
Unique identifier for the deployment status.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__deployment_id %}
Foreign key to the related deployment record.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__creator_id %}
ID of the user who created the deployment status.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__environment %}
The environment to which this deployment status applies (e.g., production, staging).
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__state %}
The current state of the deployment (e.g., success, failure, in_progress).
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__description %}
Optional text description of the deployment status.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__is_deleted %}
Boolean flag indicating if the record was marked as deleted by Fivetran.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__created_at %}
Timestamp when the deployment status was created.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status__updated_at %}
Timestamp when the deployment status was last updated.
{% enddocs %}

{% docs stg_github_deel__github_deployment_status___fivetran_synced %}
Timestamp when the record was last synced by Fivetran.
{% enddocs %}



