# stg_deel_public__advance_eligibility_intervals

{% docs stg_deel_public__advance_eligibility_intervals__eligibility_check_id %}
Id of eligibility check.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contractor_id %}
Link to profile table where profile_type = 'contractor'.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contract_id %}
Link to contracts table.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__client_name %}
Name of client.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contract_type %}
Type of contract.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__current_payment_cycle_length %}
Contract payment cycle at the moment of eligibility check.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__max_payment_cycle_length_threshold %}
Payment cycle threshold defined by eligibility rules.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__payments_count %}
The number of payments contractor received.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__min_payments_threshold %}
The number of payments threshold defined by eligibility rules.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__has_eligible_cycle_length %}
True if payment cycle ≤ 1 month.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__has_payment_continuity %}
True if contractor is in continuous engagement with their organization for at least 2 months. The 2 months period starts from the first payment start date, not contract creation. 
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_eligible_contract_type %}
True if contractor is on a fixed or PAYG contract (if PAYG, must be time-based).
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_not_pending_termination %}
True if contract was not terminated or pending termination. If pending termination, the termination date should be at least 1 cycle out.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_eligible_organization %}
True if organization is not on the blacklist for Deel Advance.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_contract_eligible_for_advance %}
Sums up (logical AND) all contract related criteria — the ones that are grouped under contract property. If all criteria are true, then it is true. If at least one is false, then it is false.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_kyc_verified %}
True if contractor is KYC verified.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contract_end_at %}
Timestamp when contract ends.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__created_at %}
Timestamp when eligibility check was initiated.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__validity_start_at %}
Timestamp when contractor became eligible for advance.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__validity_end_at %}
Timestamp when eligibility for advance ended. Open rows (validity_end = NULL) would describe currently eligible contractors, closed rows intervals of eligibility that happened in the past.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__last_checked_at %}
Check can be initiated several times for contractor. Timestamp when last check was initiated.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__updated_at %}
Timestamp the record was last updated
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__last_check_details %}
JSON blob of details of latest eligibility check
{% enddocs %}