# int_deel_employment_payroll_events

{% docs deel_employment__payroll_events__payroll_event_id %}
payroll event id
{% enddocs %}

{% docs deel_employment__payroll_events__payroll_settings_id %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__payroll_cycle_reference %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__payroll_schedule_id %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__payroll_legal_entity_id %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__icp_id %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__state %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__action_state %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__cycle_type %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__is_payroll_entity_setting_active %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__cycle_start_date %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__cycle_end_date %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__cycle_lock_at %}
""
{% enddocs %}

{% docs deel_employment__payroll_events__created_at %}
""
{% enddocs %}


# int_payroll_events

{% docs int_payroll_events__icp_id %}
"FK for ICP database" 
{% enddocs %}

{% docs int_payroll_events__payroll_calendar_id %}
"FK for payroll calendar database"
{% enddocs %}

{% docs int_payroll_events__payroll_event_id %}
"Primary key"
{% enddocs %}

{% docs int_payroll_events__payroll_legal_entity_id %}
"FK for entity database"
{% enddocs %}

{% docs int_payroll_events__payroll_schedule_id %}
"FK for payroll schedule database"
{% enddocs %}

{% docs int_payroll_events__payroll_settings_id %}
"Primary key"
{% enddocs %}

{% docs int_payroll_events__action_state %}
"The state of payroll event that is reflected to GP clients"
{% enddocs %}

{% docs int_payroll_events__cycle_type %}
"The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc"
{% enddocs %}

{% docs int_payroll_events__experience_type %}
"Identifies the type of experience (GP or EOR) these settings refer to"
{% enddocs %}

{% docs int_payroll_events__is_payroll_entity_setting_active %}
"Indicates is payroll settings active or not"
{% enddocs %}

{% docs int_payroll_events__is_soft_gp_enabled %}
"Indicates that an entity payroll is processed by a third party"
{% enddocs %}

{% docs int_payroll_events__payroll_cycle_reference %}
"Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc"
{% enddocs %}

{% docs int_payroll_events__payroll_event_type %}
"Indicates the type of payroll event"
{% enddocs %}

{% docs int_payroll_events__state %}
"The state of payroll. It could be OPEN, LOCKED or CLOSED"
{% enddocs %}

{% docs int_payroll_events__cycle_end_date %}
"Cycle end date"
{% enddocs %}

{% docs int_payroll_events__cycle_lock_at %}
"Payroll event lock date"
{% enddocs %}

{% docs int_payroll_events__cycle_start_date %}
"Cycle start date"
{% enddocs %}

{% docs int_payroll_events__payroll_event_created_at %}
""
{% enddocs %}

# int_deel_master_country_teams

{% docs int_deel_master_country_teams__unique_key %}
"Table PK"
{% enddocs %}

{% docs int_deel_master_country_teams__cfm %}
"CFM e-mail. Each country can have more than one CFM assigned to it"
{% enddocs %}

{% docs int_deel_master_country_teams__country_code %}
"2 letter country code"
{% enddocs %}

{% docs int_deel_master_country_teams__country_name %}
"Country name, string literal"
{% enddocs %}

{% docs int_deel_master_country_teams__prm %}
"PRM e-mail. Each country can have more than one PRM assigned to it"
{% enddocs %}

{% docs int_deel_master_country_teams__prm_backup %}
"PRM backup e-mail. Each country can have more than one PRM backup assigned to it"
{% enddocs %}

{% docs int_deel_master_country_teams__region %}
"Region"
{% enddocs %}

{% docs int_deel_master_country_teams__sub_region %}
"Sub-region"
{% enddocs %}

{% docs int_deel_master_country_teams__cfm_deel_profile_id %}
"CFM Deel Profile ID"
{% enddocs %}

{% docs int_deel_master_country_teams__prm_backup_deel_profile_id %}
"PRM backup Deel Profile ID"
{% enddocs %}

{% docs int_deel_master_country_teams__prm_deel_profile_id %}
"PRM Deel Profile ID"
{% enddocs %}
