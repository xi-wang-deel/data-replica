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

{% docs int_payroll_events__payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs int_payroll_events__global_ledger_report_id %}
Global Ledger report ID
{% enddocs %}

{% docs int_payroll_events__global_ledger_log_id %}
Global Ledger Log ID
{% enddocs %}

{% docs int_payroll_events__has_gl_generation_error %}
TRUE if general ledger report was failed to be generated. It is true when the gl report id is null and gl log id is not null
{% enddocs %}

# int_prm_cfm_countries

{% docs int_prm_cfm_countries__country_code %}
2 letter country code. It is the country the PRM and CFM are assigned to
{% enddocs %}

{% docs int_prm_cfm_countries__country_name %}
Country name, string literal. It is the country the PRM and CFM are assigned to
{% enddocs %}

{% docs int_prm_cfm_countries__deel_work_email %}
PRM and CFMs deel e-mail
{% enddocs %}

{% docs int_prm_cfm_countries__manager_type %}
Identify if the deel employee is or it is working as PRM, PRM backup or CFM for the country
{% enddocs %}

{% docs int_prm_cfm_countries__unique_key %}
Table PK. It is the concatenation of country code, manager type, deel work email and ingested date
{% enddocs %}

{% docs int_prm_cfm_countries__ingested_date %}
Date when the data is ingested from the Gsheets datasource
{% enddocs %}

{% docs int_prm_cfm_countries__is_current_data %}
TRUE to indicate that the row has the most up-to-date PRM, backup PRM and CFM per country
{% enddocs %}

{% docs int_prm_cfm_countries__date_month %}
Date in format "YYYY-MM-01" to represent the PRM, CFMs and backup PRMs for every month 
{% enddocs %}

# int_g2n_reports

{% docs int_g2n_reports__client_legal_entity_id %}
Legal Entity ID
{% enddocs %}

{% docs int_g2n_reports__g2n_report_id %}
Reference to G2NReport parent
{% enddocs %}

{% docs int_g2n_reports__icp_country_id %}
ICP Country ID
{% enddocs %}

{% docs int_g2n_reports__payroll_event_external_id %}
ID of payroll cycle
{% enddocs %}

{% docs int_g2n_reports__updater_id %}
G2N updater ID
{% enddocs %}

{% docs int_g2n_reports__g2n_contracts_discrepancies %}
number of contracts with discrepancy comparing with payroll client report
{% enddocs %}

{% docs int_g2n_reports__has_blocking_errors %}
whether it encountered blocking errors during the G2N report generation
{% enddocs %}

{% docs int_g2n_reports__liabilities %}
g2n liability value
{% enddocs %}

{% docs int_g2n_reports__net_salaries %}
g2n net salary value
{% enddocs %}

{% docs int_g2n_reports__number_of_errors %}
count the number of errors that occurred during the G2N report generation
{% enddocs %}

{% docs int_g2n_reports__number_of_validations %}
count the number of validation items that occurred during the G2N report generation
{% enddocs %}

{% docs int_g2n_reports__employer_cost %}
g2n total cost
{% enddocs %}

{% docs int_g2n_reports__g2n_total_employees %}
number of contracts in g2n report 
{% enddocs %}

{% docs int_g2n_reports__total_paid_through_deel %}
total value paid through deel
{% enddocs %}

{% docs int_g2n_reports__work_cycle_end %}
payroll cycle end date
{% enddocs %}

{% docs int_g2n_reports__work_cycle_start %}
payroll cycle start date
{% enddocs %}

{% docs int_g2n_reports__g2n_created_at %}
creation date of the g2n validation record
{% enddocs %}

{% docs int_g2n_reports__g2n_deleted_at %}
deleted timestamp for g2n report record
{% enddocs %}

{% docs int_g2n_reports__pay_date %}
expected pay date from the calendar
{% enddocs %}

{% docs int_g2n_reports__g2n_updated_at %}
last time when the g2n report record was updated
{% enddocs %}

# int_third_parties

{% docs int_third_parties__external_method_id %}
Payment method reference to payment service
{% enddocs %}

{% docs int_third_parties__legal_entity_id %}
Entity ID with third party exception
{% enddocs %}

{% docs int_third_parties__third_party_id %}
Third Party ID
{% enddocs %}

{% docs int_third_parties__default_payer %}
""
{% enddocs %}

{% docs int_third_parties__remittance_cadence %}
Remittance cadence of third party
{% enddocs %}

{% docs int_third_parties__remittance_cadence_description %}
Description of remittance cadence when user choose the Other option
{% enddocs %}

{% docs int_third_parties__third_party_country %}
Country of third party
{% enddocs %}

{% docs int_third_parties__third_party_label %}
The client facing name of the third party
{% enddocs %}

{% docs int_third_parties__third_party_name %}
Name of third party
{% enddocs %}

{% docs int_third_parties__third_party_type %}
""
{% enddocs %}

{% docs int_third_parties__unique_key %}
Table PK. It is the concat of third party id and entity id
{% enddocs %}

{% docs int_third_parties__created_at %}
Creation date of the third party record
{% enddocs %}

{% docs int_third_parties__updated_at %}
Last updated time for the third party record
{% enddocs %}

{% docs int_third_parties__bank_country_code %}
Country code of the bank. It is registered as alpha2 country code.
{% enddocs %}

{% docs int_third_parties__bank_name %}
Name of the bank.
{% enddocs %}

{% docs int_third_parties__currency %}
Currency code of the transfer. It is registered in three letters format.
{% enddocs %}

{% docs int_third_parties__swift_bic %}
Bank SWIFT BIC code.
{% enddocs %}

{% docs int_third_parties__iban %}
Bank IBAN code.
{% enddocs %}

{% docs int_third_parties__address_line_1 %}
First address line of entity the method belongs to
{% enddocs %}

{% docs int_third_parties__address_line_2 %}
Second address line of entity the method belongs to
{% enddocs %}

{% docs int_third_parties__city %}
City of entity the method belongs to
{% enddocs %}

{% docs int_third_parties__country_code %}
Country code of lead. It is registered as alpha2 country code.
{% enddocs %}

{% docs int_third_parties__full_name %}
Full name of entity the method belongs to
{% enddocs %}

{% docs int_third_parties__original_name %}
Original name of entity the method belongs to
{% enddocs %}

{% docs int_third_parties__postal_code %}
Postal code of entity the method belongs to
{% enddocs %}

{% docs int_third_parties__province_state %}
Province state of entity the method belongs to
{% enddocs %}

# int_g2n_report_items_variance

{% docs int_g2n_report_items_variance__contract_id %}
Contract ID of the g2n report items variance
{% enddocs %}

{% docs int_g2n_report_items_variance__g2n_report_item_id %}
G2n report item id of the variance
{% enddocs %}

{% docs int_g2n_report_items_variance__g2n_report_item_variance_id %}
The ID of the variance
{% enddocs %}

{% docs int_g2n_report_items_variance__g2n_report_item_variance_reason_id %}
Id of the variance reason
{% enddocs %}

{% docs int_g2n_report_items_variance__last_g2n_report_item_id %}
Last g2n report item id
{% enddocs %}

{% docs int_g2n_report_items_variance__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs int_g2n_report_items_variance__payroll_report_column_id %}
Payroll report column id
{% enddocs %}

{% docs int_g2n_report_items_variance__confidence %}
The probability that the model defines reason correctly
{% enddocs %}

{% docs int_g2n_report_items_variance__has_auto_prepopulated_reason %}
Auto explanation has been proposed for the variance
{% enddocs %}

{% docs int_g2n_report_items_variance__has_custom_note %}
Boolean indicates whether the variance has custom note
{% enddocs %}

{% docs int_g2n_report_items_variance__is_automated_explanation %}
Variance has been explained automatically
{% enddocs %}

{% docs int_g2n_report_items_variance__is_variance_reason_active %}
Boolean indicates whether the variance reason is active
{% enddocs %}

{% docs int_g2n_report_items_variance__last_variance_value %}
Last variance value
{% enddocs %}

{% docs int_g2n_report_items_variance__unique_key %}
Table PK
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_category %}
Variance's category
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_difference %}
Variance difference in value between original and last value
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_label %}
Variance's label
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_percentual_difference %}
Variance percentual difference
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_reason_default_note %}
Variance reason default note
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_reason_title %}
Title of the variance's reason
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_status %}
Status of the variance
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_subcategory %}
Subcategory of the variance
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_value %}
Value of the variance
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_automated_reason_created_at %}
Automated explanation creation date 
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_created_at %}
Variance created at timestamp
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_explanation_created_at %}
Explanation (non automated) creation date 
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_reason_created_at %}
Variance's reason created at timestamp
{% enddocs %}

{% docs int_g2n_report_items_variance__variance_updated_at %}
Variance's updated at timestamp
{% enddocs %}
