
# int_ops_workbench_daily_user_status

{% docs int_ops_workbench_daily_user_status__unique_key %}
Primary surrogate key
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__ops_users_id %}
Foreign key, linked to ops workbench user id
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__online_duration_seconds %}
Duration of user being in online status for the given day in seconds
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__online_duration_minutes %}
Duration of user being in online status for the given day in minutes
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__online_duration_hours %}
Duration of user being in online status for the given day in hours
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__offline_duration_seconds %}
Duration of user being in offline status for the given day in seconds
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__offline_duration_minutes %}
Duration of user being in offline status for the given day in minutes
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__offline_duration_hours %}
Duration of user being in offline status for the given day in hours
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__total_duration_seconds %}
Sum of online and offline durations for user and day in seconds
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__date %}
Day for a given user
{% enddocs %}
