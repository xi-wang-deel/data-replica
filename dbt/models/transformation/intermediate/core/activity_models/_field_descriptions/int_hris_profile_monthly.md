# int_hris_profile_monthly

{% docs int_hris_profile_monthly__number_of_equity_grants_added_on_platform %}
Total number of equity grants that the hris profile has on platform added directly from deel
{% enddocs %}

{% docs int_hris_profile_monthly__number_of_equity_grants_from_third_party %}
Total number of equity grants that the hris profile has on platform added by third party (Carta/Ledgy)
{% enddocs %}

{% docs int_hris_profile_monthly__total_number_of_equity_grants %}
Total number of equity grants that the hris profile has on platform 
{% enddocs %}

{% docs int_hris_profile_monthly__activated_at %}
Activation date of the hris profile. Taken as the creation date or the start date of the first contract if this date is earlier.
{% enddocs %}

{% docs int_hris_profile_monthly__deactivated_at %}
Deactivation date of the hris profile. 
This date is set if 6 months passed after the latest deactivation of the contract that belong to this profile.
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_contract_on_date %}
True if there are any active contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_eor_contract_on_date %}
True if there are any active eor contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_gp_contract_on_date %}
True if there are any active GP contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_ic_contract_on_date %}
True if there are any active IC contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_shield_contract_on_date %}
True if there are any active Shield contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_peo_contract_on_date %}
True if there are any active PEO contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_hris_contract_on_date %}
True if there are any active HRIS contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_active_non_eor_contracts_on_date %}
True if there are any active contracts other than eor this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__has_multiple_active_eor_contracts_on_date %}
True if there are more than 1 active eor contracts this profile has on the given date
{% enddocs %}

{% docs int_hris_profile_monthly__eor_equity_enabled_as_type %}
Type of grant that the profile is enabled to Equity service. (Deel or direct grant)
{% enddocs %}

{% docs int_hris_profile_monthly__is_hris_profile_eor_equity_enabled_on_date %}
True if the hris profile is enabled for eor equity service on a given date
{% enddocs %}

{% docs int_hris_profile_monthly__is_hris_profile_equity_eligible_on_date %}
True if the hris profile is equity eligible on a given date. 
Profiles are not eligible if any of the below is met:
- only has active shield contract
- has active eor contract but the hris profile is not enabled for eor equity service
{% enddocs %}

{% docs int_hris_profile_monthly__latest_contract_deactivated_at %}
Latest deactivation date contract that the hris profile has. Null if there is still active contracts for that profile.
{% enddocs %}

{% docs int_hris_profile_monthly__has_approved_master_equity_grant_on_date %}
True if the worker has master equity grants manually approved by deel team on a given date. This is different than having a standard added equity grant as those
do not need Deel approval to be added.
{% enddocs %}

{% docs int_hris_profile_monthly__equity_onboarding_source %}
Onboarding source of the equity grant profile
{% enddocs %}