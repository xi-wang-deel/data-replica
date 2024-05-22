# fact_gp_payroll_cycles.sql

{% docs fact_gp_payroll_cycles__payroll_submission_status %}
The payroll submission status, comparing the first payroll submission date and the expected submission date. First payroll submission date is the first date the client submitted the payroll report
{% enddocs %}

{% docs fact_gp_payroll_cycles__payroll_publishing_status %}
The payroll publishing status, comparing the first payroll published date and the expected published date. First payroll published date is the first date the PRM published the payroll package on GP Cycle View
{% enddocs %}

{% docs fact_gp_payroll_cycles__payroll_approval_status %}
The payroll approval status, comparing the first payroll approved date and the expected approval date. First payroll approved date is the first date the client approved the payroll event
{% enddocs %}

{% docs fact_gp_payroll_cycles__payslip_publishing_status %}
The payslip publishing status, comparing the first payroll`s payslip published date and the expected payslip publishing date. Payslip published date is the date when a GPPayslip is published and this field consider the first payslip published date for each payroll 
{% enddocs %}

# dim_gp_client_input_files

{% docs dim_gp_client_input_files__client_payroll_input_file_id %}
"Primary key for the table"
{% enddocs %}

{% docs dim_gp_client_input_files__legal_entity_id %}
"The legal entity this file is attached to"
{% enddocs %}

{% docs dim_gp_client_input_files__payroll_automation_external_id %}
"ID of the related payroll file automation on EMS"
{% enddocs %}

{% docs dim_gp_client_input_files__payroll_event_external_id %}
"ID of the related event on EMS"
{% enddocs %}

{% docs dim_gp_client_input_files__public_id %}
"Unique public uuid identifier"
{% enddocs %}

{% docs dim_gp_client_input_files__uploader_id %}
"ID of the uploader, references uploader_id in payroll_packages table"
{% enddocs %}

{% docs dim_gp_client_input_files__automation_result %}
"Log of automation result"
{% enddocs %}

{% docs dim_gp_client_input_files__file_description %}
"Description of the file"
{% enddocs %}

{% docs dim_gp_client_input_files__file_name %}
"Name of the file as stored on S3"
{% enddocs %}

{% docs dim_gp_client_input_files__file_status %}
"Status of the file"
{% enddocs %}

{% docs dim_gp_client_input_files__file_type %}
"Type of the payroll input file based on predefined ENUM values"
{% enddocs %}

{% docs dim_gp_client_input_files__created_at %}
"Timestamp of when the record was created"
{% enddocs %}

{% docs dim_gp_client_input_files__deleted_at %}
"Timestamp of when the record was soft deleted"
{% enddocs %}

{% docs dim_gp_client_input_files__updated_at %}
"Timestamp of when the record was last updated"
{% enddocs %}

# dim_gp_general_ledger

{% docs dim_gp_general_ledger__unique_key %}
Table PK. Concatenation of gl template id and gl report id
{% enddocs %}

{% docs dim_gp_general_ledger__gp_gl_template_id %}
"The template ID used in the GP General Ledger report"
{% enddocs %}

{% docs dim_gp_general_ledger__gp_gl_report_id %}
General Ledger report ID
{% enddocs %}

{% docs dim_gp_general_ledger__payroll_legal_entity_id %}
"The payroll entity ID for each GP General Ledger report"
{% enddocs %}

{% docs dim_gp_general_ledger__payroll_package_external_id %}
"The payroll package ID for the GP General Ledger report. FK to connect to the PK of the payroll package models"
{% enddocs %}

{% docs dim_gp_general_ledger__category %}
"Category of the report template, one of enum GlobalLedgerReportCategory"
{% enddocs %}

{% docs dim_gp_general_ledger__consolidation_type %}
"Consolidation type of the report template, one of enum GlobalLedgerReportConsolidationType"
{% enddocs %}

{% docs dim_gp_general_ledger__file_generation_format %}
"File generation format of the report template, one of enum GlobalLedgerFileGenerationFormat"
{% enddocs %}

{% docs dim_gp_general_ledger__gp_gl_template_name %}
"Name of the report template, defined by the user"
{% enddocs %}

{% docs dim_gp_general_ledger__posting_date_type %}
"Posting date of the report template, one of enum GlobalLedgerPostingDate"
{% enddocs %}

{% docs dim_gp_general_ledger__report_created_at %}
Global Ledger report creation timestamp
{% enddocs %}

{% docs dim_gp_general_ledger__report_updated_at %}
Timestamp of the last update of the GP General Ledger record
{% enddocs %}

{% docs dim_gp_general_ledger__template_created_at %}
Timestamp of the moment when the GL template was created
{% enddocs %}

{% docs dim_gp_general_ledger__template_deleted_at %}
Timestamp of the moment when the GL template was deleted
{% enddocs %}

{% docs dim_gp_general_ledger__template_updated_at %}
Timestamp of the moment when the GL template was last updated
{% enddocs %}

# fact_gp_customer_deliverables

{% docs fact_gp_customer_deliverables__customer_deliverable_id %}
Customer deliverable ID
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_type_id %}
foreign key reference to document type
{% enddocs %}

{% docs fact_gp_customer_deliverables__legal_entity_id %}
foreign key reference to legal entity
{% enddocs %}

{% docs fact_gp_customer_deliverables__cadence %}
Deliverable cadence one of MONTHLY, PER_CYCLE
{% enddocs %}

{% docs fact_gp_customer_deliverables__country_code %}
Country code (e.g US, CA, CN)
{% enddocs %}

{% docs fact_gp_customer_deliverables__days_after_approval %}
number of days after the approval date of the current cycle to deliver the document, null means delivery is part of payroll package
{% enddocs %}

{% docs fact_gp_customer_deliverables__delivery_method %}
Delivery method one of DEEL
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_description %}
A short description of this deliverable
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_name %}
Name of the deliverable
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_name_local %}
Name of the deliverable in local language
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_status %}
Document status one of STATUTORY, CUSTOM
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_type_description %}
Name of the deliverable in local language
{% enddocs %}

{% docs fact_gp_customer_deliverables__document_type_label %}
Label of customer deliverable document type
{% enddocs %}

{% docs fact_gp_customer_deliverables__region_code %}
Region code (e.g NY, ON, CN-BJ)
{% enddocs %}

{% docs fact_gp_customer_deliverables__unique_key %}
Table PK
{% enddocs %}

{% docs fact_gp_customer_deliverables__customer_deliverable_created_at %}
Creation date of the deliverable. It identifies when the document for a specific country was created but do not identify when a specific entity created the document
{% enddocs %}

{% docs fact_gp_customer_deliverables__customer_deliverable_updated_at %}
Last update date of the deliverable
{% enddocs %}

{% docs fact_gp_customer_deliverables__entity_document_created_at %}
Date when the legal entity created the payroll document
{% enddocs %}

{% docs fact_gp_customer_deliverables__entity_document_updated_at %}
""
{% enddocs %}

# dim_gp_pricing

{% docs dim_gp_pricing__creator_id %}
"Person who applied the pricing to the organization or team"
{% enddocs %}

{% docs dim_gp_pricing__legal_entity_id %}
"Entity ID"
{% enddocs %}

{% docs dim_gp_pricing__pricing_id %}
""""
{% enddocs %}

{% docs dim_gp_pricing__advance_repayment_fee_per_employee %}
"Advance repayment fee per employee"
{% enddocs %}

{% docs dim_gp_pricing__assistance_creating_branch_fee_per_branch %}
"Assistance creating a branch fee"
{% enddocs %}

{% docs dim_gp_pricing__assistance_legal_control_fee_per_hour %}
"assistance legal control fee per hour"
{% enddocs %}

{% docs dim_gp_pricing__assistance_opening_bank_account_fee_per_account %}
"Assistance opening bank account fee"
{% enddocs %}

{% docs dim_gp_pricing__breakpoint_sequence %}
"A incremental number to maintain the order of the breakpoints"
{% enddocs %}

{% docs dim_gp_pricing__china_iit_declaration_fee_per_declaration %}
"China IIT declaration fee per declaration"
{% enddocs %}

{% docs dim_gp_pricing__contracts_count %}
"Number of contracts to apply the price once it hits this breakpoint"
{% enddocs %}

{% docs dim_gp_pricing__currency %}
"Currency of the pricing configuration"
{% enddocs %}

{% docs dim_gp_pricing__electronic_safe_payslips_fee_per_employee %}
"Electronic safe payslips fee"
{% enddocs %}

{% docs dim_gp_pricing__employee_agreement_fee_per_contract %}
"Employee agreement fee per contract"
{% enddocs %}

{% docs dim_gp_pricing__eoy_report_fee_per_employee %}
"End of the year report fee per employee"
{% enddocs %}

{% docs dim_gp_pricing__exceptional_matters_fee_per_hour %}
"Exceptional matters fee flat"
{% enddocs %}

{% docs dim_gp_pricing__fee %}
"Fee of the breakpoint"
{% enddocs %}

{% docs dim_gp_pricing__fee_leaver %}
"Fee for handling termination per employee for an entity"
{% enddocs %}

{% docs dim_gp_pricing__fee_starter %}
"Fee for handling onboarding pew new employee for an entity"
{% enddocs %}

{% docs dim_gp_pricing__fee_type %}
"Type of the fee, FLAT, PER_CONTRACT, et"
{% enddocs %}

{% docs dim_gp_pricing__funding_fee %}
"Fee for handling entity cycle funding with Deel (percentage)"
{% enddocs %}

{% docs dim_gp_pricing__global_rerun_fee_flat %}
"Global rerun fee flat"
{% enddocs %}

{% docs dim_gp_pricing__is_standard %}
""""
{% enddocs %}

{% docs dim_gp_pricing__meal_voucher_fee_per_employee %}
"Meal voucher fee per employee"
{% enddocs %}

{% docs dim_gp_pricing__medical_visit_fee_per_employee %}
"Medical visit fee per employee"
{% enddocs %}

{% docs dim_gp_pricing__minimum_monthly_fee %}
"Minimal monthly fee for a global payroll entity"
{% enddocs %}

{% docs dim_gp_pricing__non_automated_lodgement_fee_per_employee %}
"Non automated lodgement fee"
{% enddocs %}

{% docs dim_gp_pricing__off_cycle_fee_flat %}
"Off cycle fee flat"
{% enddocs %}

{% docs dim_gp_pricing__off_cycle_fee_per_employee %}
"Off cycle fee per employee"
{% enddocs %}

{% docs dim_gp_pricing__payroll_connect_fee_min_flat %}
"Minimum total fee for payroll connect"
{% enddocs %}

{% docs dim_gp_pricing__payroll_connect_fee_per_employee %}
"Fee per employee for payroll connect"
{% enddocs %}

{% docs dim_gp_pricing__payroll_connect_setup_entity_fee_flat %}
"Flat fee for payroll connect"
{% enddocs %}

{% docs dim_gp_pricing__platform_fee_discount %}
"Percentage of discount for entity global payroll fees"
{% enddocs %}

{% docs dim_gp_pricing__pricing_plan_fee %}
"Fee in usd of the pricing plan"
{% enddocs %}

{% docs dim_gp_pricing__pricing_plan_name %}
"Name of the pricing plan'"
{% enddocs %}

{% docs dim_gp_pricing__reports_fee_per_hour %}
"Reports fee per hour"
{% enddocs %}

{% docs dim_gp_pricing__salary_fee %}
""""
{% enddocs %}

{% docs dim_gp_pricing__setup_entity_fee_flat %}
"Flat fee charged for setting up legal entities"
{% enddocs %}

{% docs dim_gp_pricing__treasury_fee_breakpoints %}
"Breakpoints of the treasury fee"
{% enddocs %}

{% docs dim_gp_pricing__treasury_fee_key %}
"Identifier of the treasury fee"
{% enddocs %}

{% docs dim_gp_pricing__treasury_fee_price %}
"Price of the treasury fee"
{% enddocs %}

{% docs dim_gp_pricing__treasury_fee_type %}
"Type of the treasury fee"
{% enddocs %}

{% docs dim_gp_pricing__type %}
"Type of the pricing plan, can be either PRESET or CUSTOM"
{% enddocs %}

{% docs dim_gp_pricing__unique_key %}
"Table PK"
{% enddocs %}

{% docs dim_gp_pricing__warranty_amount %}
"Warranty amount for the pricing plan"
{% enddocs %}

{% docs dim_gp_pricing__work_visa_fee_per_visa %}
"Work visa fee per visa"
{% enddocs %}

{% docs dim_gp_pricing__created_at %}
"Time when the pricing breakpoint record was created"
{% enddocs %}

{% docs dim_gp_pricing__creator_name %}
"The name of the person who applied the pricing to the organization or team"
{% enddocs %}

{% docs dim_gp_pricing__creator_email %}
"The email of the person who applied the pricing to the organization or team"
{% enddocs %}

# fact_gp_employments_activity

{% docs fact_gp_employments_activity__contract_oid %}
"Hashed ID for the contract, used on Deel Platform"
{% enddocs %}

{% docs fact_gp_employments_activity__contractor_profile_id %}
"Contractor profile ID"
{% enddocs %}

{% docs fact_gp_employments_activity__employment_id %}
"Employment ID"
{% enddocs %}

{% docs fact_gp_employments_activity__gp_contract_id %}
"External ID of employment contract, in case employment refers to GP employee"
{% enddocs %}

{% docs fact_gp_employments_activity__organization_id %}
"Related id to organization table"
{% enddocs %}

{% docs fact_gp_employments_activity__payroll_event_id %}
"Payroll event identification"
{% enddocs %}

{% docs fact_gp_employments_activity__payroll_legal_entity_id %}
"Entity identification. FK for entity models"
{% enddocs %}

{% docs fact_gp_employments_activity__is_parallel_payroll %}
"Boolean flag to identify if the payroll event is PARALLEL"
{% enddocs %}

{% docs fact_gp_employments_activity__payroll_event_type %}
"Type of Payroll event. It could be REGULAR, PARALLEL or OFFCYCLE"
{% enddocs %}

{% docs fact_gp_employments_activity__unique_key %}
"Table PK. Concatenation of activity date and contract oid"
{% enddocs %}

{% docs fact_gp_employments_activity__activity_date %}
"Calendar date with active contracts"
{% enddocs %}

{% docs fact_gp_employments_activity__start_effective_date %}
"Start date of the contract. A contract may have a payroll days after its effective date and therefore not be considered active by this model on these days"
{% enddocs %}

# dim_gp_report_template_rows

{% docs dim_gp_report_template_rows__organization_id %}
Reference to organization model
{% enddocs %}

{% docs dim_gp_report_template_rows__payroll_legal_entity_id %}
Reference for entity model
{% enddocs %}

{% docs dim_gp_report_template_rows__payroll_report_column_id %}
Reference to payroll report column model
{% enddocs %}

{% docs dim_gp_report_template_rows__payroll_report_item_template_id %}
Table PK. Identify the payroll report template
{% enddocs %}

{% docs dim_gp_report_template_rows__payroll_report_item_template_row_id %}
Table PK
{% enddocs %}

{% docs dim_gp_report_template_rows__column_name %}
Column name in the template payroll report template file
{% enddocs %}

{% docs dim_gp_report_template_rows__header_position %}
Identify the position of the template header
{% enddocs %}

{% docs dim_gp_report_template_rows__header_rows %}
""
{% enddocs %}

{% docs dim_gp_report_template_rows__is_template_row_deleted %}
TRUE if the record was deleted in data source
{% enddocs %}

{% docs dim_gp_report_template_rows__is_templated_deleted %}
TRUE if the record was deleted in data source
{% enddocs %}

{% docs dim_gp_report_template_rows__legal_entity_name %}
Legal entity name
{% enddocs %}

{% docs dim_gp_report_template_rows__number_separator %}
Template separator in the csv file
{% enddocs %}

{% docs dim_gp_report_template_rows__organization_name %}
Organization name
{% enddocs %}

{% docs dim_gp_report_template_rows__should_not_map %}
TRUE if the record should not be mapped to the G2N report
{% enddocs %}

{% docs dim_gp_report_template_rows__template_name %}
Name of the template to be downloaded
{% enddocs %}

{% docs dim_gp_report_template_rows__template_created_at %}
Template creation date
{% enddocs %}

{% docs dim_gp_report_template_rows__template_row_created_at %}
Template last update date
{% enddocs %}

{% docs dim_gp_report_template_rows__template_deleted_at %}
Template deletion date
{% enddocs %}

# fact_gp_payroll_event_bulk_update

{% docs fact_gp_payroll_event_bulk_update__payroll_event_bulk_update_log_id %}
Table PK
{% enddocs %}

{% docs fact_gp_payroll_event_bulk_update__payroll_event_id %}
Reference to payroll event model
{% enddocs %}

{% docs fact_gp_payroll_event_bulk_update__file_name_uploaded %}
Name of the file uploaded in the payroll report bulk edit flow
{% enddocs %}

{% docs fact_gp_payroll_event_bulk_update__uploader_id %}
Client user ID
{% enddocs %}

{% docs fact_gp_payroll_event_bulk_update__created_at %}
Timestamp of when the payroll report volume was uploaded by the client
{% enddocs %}
