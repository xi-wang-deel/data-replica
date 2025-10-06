# stg_deel_hr_suite__activity_logs

{% docs stg_deel_hr_suite__activity_logs__activity_logs_id %}
Primary key (UUID)
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__subject_id %}
ID of the subject this activity relates to
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__created_by_hris_organization_user_id %}
HRIS Organization User ID who created/performed the activity
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__organization_id %}
Deel Organization ID (internal)
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__subject_type_slug %}
Type of subject (e.g., goal, milestone, user)
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__activity_type_slug %}
Type of activity performed (e.g., create, update, delete)
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__updated_at %}
Timestamp when the activity was last updated
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__created_at %}
Timestamp when the activity was created
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__new_state %}
New state of the subject after the activity
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__changed_fields %}
List of fields that were changed during the activity
{% enddocs %}

{% docs stg_deel_hr_suite__activity_logs__old_state %}
Previous state of the subject before the activity
{% enddocs %}
