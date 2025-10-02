# int_hris_profiles

{% docs int_hris_profiles__is_hris_profile_active %}
Boolean retuns true if hris profile has at least 1 active contract attach to it
{% enddocs %}

{% docs int_hris_profiles__is_hris_profile_misclass_assesment_eligible %}
Boolean returns true if hris profile has at least 1 active IC contract attach to it doesn't have shield or premium
{% enddocs %}

{% docs int_hris_profiles__has_misclassification_assessment %}
Boolean returns true if hris profile has a misclassification_assessment
{% enddocs %}

{% docs int_hris_profiles__eor_equity_enabled_as_type %}
Type of grant that the profile is enabled to Equity service. (Deel or direct grant)
{% enddocs %}

{% docs int_hris_profiles__has_active_eor_contract %}
True if the hris profile has at least 1 active eor contract
{% enddocs %}

{% docs int_hris_profiles__has_multiple_active_eor_contracts %}
True if the hris profile has more than 1 active eor contract
{% enddocs %}

{% docs int_hris_profiles__has_active_non_eor_contracts %}
True if the hris profile has active contracts other than eor
{% enddocs %}

{% docs int_hris_profiles__has_active_contracts_from_multiple_countries %}
True if the hris profile has active contracts from multiple countries
{% enddocs %}

{% docs int_hris_profiles__is_hris_profile_eor_equity_enabled %}
True if the hris profile is enabled for eor equity service
{% enddocs %}

{% docs int_hris_profiles__is_hris_profile_equity_eligible %}
True if the hris profile is equity eligible. 
Profiles are not eligible if any of the below is met:
- only has active shield contract
- has active eor contract but the hris profile is not enabled for eor equity service
{% enddocs %}

{% docs int_hris_profiles__latest_contract_deactivated_at %}
Latest deactivation date contract that the hris profile has. Null if there is still active contracts for that profile.
{% enddocs %}

{% docs int_hris_profiles__activated_at %}
Activation date of the hris profile. Taken as the creation date or the start date of the first contract if this date is earlier.
{% enddocs %}

{% docs int_hris_profiles__deactivated_at %}
Deactivation date of the hris profile. 
This date is set if 6 months passed after the latest deactivation of the contract that belong to this profile.
{% enddocs %}

{% docs int_hris_profiles__app_experience %}
App UX the worker sees. Only contains a value if it's different from the standard one.
{% enddocs %}

{% docs int_hris_profiles__is_app_experience_lightweight %}
True if the worker doesn't have any associated contracts. 
{% enddocs %}

{% docs int_hris_profiles__has_ic_health_insurance %}
True if the worker has ic health insurance feature
{% enddocs %}

{% docs int_hris_profiles__has_approved_master_equity_grant %}
True if the worker has master equity grants manually approved by deel team. This is different than having a standard added equity grant as those
do not need Deel approval to be added.
{% enddocs %}

{% docs int_hris_profiles__direct_reports_with_active_contracts_count %}
Count of the worker's child hris_profile_ids with active contracts. Derived from hris_relationships table.
{% enddocs %}

{% docs int_hris_profiles__direct_reports_count %}
Count of the worker's child hris_profile_ids, regardless of their contract status. This should match the Admin worker profile page.
{% enddocs %}

{% docs int_hris_profiles__has_active_direct_reports %}
True if the worker has any child hris_profile_id with active contracts (active_direct_reports > 0)
{% enddocs %}

{% docs int_hris_profiles__has_active_manager %}
True if the worker has any parent hris_profile_id with active contracts (active_direct_reports > 0)
{% enddocs %}

{% docs int_hris_profiles__has_direct_reports %}
True if the worker has any child hris_profile_id, regardless of their contract status. This is determined by checking if the direct_reports_count for the worker is greater than 0.
{% enddocs %}

{% docs int_hris_profiles__is_department_filled %}
True if the worker has any department field filled.
{% enddocs %}

