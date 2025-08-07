# int_pms_cycle_state_log

{% docs int_pms_cycle_state_log__effective_from %}
Timestamp marking when the system entered the current state.
{% enddocs %}

{% docs int_pms_cycle_state_log__effective_to %}
Timestamp marking when the system left the current state (or the current time if still active).
{% enddocs %}

{% docs int_pms_cycle_state_log__is_first_state %}
Boolean flag (TRUE/FALSE) indicating if this row is the first state recorded for the cycle_id.
{% enddocs %}

{% docs int_pms_cycle_state_log__is_last_state %}
Boolean flag (TRUE/FALSE) indicating if this row is the final state recorded for the cycle_id.
{% enddocs %}

{% docs int_pms_cycle_state_log__prev_state %}
The previous state name before the transition
{% enddocs %}

{% docs int_pms_cycle_state_log__prev_state_order %}
Numeric sequence number assigned to the prev_state based on its logical order in the process (1–10).
{% enddocs %}

{% docs int_pms_cycle_state_log__state_change_type %}
Classification of the state transition: ADVANCEMENT if moving to a higher state order, REVERSION if moving to a lower state order, or NULL if no change detected.
{% enddocs %}

{% docs int_pms_cycle_state_log__state_elapsed_minutes %}
Time spent in the current state before moving to the next one, measured in minutes (rounded to 2 decimal places).
{% enddocs %}

{% docs int_pms_cycle_state_log__state_order %}
Numeric sequence number assigned to the current state based on its logical order in the process (1–10).
{% enddocs %}


