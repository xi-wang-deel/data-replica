# ddd_int_employment_terms

{% docs ddd_int_employment_terms__client_legal_entity_id %}
Unique Identifier of the Deel Client Legal Entity. A single organization can have multiple legal entities.
{% enddocs %}

{% docs ddd_int_employment_terms__contract_id %}
Unique Identifier of the Worker Contract
{% enddocs %}

{% docs ddd_int_employment_terms__contract_oid %}
Unique Identifier of the Worker Contract (hashed string)
{% enddocs %}

{% docs ddd_int_employment_terms__hris_employment_id %}
Unique Identifier of the HRIS Employment. 
This is not unique, as a single HRIS Employment can change details (e.g. compensation) over-time. 
Refer to the unique_key column for unique Employment Terms.
{% enddocs %}

{% docs ddd_int_employment_terms__deel_people_id %}
HRIS Profile ID of the Worker
{% enddocs %}

{% docs ddd_int_employment_terms__organization_id %}
Unique Identifier of the Deel Client Organization (company). A single organization can have multiple legal entities.
{% enddocs %}

{% docs ddd_int_employment_terms__organization_uuid %}
Unique Identifier of the Deel Client Organization (company) in UUID format
{% enddocs %}

{% docs ddd_int_employment_terms__team_id %}
Unique identifier of the Team that the worker contract is part of.
{% enddocs %}

{% docs ddd_int_employment_terms__user_id %}
User ID of Worker
{% enddocs %}

{% docs ddd_int_employment_terms__worker_id %}
Worker ID of the Worker
{% enddocs %}

{% docs ddd_int_employment_terms__annualized_compensation_estimated %}
Estimated Annual Compensation.
{% enddocs %}

{% docs ddd_int_employment_terms__compensation_currency %}
Compensation Currency.
{% enddocs %}

{% docs ddd_int_employment_terms__compensation_rate %}
Raw compensation amount, not necessarily scaled to annual.
{% enddocs %}

{% docs ddd_int_employment_terms__compensation_scale %}
Frequency (Hourly / Daily / Monthly / Etc.) in which worker gets paid.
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
Flag indicating if compensation_scale is hourly.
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
Employment hiring status of the worker. Possible statuses include: 

draft - Quote is still a draft
quote_requires_changes - Quote requires changes regarding worker details, contract details, etc.
pending_invite - Pending an invitation to be sent to the worker
invited - Invitation to join Deel has been sent to the worker
onboarding - Worker is currently onboarding (e.g. pending signatures or document submissions)
onboarding_at_risk - Worker onboarding is at risk, i.e. close to deadlines
onboarding_overdue - Worker onboarding steps (e.g. signatures, documents) are overdue
onboarded - Worker is fully-onboarded
active - Worker is active i.e. working
offboarding - Worker is offboarding
inactive - Worker is no longer active

{% enddocs %}

{% docs ddd_int_employment_terms__actual_end_date %}
Actual End Date of Contract.
This field is only filled if the contract's end date has already transpired.
It may be  different from the expected end date (e.g. Termination took a while to process, or expected end date is on a weekend/holiday, etc.)
{% enddocs %}

{% docs ddd_int_employment_terms__end_date %}
The actual end date of the contract if actual end date is available. Otherwise, the expected end date of the contract.
In the Employment Terms table, this only corresponds to what is set in the Employment Terms - these details may have changed
in a future Employment Term for the contract.
{% enddocs %}

{% docs ddd_int_employment_terms__expected_end_date %}
The expected end date of the contract based on the agreed terms of employment/termination.
Examples include a.) fixed-term contracts, or b.) contracts with an in-progress termination
{% enddocs %}

{% docs ddd_int_employment_terms__start_date %}
Contract Start Date corresponding to what is set in the Employment Terms
{% enddocs %}

{% docs ddd_int_employment_terms__payroll_department %}
Department within the organization. Applicable for Global Payroll contracts.
{% enddocs %}

{% docs ddd_int_employment_terms__payroll_division %}
Division within the organization. Applicable for Global Payroll contracts.
{% enddocs %}

{% docs ddd_int_employment_terms__work_statement_id %}
Worker Statement ID related to the contract
{% enddocs %}

{% docs ddd_int_employment_terms__employment_term_status %}
The status of the employment term. Can be one of the following: (active, outdated, declined, upcoming, initial, pending)
{% enddocs %}
