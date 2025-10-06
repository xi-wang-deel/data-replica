# stg_deel_hr_suite__completion_scopes

{% docs stg_deel_hr_suite__completion_scopes__completion_scopes_id %}
Primary key (UUID)
{% enddocs %}

{% docs stg_deel_hr_suite__completion_scopes__completion_id %}
Foreign key referencing the Completion table
{% enddocs %}

{% docs stg_deel_hr_suite__completion_scopes__scopeable_id %}
Polymorphic Deel model ID
{% enddocs %}

{% docs stg_deel_hr_suite__completion_scopes__scopeable_type_slug %}
Polymorphic Deel model name (e.g. “Assignment”, “Journey”, etc.)
{% enddocs %}

{% docs stg_deel_hr_suite__completion_scopes__created_at %}
Auto Generated Creation timestamp
{% enddocs %}

{% docs stg_deel_hr_suite__completion_scopes__updated_at %}
Auto Generated Updation timestamp
{% enddocs %}
