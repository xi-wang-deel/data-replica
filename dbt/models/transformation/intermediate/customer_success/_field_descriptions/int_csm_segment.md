# int_csm_segment

{% docs int_csm_segment__csm_segment %}
This field represents the CSM tier assigned to an organization based on its ARR, size, product usage, and strategic potential. It helps determine the level of support a client receives.
Segments can be: L1, L2, L3 & Pooled Scale combined with the segment enriched value, which could be: ENT, MM, SMB.
Overall the rules are defined as followed:
- L1: High-value accounts with ARR ≥ $159K
- L2: Mid-tier accounts with ARR between $35K and $159K, or accounts using PEO/GP products below $159K.
- L3: Smaller accounts with ARR between $7.5K and $35K, including IC-only accounts between $20K and $35K. Also accounts that have only EOR, but more than 1 contract.
- Pooled Scale: Low-ARR accounts (mostly SMB/MM) with ARR below $20K or $7.5K depending on product type (e.g., IC-only, EOR, SHIELD/COR, Deel IT). Also accounts with 1 single EOR.
The final values can be: ENT L1, ENT L2, etc. Except for Scale Pooled, which are always classified as SMB Scaled Pooled.
{% enddocs %}

{% docs int_csm_segment__count_gp_contracts_active %}
Count of active contracts of contract type main: GP.
{% enddocs %}

{% docs int_csm_segment__count_peo_contracts_active %}
Count of active contracts of contract type main: PEO.
{% enddocs %}

{% docs int_csm_segment__count_shielded_contracts_active %}
Count of active contracts of contract type main: shield.
{% enddocs %}

{% docs int_csm_segment__count_eor_contracts_active %}
Count of active contracts of contract type main: EOR.
{% enddocs %}

{% docs int_csm_segment__count_usp_contracts_active %}
Count of active contracts of contract type main: USP.
{% enddocs %}

{% docs int_csm_segment__count_total_contracts_active %}
Count of total active contracts.
{% enddocs %}

{% docs int_csm_segment__total_arr %}
Annual recurring revenue.
{% enddocs %}

{% docs int_csm_segment__total_arr_non_saas %}
Annual recurring revenue where the revenue stream has is_saas is not true.
{% enddocs %}

{% docs int_csm_segment__total_arr_saas %}
Annual recurring revenue where the revenue stream has is_saas as true.
{% enddocs %}

{% docs int_csm_segment__total_deel_it_arr_saas %}
Annual recurring revenue where the revenue stream has is_saas as true and business unit is Deel IT.
{% enddocs %}

{% docs int_csm_segment__total_contractor_saas_arr %}
Annual recurring revenue where the revenue stream has is_saas as true and business unit is Contractor.
{% enddocs %}

{% docs int_csm_segment__total_saas_arr_without_deel_it %}
Annual recurring revenue where the revenue stream has is_saas as true and excludes the business unit Deel IT.
{% enddocs %}

{% docs int_csm_segment__is_org_ic_only %}
Flag set to true if the organization only has active contracts of type IC. 
{% enddocs %}

{% docs int_csm_segment__is_org_it_only %}
Flag set to true if the organization only has active contracts of type Deel IT. 
{% enddocs %}

{% docs int_csm_segment__is_one_eor_only %}
Flag set to true if the organization only has one active EOR contract.
{% enddocs %}