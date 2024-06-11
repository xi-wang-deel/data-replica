# stg_deel_employment__payroll_calendar

{% docs deel_employment_payroll_calendar__updated_at %}
The timestamp of when the calendar was lastly updated, when the client reuploads their calendar
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_submission_date %}
Deadline for client to submit client payroll report
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_processing_date %}
Deadline for PRM to publish payroll package
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_approval_date %}
Deadline for client to approve payroll package
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_funding_date %}
Deadline for client to fund Deel
{% enddocs %}

{% docs deel_employment_payroll_calendar__payment_receipt_date %}
Deadline for receipt of client funds
{% enddocs %}

{% docs deel_employment_payroll_calendar__payslips_published_date %}
Deadline for PRM to publish employee payslips
{% enddocs %}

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
"Identifies the type of experience (GP or EOR) these settings refer to"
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

# stg_deel_employment__employees

{% docs deel_employment_employees__employee_id %}
Primary key
{% enddocs %}

{% docs deel_employment_employees__profile_id %}
Optional external ID for the Deel profile associated with the employee
{% enddocs %}

{% docs deel_employment_employees__first_name %}
Employee first name
{% enddocs %}

{% docs deel_employment_employees__last_name %}
Employee last name
{% enddocs %}

{% docs deel_employment_employees__middle_name %}
Employee middle name
{% enddocs %}

{% docs deel_employment_employees__preferred_name %}
Employee preferred name
{% enddocs %}

{% docs deel_employment_employees__nationality %}
The nationality of the employee
{% enddocs %}

{% docs deel_employment_employees__mobile_phone %}
Employee mobile phone number
{% enddocs %}

{% docs deel_employment_employees__home_phone %}
Employee home phone number
{% enddocs %}

# stg_deel_employment__global_ledger_reports

{% docs stg_deel_employment__global_ledger_reports__gp_gl_report_id %}
Table PK. Identify the GP General Ledger report
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__gp_gl_template_id %}
The template ID used in the GP General Ledger report
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__payroll_legal_entity_id %}
The payroll entity ID for each GP General Ledger report
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__payroll_package_external_id %}
The payroll package ID for the GP General Ledger report. FK to connect to the PK of the payroll package models
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__created_at %}
Global Ledger report creation timestamp 
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__updated_at %}
Timestamp of the last update of the GP General Ledger record
{% enddocs %}

# stg_deel_employment__global_ledger_report_templates

{% docs stg_deel_employment__global_ledger_report_templates__gp_gl_template_id %}
Unique identifier of the GlobalLedgerReportTemplate record
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__payroll_legal_entity_id %}
Payroll legal entity to which this report template belongs to
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__category %}
Category of the report template, one of enum GlobalLedgerReportCategory
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__consolidation_type %}
Consolidation type of the report template, one of enum GlobalLedgerReportConsolidationType
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__file_generation_format %}
File generation format of the report template, one of enum GlobalLedgerFileGenerationFormat
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__gp_gl_template_name %}
Name of the report template, defined by the user
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__created_at %}
Timestamp of the moment when the record was created
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__deleted_at %}
Timestamp of the moment when the record was deleted
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__posting_date_type %}
Posting date of the report template, one of enum GlobalLedgerPostingDate
{% enddocs %}

{% docs stg_deel_employment__global_ledger_report_templates__updated_at %}
Timestamp of the moment when the record was last updated
{% enddocs %}

# stg_deel_employment__global_ledger_chart_accounts

{% docs stg_deel_employment__global_ledger_chart_accounts__gp_gl_chart_account_id %}
Primary Key
{% enddocs %}

{% docs stg_deel_employment__global_ledger_chart_accounts__payroll_legal_entity_id %}
Payroll legal entity to which the chart account belongs to
{% enddocs %}

{% docs stg_deel_employment__global_ledger_chart_accounts__account_code %}
Code of the chart account
{% enddocs %}

{% docs stg_deel_employment__global_ledger_chart_accounts__account_name %}
Name of the chart account
{% enddocs %}

# stg_deel_employment__payroll_events

{% docs stg_deel_employment__payroll_events__payroll_calendar_id %}
"FK for payroll calendar database"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_event_id %}
"Table PK. Identify the payroll cycle for each entity"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_schedule_id %}
"FK for payroll schedule database"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_settings_id %}
"FK for payroll settings database"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__action_state %}
"The state of payroll event that is reflected to GP clients"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__is_created_by_admin %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_cycle_reference %}
"Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc" 
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_event_type %}
"Indicates the type of payroll event"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__state %}
"The state of payroll. It could be OPEN, LOCKED or CLOSED"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__created_at %}
"Date field to identify when the payroll event was created"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__cycle_end_date %}
"Cycle end date"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__cycle_lock_at %}
"Payroll event lock date"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__cycle_start_date %}
"Cycle start date"
{% enddocs %}

{% docs stg_deel_employment__payroll_events__updated_at %}
"Timestamp to identify when a payroll event dimension has changed" 
{% enddocs %}

{% docs stg_deel_employment__payroll_events___payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs stg_deel_employment__payroll_events___global_ledger_report_id %}
Global Ledger report ID
{% enddocs %}

{% docs stg_deel_employment__payroll_events___global_ledger_log_id %}
Global Ledger Log ID
{% enddocs %}

{% docs stg_deel_employment__payroll_events___payroll_payment_method %}
The entity responsible for paying the payroll, DEEL or the client themselves (SELF)
{% enddocs %}

# stg_deel_employment__payout_request_changelogs

{% docs stg_deel_employment__payout_request_changelogs__payout_request_changelogs_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__payout_request_id %}
FK to payout request model
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__user_id %}
User who carried out the action 
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__action %}
Action done by user ID in the payout request
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__message %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__user_name %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__created_at %}
Time when the payout request action was done
{% enddocs %}

{% docs stg_deel_employment__payout_request_changelogs__updated_at %}
Last time when the payout request log record was updated
{% enddocs %}

# stg_deel_employment__payout_requests

{% docs stg_deel_employment__payout_requests__contract_oid %}
Contract OID
{% enddocs %}

{% docs stg_deel_employment__payout_requests__employee_id %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_requests__payout_package_id %}
FK for payout model
{% enddocs %}

{% docs stg_deel_employment__payout_requests__payout_request_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__payout_requests__payroll_event_id %}
ID of payroll cycle
{% enddocs %}

{% docs stg_deel_employment__payout_requests__third_party_id %}
Third party table reference
{% enddocs %}

{% docs stg_deel_employment__payout_requests__amount %}
Amount paid in local currency
{% enddocs %}

{% docs stg_deel_employment__payout_requests__bank_reference %}
First bank reference
{% enddocs %}

{% docs stg_deel_employment__payout_requests__counterparty_name %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_requests__payroll_event_end %}
Cycle end date
{% enddocs %}

{% docs stg_deel_employment__payout_requests__payroll_event_start %}
Cycle start date
{% enddocs %}

{% docs stg_deel_employment__payout_requests__status %}
Payout request last status 
{% enddocs %}

{% docs stg_deel_employment__payout_requests__created_at %}
Time when the payout request record was created
{% enddocs %}

{% docs stg_deel_employment__payout_requests__due_date %}
Due date of payout request
{% enddocs %}

{% docs stg_deel_employment__payout_requests__updated_at %}
Last time when the payout request record was updated
{% enddocs %}

# stg_deel_employment__payout_packages

{% docs stg_deel_employment__payout_packages__legal_entity_id %}
ID of entity. FK for entity models
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payout_package_id %}
Primary key
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payroll_event_id %}
ID of payroll cycle. FK for payroll event models
{% enddocs %}

{% docs stg_deel_employment__payout_packages__s3_file_id %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_packages__amount %}
Payout package amount compound by sum of all request amount in the package in local currency
{% enddocs %}

{% docs stg_deel_employment__payout_packages__country %}
Country of contract ID
{% enddocs %}

{% docs stg_deel_employment__payout_packages__currency %}
Contract currency
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_completed %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_ocp %}
"Custom boolean field. True if name has "OCP" substring.
"
{% enddocs %}

{% docs stg_deel_employment__payout_packages__legal_entity_name %}
Entity name
{% enddocs %}

{% docs stg_deel_employment__payout_packages__name %}
Payout package name
{% enddocs %}

{% docs stg_deel_employment__payout_packages__number_of_payout_requests %}
Number of payout request in the payout package
{% enddocs %}

{% docs stg_deel_employment__payout_packages__original_file_s3_key %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payout_type %}
Payout package type
{% enddocs %}

{% docs stg_deel_employment__payout_packages__created_at %}
"When payout package is created"
{% enddocs %}

{% docs stg_deel_employment__payout_packages__due_date %}
Payout package payment due date 
{% enddocs %}

{% docs stg_deel_employment__payout_packages__updated_at %}
When payout package is updated lastly
{% enddocs %}

{% docs stg_deel_employment__payout_packages__creation_reasons %}
The reasons why the manual payout package was created
{% enddocs %}

{% docs stg_deel_employment__payout_packages__creation_reasons_description %}
The description of reasons why the manual payout package was created
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_automated_flow %}
Boolean indicates whether the payout package was created using automated flow
{% enddocs %}

{% docs stg_deel_employment__payout_packages__has_been_updated %}
Boolean indicates whether the payout package was modified after submission
{% enddocs %}

# stg_deel_employment__payroll_event_versions

{% docs stg_deel_employment__payroll_event_versions__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__unique_key %}
combination of payroll event id and version id to create unique key for each row
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__approved_by %}
User ID of the user who approved payroll
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__published_by %}
User ID of the user who published payroll
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__rejected_by %}
User ID of the user who rejected payroll
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__status %}
Status of the payroll event version
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__submitted_by %}
User ID of the user who submitted payroll
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__version %}
Version number of the payroll event
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__approved_at %}
Timestamp when payroll cycle gets approved
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__published_at %}
Timestamp when payroll cycle gets published
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__rejected_at %}
Timestamp when payroll cycle gets rejected
{% enddocs %}

{% docs stg_deel_employment__payroll_event_versions__submitted_at %}
Timestamp when payroll cycle gets submitted
{% enddocs %}

# stg_deel_employment__payroll_adjustment_items

{% docs stg_deel_employment__payroll_adjustment_items__payroll_adjustment_item_id %}
Unique key/ID of the payroll adjustment item
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__employment_id %}
Employment ID of the employee
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__payroll_adjustment_id %}
Payroll adjustment id
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__tax_id %}
Tax id, the type of the tax, this id is used to map the tax amount to tax type
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__gross_wages %}
The gross wage of the employee
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__subject_wages_without_limit %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__tax_amount %}
Tax amount of the adjustment item
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__tax_rate %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustment_items__taxable_wages %}
""
{% enddocs %}

# stg_deel_employment__payroll_taxes

{% docs stg_deel_employment__payroll_taxes__employment_payroll_event_id %}
employment payroll event id
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__entity_registration_id %}
entity registration id
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__entity_tax_id %}
tax id of the entity
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__payroll_tax_id %}
Unique key, id of the employee tax for that payroll cycle
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__tax_id %}
tax id, which is used to map to the type of tax
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__gross_wages %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__is_resident %}
Boolean field indicates whether the employee is a resident or not
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__subject_wages_without_limit %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__tax_amount %}
Amount of tax being paid
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__tax_qtd_amount %}
Total amount of tax being paid quarter to date
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__tax_rate %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__tax_ytd_amount %}
Total amount of tax being paid year to date

{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__taxable_wages %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__created_at %}
Payroll tax created at timestamp for that employee
{% enddocs %}

{% docs stg_deel_employment__payroll_taxes__updated_at %}
Payroll tax updated at timestamp for that employee
{% enddocs %}

# stg_deel_employment__payroll_adjustments

{% docs stg_deel_employment__payroll_adjustments__payroll_adjustments_id %}
Primary key, id of the adjusment being made on payroll
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustments__payroll_event_to_be_adjusted_id %}
The payroll event id of the payroll that need to be adjusted
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustments__payroll_event_to_make_adjustment_in_id %}
The payroll event id of the payroll that the adjustment happened in.
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustments__is_period_aggregated %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustments__reason %}
Reason of the adjustment
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustments__created_at %}
Created at timestamp of the adjustment
{% enddocs %}

{% docs stg_deel_employment__payroll_adjustments__updated_at %}
Updated at timestamp of the adjustment
{% enddocs %}

# stg_deel_employment__global_ledger_logs

{% docs stg_deel_employment__global_ledger_logs__global_ledger_log_id %}
Global Ledger Log table PK
{% enddocs %}

{% docs stg_deel_employment__global_ledger_logs__payroll_legal_entity_id %}
Entity ID
{% enddocs %}

{% docs stg_deel_employment__global_ledger_logs__type %}
GL log type
{% enddocs %}

{% docs stg_deel_employment__global_ledger_logs__created_at %}
GL log creation date
{% enddocs %}

# stg_deel_employment__third_parties

{% docs stg_deel_employment__third_parties__external_method_id %}
Payment method reference to payment service
{% enddocs %}

{% docs stg_deel_employment__third_parties__third_party_id %}
Third party ID
{% enddocs %}

{% docs stg_deel_employment__third_parties__third_party_country %}
Country of third party
{% enddocs %}

{% docs stg_deel_employment__third_parties__third_party_label %}
The client facing name of the third party
{% enddocs %}

{% docs stg_deel_employment__third_parties__third_party_name %}
Name of third party
{% enddocs %}

{% docs stg_deel_employment__third_parties__third_party_type %}
""
{% enddocs %}

{% docs stg_deel_employment__third_parties__created_at %}
Creation date of the third party record
{% enddocs %}

{% docs stg_deel_employment__third_parties__updated_at %}
Last updated time of third party record
{% enddocs %}

# stg_deel_employment__third_parties_settings

{% docs stg_deel_employment__third_parties_settings__legal_entity_id %}
Entity ID with third party exception
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__third_party_id %}
Third Party ID
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__third_party_setting_id %}
Third party setting ID 
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__default_payer %}
""
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__remittance_cadence %}
Remittance cadence of third party
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__remittance_cadence_description %}
Description of remittance cadence when user choose the Other option
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__created_at %}
""
{% enddocs %}

{% docs stg_deel_employment__third_parties_settings__updated_at %}
""
{% enddocs %}

# stg_deel_employment__payroll_report_item_template_rows

{% docs stg_deel_employment__payroll_report_item_template_rows__payroll_report_column_id %}
Reference to payroll report column model
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__payroll_report_item_template_id %}
Reference to payroll report item template model
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__payroll_report_item_template_row_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__column_name %}
Column name in the template payroll report template file
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__is_template_row_deleted %}
TRUE if the record was deleted in data source
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__should_not_map %}
TRUE if the record should not be mapped to the G2N report
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__template_row_created_at %}
Template row creation date
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__record_synced_at %}
Timestamp to identify when the lines were ingested at the snowflake using Fivetran
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_template_rows__template_row_updated_at %}
Template row last update date
{% enddocs %}

# stg_deel_employment__payroll_report_item_templates

{% docs stg_deel_employment__payroll_report_item_templates__payroll_legal_entity_id %}
Reference for entity model
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__payroll_report_item_template_id %}
Table PK. Identify the payroll report template
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__employee_number_column_name %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__header_position %}
Identify the position of the template header
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__header_rows %}
""
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__is_templated_deleted %}
TRUE if the record was deleted in data source
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__number_separator %}
Template separator in the csv file
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__template_name %}
Name of the template to be downloaded
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__template_created_at %}
Template creation date
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__record_synced_at %}
Timestamp to identify when the lines were ingested at the snowflake using Fivetran
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__template_updated_at %}
Template last update date
{% enddocs %}

{% docs stg_deel_employment__payroll_report_item_templates__template_deleted_at %}
Template deletion date
{% enddocs %}

# stg_deel_employment__payroll_event_bulk_update_log

{% docs stg_deel_employment__payroll_event_bulk_update_log__payroll_event_bulk_update_log_id %}
Table PK
{% enddocs %}

{% docs stg_deel_employment__payroll_event_bulk_update_log__payroll_event_id %}
Reference to payroll event model 
{% enddocs %}

{% docs stg_deel_employment__payroll_event_bulk_update_log__file_name_uploaded %}
Name of the file uploaded in the payroll report bulk edit flow
{% enddocs %}

{% docs stg_deel_employment__payroll_event_bulk_update_log__uploader_id %}
Client user ID  
{% enddocs %}

{% docs stg_deel_employment__payroll_event_bulk_update_log__created_at %}
Timestamp of when the payroll report volume was uploaded by the client
{% enddocs %}

# stg_deel_employment__payroll_report_configurations

{% docs stg_deel_employment__payroll_report_configurations__icp_id %}
Icp id
{% enddocs %}

{% docs stg_deel_employment__payroll_report_configurations__payroll_legal_entity_id %}
Payroll legal entity id
{% enddocs %}

{% docs stg_deel_employment__payroll_report_configurations__payroll_report_column_id %}
Payroll report column id
{% enddocs %}

{% docs stg_deel_employment__payroll_report_configurations__payroll_report_configurations_id %}
Payroll report configurations id
{% enddocs %}

{% docs stg_deel_employment__payroll_report_configurations__created_at %}
Payroll report configurations created at timestamp
{% enddocs %}

{% docs stg_deel_employment__payroll_report_configurations__updated_at %}
Payroll report configurations updated at timestamp
{% enddocs %}