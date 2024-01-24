# int_deel_hr__hris_profiles

{% docs int_deel_hr_hris_profiles__is_hris_profile_active %}
Boolean retuns true if hris profile has at least 1 active contract attach to it
{% enddocs %}

{% docs int_deel_hr_hris_profiles__is_hris_profile_equity_eligible %}
Boolean returns true if hris profile has at least 1 active contract attach to it (any type)
that is not only a shield contract or not only an eor contract that is not equity enabled profile
{% enddocs %}

{% docs int_deel_hr_hris_profiles__is_hris_profile_misclass_assesment_eligible %}
Boolean returns true if hris profile has at least 1 active IC contract attach to it doesn't have shield or premium
{% enddocs %}

{% docs int_deel_hr_hris_profiles__has_misclassification_assessment %}
Boolean returns true if hris profile has a misclassification_assessment
{% enddocs %}

{% docs int_deel_hr_hris_profiles__is_equity_enabled_eor_profile %}
Boolean returns true if hris profile is an eor equity enabled hris profile
{% enddocs %}

{% docs int_deel_hr_hris_profiles__eor_equity_enabled_at %}
Timestamp when the profile became equity enabled.
{% enddocs %}

{% docs int_deel_hr_hris_profiles__has_manual_equity %}
Shows whether the source of the equity is manual
{% enddocs %}

{% docs int_deel_hr_hris_profiles__has_equity_from_carta %}
Shows whether the source of the equity is Carta
{% enddocs %}


# int_hr_integrations_sync_attempts

{% docs int_hr_integrations_sync_attempts %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns sync attempts against HRIS integrations. One row per sync attempt.
{% enddocs %}
