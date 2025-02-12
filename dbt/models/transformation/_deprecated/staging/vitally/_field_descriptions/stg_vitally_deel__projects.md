
{% docs stg_vitally_deel_projects__project_id %}
Vitally's unique ID for the Project
{% enddocs %}

{% docs stg_vitally_deel_projects__organization_id %}
Internal Deel Organization ID.
{% enddocs %}

{% docs stg_vitally_deel_projects__owner_id %}
The ID of the Vitally Admin who owns the Project
{% enddocs %}

{% docs stg_vitally_deel_projects__project_category_id %}
The ID of the Vitally Project Category.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_status_id %}
The ID of the Vitally Project Status.
{% enddocs %}

{% docs stg_vitally_deel_projects__vitally_link %}
Custom link to the Vitally Project external UI.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_name %}
The name of the project.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_status %}
Name of status that the project is in.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_category %}
The name of the Project's category.
{% enddocs %}

{% docs stg_vitally_deel_projects__country %}
Country Name recorded as a custom trait on project object. Recorded through custom trait - vitally.custom.gp.
{% enddocs %}

{% docs stg_vitally_deel_projects__duration_in_days %}
The number of days between the project's start date and its completion date. If the project is not completed yet, then the current date is used.
{% enddocs %}

{% docs stg_vitally_deel_projects__employees_onboarded %}
Count of employee onboarded in a GP project. Custom trait from - vitally.custom.onboarded.
{% enddocs %}

{% docs stg_vitally_deel_projects__target_start_date %}
The date the Project is targeted to start.
{% enddocs %}

{% docs stg_vitally_deel_projects__actual_start_date %}
The date the Project was actually started
{% enddocs %}

{% docs stg_vitally_deel_projects__actual_completion_date %}
The date the Project was actually completed.
{% enddocs %}

{% docs stg_vitally_deel_projects__target_completion_date %}
The date the Project is targeted to complete.
{% enddocs %}

{% docs stg_vitally_deel_projects__planned_go_live_date %}
Planned Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.gpDate.
{% enddocs %}

{% docs stg_vitally_deel_projects__actual_go_live_date %}
Actual Go Live Date recorded as a custom trait on project object. From custom trait - vitally.custom.actualGoLiveDate.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_planned_go_live_set %}
True if the planned_go_live_date is not null.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_actual_go_live_set %}
True if the actual_go_live_date field is not null.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_actual_go_live_by_planned_go_live %}
True if the actual_go_live_date is less than or equal to the planned_go_live_date.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_abandoned %}
True if the project status is equal to 'Cancelled'.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_active %}
True if the project status is equal to 'On Track'.
{% enddocs %}

{% docs stg_vitally_deel_projects__archived_at %}
Datetime the Project was deleted.
{% enddocs %}

{% docs stg_vitally_deel_projects__created_at %}
Datetime the Project was created.
{% enddocs %}

{% docs stg_vitally_deel_projects__updated_at %}
Timestamp the Project was last updated.
{% enddocs %}

{% docs stg_vitally_deel_projects__is_project_completed %}
Returns TRUE if the actual_completion_date is not null.
{% enddocs %}

{% docs stg_vitally_deel_projects__project_entity_id %}
The Deel Entity ID passed to the project through custom trait - vitally.custom.entityId.
{% enddocs %}
