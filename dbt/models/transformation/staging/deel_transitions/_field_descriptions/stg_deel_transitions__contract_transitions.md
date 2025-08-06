# stg_deel_transitions__contract_transitions

{% docs deel_transitions__contract_transitions__contract_transition_id %}
PK of the table
{% enddocs %}

{% docs deel_transitions__contract_transitions__mass_contract_transition_id %}
ID of mass transition null if not a mass transition
{% enddocs %}

{% docs deel_transitions__contract_transitions__old_contract_oid %}
The contract id that the transition is initiated from
{% enddocs %}

{% docs deel_transitions__contract_transitions__new_contract_oid %}
The contract oid that the old contract is transitioning into
{% enddocs %}

{% docs deel_transitions__contract_transitions__old_contract_type %}
Type of the old contract.
{% enddocs %}

{% docs deel_transitions__contract_transitions__old_contract_type_main %}
Type of the old contract.
1. IC: Pay as you go or Fixed-term or Milestone
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs deel_transitions__contract_transitions__new_contract_type %}
Type of the new contract that the old contract is transitioning into
{% enddocs %}

{% docs deel_transitions__contract_transitions__new_contract_type_main %}
Type of the new contract that the old contract is transitioning into:
1. IC: Pay as you go or Fixed-term or Milestone
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs deel_transitions__contract_transitions__transition_status %}
Status of the transition. When status is TERMINATION_COMPLETED or CANCELLED it means that the transition is no longer in progress.
All successfully finished transitions are marked as TERMINATION_COMPLETED.
{% enddocs %}

{% docs deel_transitions__contract_transitions__created_at %}
Timestamp when the transition record is created
{% enddocs %}

{% docs deel_transitions__contract_transitions__updated_at %}
Timestamp when the transition is updated
{% enddocs %}
