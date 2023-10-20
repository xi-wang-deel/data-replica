# dim_deel_employment_employments

{% docs deel_employment__dim_deel_employment_employments__contract_status %}
Original status in the global_payroll contract
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__actual_contract_status %}
Actual contract status depending on payroll events of the employment
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__actual_contract_type %}
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__eor_pay_day %}
Date (number, day of month) the EOR is paid 
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__starter_cycle_start_date %}
Start date of employee's payroll cycle with starter label
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__leaver_cycle_start_date %}
Start date of employee's first payroll cycle with leaver label
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__first_cycle_generated_start_date %}
Start date of employee's first payroll cycle at deel
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__last_cycle_generated_start_date %}
Start date of employee's last generated payroll cycle at deel, including one-off payments after termination
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__last_payment_at %}
Last payment date for the contract
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__eor_expected_pay_date %}
Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__registered_by_icp_date %}
Date of employee's registered in the ICP system. It can be used as a employee`s onboarding date
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__is_registered_by_icp %}
Boolean flag to identify if employee is registered n ICP system
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__is_onboarding_integrated_api %}
Boolean flag to identify if the onboarding integration between ICP system and payroll system was done by API/bot 
{% enddocs %}


# fact_deel_employment_payroll_cycles

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_event_id %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_settings_id %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_cycle_reference %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_schedule_id %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_legal_entity_id %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__icp_id %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_calendar_id %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__cycle_state %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__cycle_action_state %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__cycle_type %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_submission_status %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_approval_status %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_submission_datediff %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__payroll_approval_datediff %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__days_till_expected_payroll_submission %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__days_till_expected_payroll_approval %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__is_payroll_entity_setting_active %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__cycle_start_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__cycle_end_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_payroll_submission_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_payroll_processing_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_payroll_approval_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_payroll_funding_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_payment_receipt_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_payslips_published_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__expected_pay_date %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__cycle_lock_at %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__first_payroll_submitted_at %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__last_payroll_submitted_at %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__first_payroll_processed_at %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__last_payroll_processed_at %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__first_payroll_approved_at %}

{% enddocs %}

{% docs deel_employment__fact_deel_employment_payroll_cycles__last_payroll_approved_at %}

{% enddocs %}


# dim_deel_employment_entities

{% docs deel_employment__entities__payroll_legal_entity_id %}

{% enddocs %}

{% docs deel_employment__entities__icp_id %}

{% enddocs %}

{% docs deel_employment__entities__organization_id %}

{% enddocs %}

{% docs deel_employment__entities__cycle_type %}

{% enddocs %}

{% docs deel_employment__entities__legal_entity_name %}

{% enddocs %}

{% docs deel_employment__entities__country_code %}

{% enddocs %}

{% docs deel_employment__entities__payment_method %}

{% enddocs %}

{% docs deel_employment__entities__is_payroll_entity_setting_active %}

{% enddocs %}

{% docs deel_employment__entities__is_payroll_entity_active %}

{% enddocs %}

{% docs deel_employment__entities__switched_to_deel_payment_at %}

{% enddocs %}

{% docs deel_employment__entities__updated_at %}

{% enddocs %}


# dim_internal_employees

{% docs deel_employment__entities__contractor_profile_id %}
"Link to contractor profile id"
{% enddocs %}

{% docs deel_employment__entities__employee_name %}
Contract(or) Name
{% enddocs %}

{% docs deel_employment__entities__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs deel_employment__entities__country %}
Contract country
{% enddocs %}

{% docs deel_employment__entities__created_at %}
Contract creation date
{% enddocs %}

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
