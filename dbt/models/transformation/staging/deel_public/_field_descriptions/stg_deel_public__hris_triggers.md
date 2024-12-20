# stg_deel_public__hris_triggers

{% docs deel_public_hris_triggers__hris_triggers_id %}
Primary key for the HRIS trigger table
{% enddocs %}

{% docs deel_public_hris_triggers__repeat_interval %}
Interval between each trigger execution in seconds when the trigger type is set to repeat
{% enddocs %}

{% docs deel_public_hris_triggers__hris_workflow_id %}
The workflow ID associated with this trigger
{% enddocs %}

{% docs deel_public_hris_triggers__hris_trigger_type_id %}
The trigger type ID linked to this trigger
{% enddocs %}

{% docs deel_public_hris_triggers__next_step_id %}
Reference to the next step in the workflow for this trigger
{% enddocs %}

{% docs deel_public_hris_triggers__offset_direction %}
Defines the offset direction as before or after a reference event
{% enddocs %}

{% docs deel_public_hris_triggers__date_offset %}
Number of units to be used for the offset calculation
{% enddocs %}

{% docs deel_public_hris_triggers__offset_units %}
Defines the units for the date offset (e.g., days, weeks)
{% enddocs %}

{% docs deel_public_hris_triggers__is_fully_defined %}
Indicates whether the trigger is fully defined
{% enddocs %}

{% docs deel_public_hris_triggers__assigned_event %}
Field associated with the event that triggers this workflow step
{% enddocs %}

{% docs deel_public_hris_triggers__trigger_condition %}
JSON field defining the conditions under which the trigger fires
{% enddocs %}

{% docs deel_public_hris_triggers__execution_count %}
Total number of times this trigger is set to execute
{% enddocs %}

{% docs deel_public_hris_triggers__remaining_execution_count %}
Number of executions remaining for this trigger
{% enddocs %}

{% docs deel_public_hris_triggers__recurrence_rule %}
JSON field specifying the recurrence rule for the trigger's execution frequency
{% enddocs %}

{% docs stg_deel_public__hris_triggers__condition_mapping %}
The `condition_scheme` column contains the underlying workflow trigger data, extracted from the JSON field `trigger_condition->>selectedConditionScheme`. This column categorizes the type of condition that triggers the workflow. The possible values are:

- **DATA_CHANGE**: Corresponds to data changes in dropdown options (e.g., when a specific data field, such as job title, is modified)
- **DATE_OFFSET**: Represents a time-based condition (e.g., "On <fieldname>", such as triggering a workflow based on a date offset)
- **DATA_MATCH**: Refers to when a field matches a specified condition in the dropdown (e.g., triggering when a certain field value meets the condition)

This column can be used in conjunction with the `display_name` field to provide insights into the specific conditions that trigger workflows
{% enddocs %}

{% docs deel_public_hris_triggers__trigger_description %}
Description of the trigger.
{% enddocs %}

{% docs deel_public_hris_triggers__trigger_field %}
Field that got triggered. E.g, 'dateOfBirth'.
{% enddocs %}

{% docs deel_public_hris_triggers__trigger_type %}
Type of the trigger. E.g, 'date'.
{% enddocs %}
