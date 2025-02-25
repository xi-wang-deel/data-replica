# dim_gp_entities_historical

{% docs dim_gp_entities_historical__entity_prm %}
List of assigned PRMs at entity level
{% enddocs %}

{% docs dim_gp_entities_historical__entity_pim %}
List of assigned PIMs at entity level
{% enddocs %}

{% docs dim_gp_entities_historical__country_cfm %}
List of assigned CFMs at entity's country level
{% enddocs %}

{% docs dim_gp_entities_historical__deactivation_reason %}
Reason why entity has been deactivated
{% enddocs %}

{% docs dim_gp_entities_historical__deactivation_subreason %}
Subreason why entity has been deactivated
{% enddocs %}

{% docs dim_gp_entities_historical__deactivation_reason_additional_details %}
Custom additional details of entity deactivation
{% enddocs %}

{% docs dim_gp_entities_historical__payroll_implementation_tracker_board_id %}
Board Id at monday.com used for implementation tracker
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_cycle_action_state %}
Action state of the first regular payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_paid_at %}
The payment timestamp of the first regular payroll cycle.
For payroll cycles paid by DEEL, the timestamp is the first payout package type in the cycle, so it can be either the liability payment or the salary payment.
For payroll cycles paid by SELF (client), it is the timestamp when the client mark the cycle as paid
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_mark_completed_at %}
The payroll completion timestamp of the first regular payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_payment_method %}
The payment method (DEEL or SELF) for the first regular payroll cycle
{% enddocs %}