# stg_deel_hr__hris_organization_demographic_configs

{% docs stg_deel_hr__hris_organization_demographic_config_id %}
Primary key for each HRIS demographic field and organization.
{% enddocs %}

{% docs stg_deel_hr__option_type %}
Type (gender, ethnicity, etc.) of the demographic field option.
{% enddocs %}

{% docs stg_deel_hr__is_enabled %}
True is the demographic field is currently enabled for the org,
false if it is currently disabled.
{% enddocs %}

{% docs stg_deel_hr__is_all_selected %}
True if the client selected 'All' when enabling the field. 
To be used in conjunction with stg_deel_hr__hris_organization_demographic_config_countries
columns 'type' and 'country_code' to understand to which countries the field actually applies
{% enddocs %}