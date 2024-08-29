
# int_all_contracts_activity

{% docs int_all_contracts_activity__unique_key %}
Primary key
{% enddocs %}

{% docs int_all_contracts_activity__date %}
Any day from 2018 until current date
{% enddocs %}

{% docs int_all_contracts_activity__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

{% docs int_all_contracts_activity__contract_id %}
ID of the contract
{% enddocs %}

{% docs int_all_contracts_activity__client_profile_id %}
Client profile ID
{% enddocs %}

{% docs int_all_contracts_activity__contractor_profile_id %}
Link to the contractor profile ID
{% enddocs %}

{% docs int_all_contracts_activity__client_legal_entity_id %}
Client legal entity ID
{% enddocs %}

{% docs int_all_contracts_activity__organization_id %}
Organization ID
{% enddocs %}

{% docs int_all_contracts_activity__is_shielded %}
Boolean flag to identify if contract is shielded. Only IC contracts can be shielded.
{% enddocs %}

{% docs int_all_contracts_activity__is_internal %}
Boolean flag to identify if contract is deel internal eor contract.
{% enddocs %}

{% docs int_all_contracts_activity__is_active %}
Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation.
{% enddocs %}

{% docs int_all_contracts_activity__is_new %}
Boolean flag to identify if a contract is new. We count contracts as new on the day of activation.
{% enddocs %}

{% docs int_all_contracts_activity__is_terminated %}
Boolean flag to identify if a contract is terminated on a given date. We utilize the termination_end_date to capture the actual termination record.
{% enddocs %}

{% docs int_all_contracts_activity__is_first_day_of_work %}
Boolean flag to identify if a contract began work on a given day. This field correlates to the start_date value associated with the contract.
{% enddocs %}

{% docs int_all_contracts_activity__is_contract_ended %}
Boolean flag to identify if a contract stopped work on a given day. This field correlates to the end_date value associated with the contract.
{% enddocs %}

{% docs int_all_contracts_activity__is_termination_addressable %}
Boolean flag to identify if the termination that occurred on a given date was due to an addressable reason. 
{% enddocs %}

{% docs int_all_contracts_activity__is_abandoned_ic_contract %}
Returns true if it has been more than 4 months since last invoice submission for that ic contract for the date of concern
{% enddocs %}

{% docs int_all_contracts_activity__count_total_invoices_paid_at_per_worker %}
Total number of invoices paid per worker
{% enddocs %}

{% docs int_all_contracts_activity__ic_is_premium_active_on_date %}
Shows true if the premium feature is enabled for the contract on the analyzed date
{% enddocs %}

{% docs int_all_contracts_activity__ic_is_eligible_for_advance %}
Shows true if contract is eligible for deel advance. This is only available for ic.
{% enddocs %}

{% docs int_all_contracts_activity__worker_country %}
The country which corresponds to the contract of the worker
{% enddocs %}

{% docs int_contract_milestone_dates__is_contract_created %}
Boolean indicating if the contract was created on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_worker_signature_completed_on_date %}
Boolean indicating if the contract was signed by the worker on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_client_signature_completed_on_date %}
Boolean indicating if the contract was signed by the client on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__invitation_date %}
Date when email invitation was sent to contract
{% enddocs %}

{% docs int_contract_milestone_dates__sign_up_date %}
Date when contract completed sign-up onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__additional_docs_submitted_date %}
Date when contract completed Additional Docs submission onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__compliance_docs_submitted_date %}
Date when contract completed Compliance docs submission onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__bank_details_completed_date %}
Date when contract completed Bank details submission onboarding step
{% enddocs %}

{% docs int_contract_milestone_dates__is_worker_invited_on_date %}
Boolean indicating if the contract was invited to Deel via email on a given date
{% enddocs %}

{% docs int_contract_milestone_dates__is_sign_up_completed_on_date %}
Boolean indicating if the contract completed the sign-up onboarding step on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_additional_docs_completed_on_date %}
Boolean indicating if the contract completed the Additional Docs Submission onboarding step on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_compliance_docs_completed_on_date %}
Boolean indicating if the contract contract completed the Compliance Docs Submission onboarding step on a given date.
{% enddocs %}

{% docs int_contract_milestone_dates__is_bank_details_completed_on_date %}
Boolean indicating if the contract contract completed the Bank Details Submission onboarding step on a given date.
{% enddocs %}

{% docs int_all_contracts_activity__last_login_date %}
Date when the worker last logs in to platform. 
{% enddocs %}

{% docs int_all_contracts_activity__is_last_day_of_login %}
Boolean indicating if the worker has the last login to the platform on a given date.
{% enddocs %}

{% docs int_all_contracts_activity__is_last_day_of_work %}
Boolean indicating if the last day of employment happens on a given date. This is only available for gp and hris contracts.
{% enddocs %}

{% docs int_all_contracts_activity__annualized_earnings_usd_365d_ago %}
It is the annualized amount, in USD, for the contract's earnings based in the paid invoices for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd). Amount from last 365 days in order to create cohort analysis on compensation data.
{% enddocs %}

