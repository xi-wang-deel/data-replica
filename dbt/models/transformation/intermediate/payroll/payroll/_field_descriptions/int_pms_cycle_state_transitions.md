# int_pms_cycle_state_transitions

{% docs int_pms_cycle_state_transitions__prev_state_created_at %}
Timestamp of when the previous state started.
{% enddocs %}

{% docs int_pms_cycle_state_transitions__state_created_at %}
Timestamp of when the current state started.
{% enddocs %}

{% docs int_pms_cycle_state_transitions__is_first_state_change %}
Boolean flag (TRUE/FALSE) indicating whether this is the first state change in the cycle.
{% enddocs %}

{% docs int_pms_cycle_state_transitions__is_last_state_change %}
Boolean flag (TRUE/FALSE) indicating whether this is the most recent (last) state change in the cycle.
{% enddocs %}

{% docs int_pms_cycle_state_transitions__prev_state %}
Name of the previous state before the current transition (null for the first state change).
{% enddocs %}

{% docs int_pms_cycle_state_transitions__prev_state_order %}
Numeric order of the previous state, based on the defined process order (1–10).
{% enddocs %}

{% docs int_pms_cycle_state_transitions__change_type %}
Type of transition: ADVANCEMENT if moving to a higher state order, REVERSION if moving to a lower state order.
{% enddocs %}

{% docs int_pms_cycle_state_transitions__elapsed_minutes %}
Duration in minutes between the previous state and the current state. Calculated as the difference between prev_state_created_at and state_created_at.
{% enddocs %}

{% docs int_pms_cycle_state_transitions__state_order %}
Numeric order of the current state, based on the defined process order (1–10).
{% enddocs %}

