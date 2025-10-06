# int_hris_termination_step_duration

{% docs int_hris_termination_step_duration_unique_key %}
Unique key for each row
{% enddocs %}

{% docs int_hris_termination_step_duration_termination_details_id %}
FK to termination details table
{% enddocs %}

{% docs int_hris_termination_step_duration_action %}
Name of termination step
{% enddocs %}

{% docs int_hris_termination_step_duration_is_current_step %}
Boolean to mark current step
{% enddocs %}

{% docs int_hris_termination_step_duration_is_final_step %}
Boolean for if this is final step
{% enddocs %}

{% docs int_hris_termination_step_duration_created_at %}
Timestamp for when termination record entered this step
{% enddocs %}

{% docs int_hris_termination_step_duration_minutes_in_step %}
Number of minutes that termination was in that step
{% enddocs %}
