# ddd_int_terminations

{% docs ddd_int_terminations__termination_id %}
Unique Identifier of the Termination itself
{% enddocs %}

{% docs ddd_int_terminations__termination_impact %}
Impact of termination, primary values are Regrettable / Non-Regrettable.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_impact_id %}
Technical ID of Termination Impact.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_description %}
Termination description adding extra detail to the termination reason.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_reason %}
Termination Reason.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_created_at %}
Timestamp when termination was requested.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_reason_id %}
Unique identifier of the termination reason. Doesn't exist for EOR contracts.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__termination_end_date %}
Final date when the contract termination was effective
{% enddocs %}

{% docs ddd_int_terminations__termination_updated_at %}
Timestamp when termination details were last updated.
Null for EOR Employees.
{% enddocs %}

{% docs ddd_int_terminations__is_termination_executed %}
Flag indicating if termination has been executed
{% enddocs %}

{% docs ddd_int_terminations__termination_initiated_by %}
Indicates whether termination was initiated by Client or Worker.
Null for EOR Employees.
{% enddocs %}