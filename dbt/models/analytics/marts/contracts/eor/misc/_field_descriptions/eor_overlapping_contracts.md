
# EOR Overlapping Contracts 

{% docs eor_overlapping_contracts__unique_key %}
Unique Key comprised of the two overlapping contracts' OIDs
{% enddocs %}

{% docs eor_overlapping_contracts__employee_profile_id %}
Employee Profile ID with overlapping contracts
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_id %}
Contract ID of the first occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_oid %}
Contract OID of the first occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_id %}
Contract ID of the second occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_oid %}
Contract OID of the first occurring contract
{% enddocs %}

{% docs eor_overlapping_contracts__days_to_resolution %}
Number of days until resolution date. Resolution date is the earliest among when termination was requested, or when one contract became inactive.
If this is negative, it means a termination was already requested before the overlap began.
{% enddocs %}

{% docs eor_overlapping_contracts__days_to_resolution_via_termination %}
Number of days until resolution date specifically via termination. Resolution date is when the termination was requested.
If this is negative, it means a termination was already requested before the overlap began.
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_resolution_status %}
Exact status of the first contract when it became inactive.
{% enddocs %}

{% docs eor_overlapping_contracts__is_resolved %}
TRUE if the overlap has been resolved.
{% enddocs %}

{% docs eor_overlapping_contracts__is_termination_in_progress_or_completed %}
TRUE if at least one of the contracts has an ongoing or completed termination.
{% enddocs %}

{% docs eor_overlapping_contracts__is_true_overlap %}
TRUE if the actual start and end dates of the contracts overlap. 
If FALSE, then the start and end dates don't overlap, but contracts were in-progress at the same time. 
This may happen when the second contract has been fully signed, and we are simply waiting for its start date to lapse.
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_resolution_status %}
Exact status of the second contract when it became inactive.
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_end_at %}
End date of first contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_in_progress_at %}
First occurence of when the first contract became active 
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_out_of_progress_at %}
Last occurrence of when the first contract became inactive
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_start_at %}
Start date of the first contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_termination_requested_at %}
Timestamp when termination was requested for the first contract
{% enddocs %}

{% docs eor_overlapping_contracts__resolved_at %}
Earliest time among when termination was requested, or when one contract became inactive.
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_end_at %}
End date of second contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_in_progress_at %}
First occurence of when the second contract became active 
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_out_of_progress_at %}
Last occurrence of when the second contract became inactive
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_start_at %}
Start date of the second contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_termination_requested_at %}
Timestamp when termination was requested for the second contract
{% enddocs %}

{% docs eor_overlapping_contracts__soonest_contract_end_at %}
Earliest end date between the contracts
{% enddocs %}

{% docs eor_overlapping_contracts__soonest_termination_requested_at %}
Earliest termination request date between the contracts
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_country %}
Contract country of the first overlapping contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_country %}
Contract country of the second overlapping contract
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_hrx_owners %}
HRX Country owners of the first contract country
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_hrx_owners %}
HRX Country owners of the second contract country
{% enddocs %}

{% docs eor_overlapping_contracts__all_hrx_owners %}
All HRX Country owners of both contracts consolidated
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_current_status %}
Current status of first contract overlapping contract
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_current_status %}
Current status of second contract overlapping contract
{% enddocs %}

{% docs eor_overlapping_contracts__is_proactive_alert %}
Indicates whether the overlapping contracts satisfy the following criteria:

One contract is onboarding or finished onboarding, while the other contract has an SOW countersigned by the client.
{% enddocs %}

{% docs eor_overlapping_contracts__is_risk_alert %}
Indicates whether the overlapping contracts satisfy the following criteria:

Both contracts are fully countersigned, and the difference between one contract's end date and the other's start date is < 90 days.
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_onboarding_start_at %}
Date when first contract started onboarding
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_onboarding_start_at %}
Date when second contract started onboarding
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_sow_signed_at %}
Date when first contract SOW was signed by client
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_sow_signed_at %}
Date when second contract SOW was signed by client
{% enddocs %}

{% docs eor_overlapping_contracts__first_contract_countersigned_at %}
Date when first contract was fully countersigned
{% enddocs %}

{% docs eor_overlapping_contracts__second_contract_countersigned_at %}
Date when second contract was fully countersigned
{% enddocs %}