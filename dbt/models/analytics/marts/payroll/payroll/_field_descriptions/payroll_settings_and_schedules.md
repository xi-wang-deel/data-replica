
# payroll_settings_and_schedules

{% docs deel_employment__payroll_settings__payroll_settings_id %}
Primary key - unique ID of payroll setting record.
{% enddocs %}

{% docs deel_employment__payroll_settings__icp_id %}
Foreign key - ID of an ICP (in country partner).
{% enddocs %}

{% docs deel_employment__payroll_settings__payroll_legal_entity_id %}
Foreign key - ID of a legal entity responsible for payroll.
{% enddocs %}

{% docs deel_employment__payroll_settings__experience_type %}
Type of contract (i.e. EOR, GP, PEO).
{% enddocs %}

{% docs deel_employment__payroll_settings__cycle_type %}
Type of payment cycle (monthly, bimonthly, biweekly).
{% enddocs %}

{% docs deel_employment__payroll_settings__lock_days_in_month %}
List containing lock days within a month. For cycle types other than monthly, there will be more than one item.
{% enddocs %}

{% docs deel_employment__payroll_settings__pay_days_in_month %}
List containing pay days within a month. For cycle types other than monthly, there will be more than one item.
{% enddocs %}

{% docs deel_employment__payroll_settings__has_embedded_payroll_enabled %}
Flag (T/F) informing if entity has embedded payroll enabled. 
{% enddocs %}

{% docs deel_employment__payroll_settings__is_payroll_entity_setting_active %}
Flag (T/F) informing if given payroll setting is currently active.
{% enddocs %}

{% docs deel_employment__payroll_settings__created_at %}
Timestamp when payroll setting record was created.
{% enddocs %}

{% docs deel_employment__payroll_settings__updated_at %}
Timestamp when payroll setting record was updated.
{% enddocs %}
