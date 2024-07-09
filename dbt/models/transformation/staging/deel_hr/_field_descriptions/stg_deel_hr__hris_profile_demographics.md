# stg_deel_hr__hris_profile_demographics

{% docs stg_deel_hr__hris_profile_demographics__hris_profile_demographic_id %}
Primary key for each HRIS demographic field created.
{% enddocs %}

{% docs stg_deel_hr__hris_profile_demographics__hris_profile_id %}
Foreign key to HRIS Profiles for which the demographic field is created.
{% enddocs %}

{% docs stg_deel_hr__hris_profile_demographics__hris_profile_demographic_option_id %}
Foreign key to HRIS Profile Demographic Options that links the type of demographic field created.
{% enddocs %}

{% docs stg_deel_hr__hris_profile_demographics__other_value %}
Field value string for when "Other" is selected for a demographic field.
{% enddocs %}