# int_contract_activity_daily

{% docs int_contract_activity_daily__unique_key %}
Primary key
{% enddocs %}

{% docs int_contract_activity_daily__date %}
Any day from 2018 until current date. This is the base date that should be used for any analytics.
{% enddocs %}

{% docs int_contract_activity_daily__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

{% docs int_contract_activity_daily__contract_id %}
ID of the contract. Unique identifier.
{% enddocs %}

{% docs int_contract_activity_daily__client_profile_id %} 
Profile id of the deel admin managing the contract in the client side. FK to the profile table when profile_type = client.
{% enddocs %}

{% docs int_contract_activity_daily__client_legal_entity_id %}
Client legal entity ID
{% enddocs %}

{% docs int_contract_activity_daily__worker_profile_id %}
ID of the worker profile. Valid for all worker types. FK to the profile table.
{% enddocs %}

{% docs int_contract_activity_daily__organization_id %}
ID of the organization that the worker works for. FK to the organizations table.
{% enddocs %}

{% docs int_contract_activity_daily__team_id %}
ID of the team of the organization that the worker works in. FK to the teams table.
{% enddocs %}

{% docs int_contract_activity_daily__hris_profile_id %}
ID of hris profile that the worker has for this contract in Deel platform. FK to the hris_profiles table.
{% enddocs %}

{% docs int_contract_activity_daily__eor_id %}
ID of Deel Entity that is used to hire the worker. Only valid for eor workers.
{% enddocs %}

{% docs int_contract_activity_daily__status %}
Contract status shown in deel platform. Status of a contract is not the same as activation of a contract.
{% enddocs %}

{% docs int_contract_activity_daily__job_title_name %}
Job title written during the contract creation.
{% enddocs %}

{% docs int_contract_activity_daily__country %}
Country of the contract. The country that the contract is based legally.
{% enddocs %}

{% docs int_contract_activity_daily__state %}
State of the contract. The state that the contract is based legally.
{% enddocs %}

{% docs int_contract_activity_daily__is_new_on_date %}
Boolean flag to identify if a contract is new. We count contracts as new on the day of activation.
{% enddocs %}

{% docs int_contract_activity_daily__is_active_on_date %}
Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation.
{% enddocs %}

{% docs int_contract_activity_daily__is_abandoned_ic_contract_on_date %}
Returns true if it has been more than 4 months since last invoice submission for that ic contract for the date of concern
{% enddocs %}

{% docs int_contract_activity_daily__eor_is_internal %}
Boolean flag to identify if contract is deel internal eor contract.
{% enddocs %}

{% docs int_contract_activity_daily__eor_is_payroll_active %}
Boolean showing whether the eor contract has an active payroll
{% enddocs %}

{% docs int_contract_activity_daily__is_shielded %}
Boolean flag to identify if contract is shielded. Only IC contracts can be shielded.
{% enddocs %}

{% docs int_contract_activity_daily__count_total_invoices_paid_at_per_worker %}
Total number of invoices paid per worker
{% enddocs %}

{% docs int_contract_activity_daily__ic_is_premium_active_on_date %}
Shows true if the premium feature is enabled for the contract on the analyzed date
{% enddocs %}

{% docs int_contract_activity_daily__ic_is_eligible_for_advance_on_date %}
Shows true if contract is eligible for deel advance. This is only available for ic.
{% enddocs %}

{% docs int_contract_activity_daily__is_terminated %}
Boolean flag to identify if a contract is terminated on a given date. We utilize the termination_end_date to capture the actual termination record.
{% enddocs %}

{% docs int_contract_activity_daily__is_first_day_of_work %}
Boolean flag to identify if a contract began work on a given day. This field correlates to the start_date value associated with the contract.
{% enddocs %}

{% docs int_contract_activity_daily__is_contract_ended %}
Boolean flag to identify if a contract stopped work on a given day. This field correlates to the end_date value associated with the contract.
{% enddocs %}

{% docs int_contract_activity_daily__last_login_date %}
Date when the worker last logs in to platform. 
{% enddocs %}

{% docs int_contract_activity_daily__is_last_day_of_login %}
Boolean indicating if the worker has the last login to the platform on a given date.
{% enddocs %}

{% docs int_contract_activity_daily__is_last_day_of_work %}
Boolean indicating if the last day of employment happens on a given date. This is only available for gp and hris contracts.
{% enddocs %}

{% docs int_contract_activity_daily__is_first_day_of_payment %}
Boolean indicating if the first day of payment happens on a given date
{% enddocs %}

{% docs int_contract_activity_daily__is_last_day_of_payment %}
Boolean indicating if the last day of payment happens on a given date
{% enddocs %}

{% docs int_contract_activity_daily__worker_name %}
Full name of the worker.
{% enddocs %}

{% docs int_contract_activity_daily__worker_email %}
Email of the worker.
{% enddocs %}

{% docs int_contract_activity_daily__worker_country %}
The country where the worker is based. This could be different than contarct country.
{% enddocs %}

{% docs int_contract_activity_daily__client_name %}
Full name of the deel admin in the client side that manages this contract.
{% enddocs %}

{% docs int_contract_activity_daily__client_email %}
Email of the deel admin in the client side that manages this contract.
{% enddocs %}

{% docs int_contract_activity_daily__client_country %}
The country of the deel admin in the client side that manages this contract.
{% enddocs %}

{% docs int_contract_activity_daily__hiring_country %}
Derived field for where the hiring country of the contract is.
{% enddocs %}

{% docs int_contract_activity_daily__is_termination_addressable %}
Boolean flag to identify if the termination that occurred on a given date was due to an addressable reason. 
{% enddocs %}

{% docs int_contract_activity_daily__ic_is_multirate_active_on_date %}
Boolean flag to identify if the ic contract has multirate active on the given date
{% enddocs %}

{% docs int_contract_activity_daily__annualized_compensation_estimated_usd %}
The estimated annual gross compensation in USD. The FX rate used for conversion is the rate of the given date. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale
{% enddocs %}

{% docs int_contract_activity_daily__compensation_rate_usd %}
The compensation rate (gross value) in USD. The FX rate used for conversion is the rate of the given date.
{% enddocs %}

{% docs int_contract_activity_daily__annualized_earnings_usd %}
It is the annualized amount, in USD, for the contract's earnings based in the paid invoices 
for the last three months from the last paid invoice. The FX rate used for conversion is the rate of the given date.
{% enddocs %}

{% docs int_contract_activity_daily__contract_owning_legal_entity_deel_region %}
Deel Region of the legal entity country that the contract is legally tied to.
Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types.
{% enddocs %}

{% docs int_contract_activity_daily__has_ic_health_insurance_on_date %}
Shows true if the ic health insurance is active for the contract on the analyzed date
{% enddocs %}

{% docs int_contract_activity_daily__cor_count_manual_approvals_on_date %}
Number of manual COR approvals made per the given contract and given date
{% enddocs %}

{% docs int_contract_activity_daily__cor_count_automatic_approvals_on_date %}
Number of automatic COR approvals made per the given contract and given date
{% enddocs %}

{% docs int_contract_activity_daily__has_multiple_signatories %}
Shows true if the contract was created with multiple client signatories. This is currently an ic only feature.
{% enddocs %}
