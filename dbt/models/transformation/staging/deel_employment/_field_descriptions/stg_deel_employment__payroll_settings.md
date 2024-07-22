
# stg_deel_employment__payroll_settings

{% docs stg_deel_employment__payroll_settings__icp_id %}
"FK for ICP database"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__payroll_legal_entity_id %}
"FK for entity database"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__payroll_settings_id %}
"Identifies the configurations that a payroll can have. different payrolls can have the same configuration of attributes"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__cycle_type %}
"The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__experience_type %}
"Identifies the type of experience (GP, EOR and PEO) these settings refer to"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__has_embedded_payroll_enabled %}
"Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__is_payroll_entity_setting_active %}
"Indicates is payroll settings active or not"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__is_soft_gp_enabled %}
"Indicates that an entity payroll is processed by a third party"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__created_at %}
"Timestamp to identify when the payroll settings was created"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__deactivated_at %}
"Timestamp to identify when the payroll settings was deactivated"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings__updated_at %}
"Timestamp to identify when the payroll settings was last updated"
{% enddocs %}

{% docs stg_deel_employment__payroll_settings___fivetran_synced %}
""
{% enddocs %}
