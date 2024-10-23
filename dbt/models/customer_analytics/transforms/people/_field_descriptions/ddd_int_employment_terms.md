# ddd_int_employment_terms

{% docs ddd_int_employment_terms__client_legal_entity_id %}
Client Legal Entity ID
{% enddocs %}

{% docs ddd_int_employment_terms__contract_id %}
Contract ID
{% enddocs %}

{% docs ddd_int_employment_terms__contract_oid %}
Contract OID
{% enddocs %}

{% docs ddd_int_employment_terms__hris_employment_id %}
HRIS Employment ID. This is not unique, as a single HRIS Employment can change details over-time. Refer to Unique Key.
{% enddocs %}

{% docs ddd_int_employment_terms__hris_profile_id %}
HRIS Profile ID of the Worker
{% enddocs %}

{% docs ddd_int_employment_terms__organization_id %}
Organization ID
{% enddocs %}

{% docs ddd_int_employment_terms__organization_uuid %}
Organization UUID
{% enddocs %}

{% docs ddd_int_employment_terms__team_id %}
Team ID of the contract
{% enddocs %}

{% docs ddd_int_employment_terms__user_id %}
User ID of the Worker
{% enddocs %}

{% docs ddd_int_employment_terms__worker_id %}
Worker ID of the Worker
{% enddocs %}

{% docs ddd_int_employment_terms__annualized_compensation_estimated %}
Estimated Annual Compensation
{% enddocs %}

{% docs ddd_int_employment_terms__compensation_currency %}
Compensation Currency
{% enddocs %}

{% docs ddd_int_employment_terms__compensation_rate %}
Compensation amount
{% enddocs %}

{% docs ddd_int_employment_terms__compensation_scale %}
Frequency (Hourly / Daily / Monthly / Etc.) in which worker gets paid
{% enddocs %}

{% docs ddd_int_employment_terms__contract_country %}
Contract Country
{% enddocs %}

{% docs ddd_int_employment_terms__contract_name %}
Name of Contract
{% enddocs %}

{% docs ddd_int_employment_terms__contract_scope %}
Job Scope of Contract
{% enddocs %}

{% docs ddd_int_employment_terms__contract_state %}
State (Location) of Contract
{% enddocs %}

{% docs ddd_int_employment_terms__effective_from %}
Date that Employment Term was effective from
{% enddocs %}

{% docs ddd_int_employment_terms__effective_to %}
Date that Employment Term is effective until
{% enddocs %}

{% docs ddd_int_employment_terms__is_active_employment_term %}
Flag indicating whether or not Employment term is currently active (only 1 active Employment Term per Contract)
{% enddocs %}

{% docs ddd_int_employment_terms__is_hourly_compensation %}
Flag indicating if compensation_scale is hourly
{% enddocs %}

{% docs ddd_int_employment_terms__is_primary %}
Indicates if the employment term is the primary one for the worker
{% enddocs %}

{% docs ddd_int_employment_terms__job_title %}
Job Title
{% enddocs %}

{% docs ddd_int_employment_terms__seniority_level %}
Employment seniority level
{% enddocs %}

{% docs ddd_int_employment_terms__unique_key %}
Unique Key for the Employment Term and its corresponding details
{% enddocs %}

{% docs ddd_int_employment_terms__worker_status %}
Worker Status
{% enddocs %}

{% docs ddd_int_employment_terms__actual_end_date %}
Actual End Date of Contract
{% enddocs %}

{% docs ddd_int_employment_terms__end_date %}
The actual end date of the contract if actual end date is available. Otherwise, the expected end date of the contract.
In the Employment Terms table, this only corresponds to what is set in the Employment Terms - these details may have changed
in a future Employment Term for the contract.
{% enddocs %}

{% docs ddd_int_employment_terms__expected_end_date %}
The expected end date of the contract based on the initially agreed terms of employment/termination.
{% enddocs %}

{% docs ddd_int_employment_terms__start_date %}
Contract Start Date corresponding to what is set in the Employment Terms
{% enddocs %}