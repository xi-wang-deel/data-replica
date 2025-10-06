# fact_pms_cycle_state_summary

{% docs fact_pms_cycle_state_summary__cycle_id %}
The cycle ID
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_any_state_to_canceled %}
Count of transitions from any state to CANCELED within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_any_state_to_deactivated %}
Count of transitions from any state to DEACTIVATED within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_canceled_to_previous_state %}
Count of transitions from CANCELED to any other state within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_completed_to_processing %}
Count of transitions from COMPLETED to PROCESSING within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_deactivated_to_previous_state %}
Count of transitions from DEACTIVATED to any other state, except CANCELLED, within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_inputs_submitted_to_gathering_inputs %}
Count of transitions from INPUTS SUBMITTED to GATHERING INPUTS within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_pending_approval_to_processing %}
Count of transitions from PENDING APPROVAL to PROCESSING within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_pending_outputs_to_processing %}
Count of transitions from PENDING OUTPUTS to PROCESSING within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_pending_review_to_gathering_inputs %}
Count of transitions from PENDING REVIEW to GATHERING INPUTS within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_pending_review_to_processing %}
Count of transitions from PENDING REVIEW to PROCESSING within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_processing_to_gathering_inputs %}
Count of transitions from PROCESSING to GATHERING INPUTS within the cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__count_transitions %}
Total number of state transitions per cycle
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_inputs_submitted %}
Duration in minutes the cycle spent in the INPUTS SUBMITTED state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_inputs_submitted_to_processing %}
Duration in minutes the cycle spent in all transitions from INPUTS SUBMITTED to PROCESSING state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_pending_approval %}
Duration in minutes the cycle spent in the PENDING APPROVAL state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_pending_approval_to_pending_outputs %}
Duration in minutes the cycle spent in all transitions from PENDING APPROVAL to PENDING OUTPUTS state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_pending_outputs %}
Duration in minutes the cycle spent in the PENDING OUTPUTS state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_pending_outputs_to_completed %}
Duration in minutes the cycle spent in all transitions from PENDING OUTPUTS to COMPLETED state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_pending_review %}
Duration in minutes the cycle spent in the PENDING REVIEW state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_pending_review_to_pending_approval %}
Duration in minutes the cycle spent in all transitions from PENDING REVIEW to PENDING APPROVAL state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_processing %}
Duration in minutes the cycle spent in the PROCESSING state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__minutes_processing_to_pending_review %}
Duration in minutes the cycle spent in all transitions from PROCESSING to PENDING REVIEW state
{% enddocs %}

{% docs fact_pms_cycle_state_summary__state_path %}
Concatenated string representing the sequence of state order values for the cycle,
    arranged chronologically based on the event sequence column.
    Each digit corresponds to the state's sequence number, and the string captures
    the complete path the cycle followed, including both forward advancements and reversions.
{% enddocs %}

{% docs fact_pms_cycle_state_summary__total_transition_elapsed_minutes %}
Total time the cycle spent to go from the first to the last PMS state
{% enddocs %}
