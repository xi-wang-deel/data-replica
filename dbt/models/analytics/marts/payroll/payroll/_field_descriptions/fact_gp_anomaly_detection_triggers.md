# fact_gp_anomaly_detection_triggers

{% docs fact_gp_anomaly_detection_triggers__hris_trigger_type_id %}
HRIS trigger type ID
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__hris_triggers_id %}
Primary key for the HRIS trigger table
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__hris_workflow_id %}
hris workflow primary key
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__organization_id %}
associates a workflow to an organization so the data will be queries only from this org
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__is_fully_defined %}
Indicates whether the trigger is fully defined
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__offset_direction %}
Defines the offset direction as before or after a reference event
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__offset_units %}
Defines the units for the date offset (e.g., days, weeks)
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__repeat_interval %}
Interval between each trigger execution in seconds when the trigger type is set to repeat
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__trigger_description %}
Description of the trigger.
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__trigger_field %}
Field that got triggered. E.g, 'dateOfBirth'.
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__trigger_type %}
Type of the trigger. E.g, 'date'.
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__last_triggered_at %}
last time the workflow was executed
{% enddocs %}

{% docs fact_gp_anomaly_detection_triggers__next_trigger_at %}
next time the workflow should be triggered, it is used to determine when we need to trigger it again in case of a REPEAT trigger.
{% enddocs %}