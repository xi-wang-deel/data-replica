# int_payroll_calendar_steps_mapped

{% docs int_payroll_calendar_first_payslip_published_at %}
After a payroll is closed, this is the first timestamp of when the payslip has been published on entity + cycle level
{% enddocs %}

{% docs int_payroll_calendar_last_payslip_published_at %}
After a payroll is closed, this is the last timestamp of when the payslip has been published on entity + cycle level
{% enddocs %}

{% docs int_payroll_calendar_is_liability_payment_uploaded %}
TRUE value if a payroll event has generated Liability Payment package 
{% enddocs %}

{% docs int_payroll_calendar_is_salary_payment_uploaded %}
TRUE value if a payroll event has generated Salary Payment package 
{% enddocs %}

{% docs int_payroll_calendar_is_gl_report_uploaded %}
TRUE value if a payroll event has uploaded General Ledger report
{% enddocs %}

{% docs int_payroll_calendar_is_liabilities_report_uploaded %}
TRUE value if a payroll event has uploaded Liabilities report
{% enddocs %}

{% docs int_payroll_calendar_is_g2n_report_uploaded %}
TRUE value if a payroll event has uploaded G2N report
{% enddocs %}

# int_payroll_event_steps_mapped

{% docs int_payroll_event_first_payroll_submitted_at %}
First date the client submitted the payroll report
{% enddocs %}

{% docs int_payroll_event_last_payroll_submitted_at %}
Last date the client submitted the payroll report
{% enddocs %}

{% docs int_payroll_event_first_payroll_prm_uploaded_at %}
First date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory
{% enddocs %}

{% docs int_payroll_event_last_payroll_prm_uploaded_at %}
Last date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory
{% enddocs %}

{% docs int_payroll_event_first_payroll_published_at %}
First date the PRM published the payroll package on GP Cycle View
{% enddocs %}

{% docs int_payroll_event_last_payroll_published_at %}
Last date the PRM  published the payroll package on GP Cycle View
{% enddocs %}

{% docs int_payroll_event_first_payroll_approved_at %}
First date the client approved the payroll event
{% enddocs %}

{% docs int_payroll_event_last_payroll_approved_at %}
Last date the client approved the payroll event
{% enddocs %}

# int_gp_customer_deliverables

{% docs int_gp_customer_deliverables__customer_deliverable_id %}
"Customer deliverable ID"
{% enddocs %}

{% docs int_gp_customer_deliverables__document_type_id %}
"foreign key reference to document type"
{% enddocs %}

{% docs int_gp_customer_deliverables__legal_entity_id %}
"foreign key reference to legal entity"
{% enddocs %}

{% docs int_gp_customer_deliverables__cadence %}
"Deliverable cadence one of MONTHLY, PER_CYCLE"
{% enddocs %}

{% docs int_gp_customer_deliverables__country_code %}
"Country code (e.g US, CA, CN)"
{% enddocs %}

{% docs int_gp_customer_deliverables__days_after_approval %}
"number of days after the approval date of the current cycle to deliver the document, null means delivery is part of payroll package"
{% enddocs %}

{% docs int_gp_customer_deliverables__delivery_method %}
"Delivery method one of DEEL"
{% enddocs %}

{% docs int_gp_customer_deliverables__document_description %}
A short description of this deliverable
{% enddocs %}

{% docs int_gp_customer_deliverables__document_name %}
Name of the deliverable
{% enddocs %}

{% docs int_gp_customer_deliverables__document_name_local %}
Name of the deliverable in local language
{% enddocs %}

{% docs int_gp_customer_deliverables__document_status %}
"Document status one of STATUTORY, CUSTOM"
{% enddocs %}

{% docs int_gp_customer_deliverables__document_type_description %}
Name of the deliverable in local language
{% enddocs %}

{% docs int_gp_customer_deliverables__document_type_label %}
Label of customer deliverable document type
{% enddocs %}

{% docs int_gp_customer_deliverables__region_code %}
"Region code (e.g NY, ON, CN-BJ)"
{% enddocs %}

{% docs int_gp_customer_deliverables__unique_key %}
"Table PK"
{% enddocs %}

{% docs int_gp_customer_deliverables__customer_deliverable_created_at %}
Creation date of the deliverable. It identifies when the document for a specific country was created but do not identify when a specific entity created the document
{% enddocs %}

{% docs int_gp_customer_deliverables__customer_deliverable_updated_at %}
Last update date of the deliverable
{% enddocs %}

{% docs int_gp_customer_deliverables__entity_document_created_at %}
Date when the legal entity created the payroll document 
{% enddocs %}

{% docs int_gp_customer_deliverables__entity_document_updated_at %}
""
{% enddocs %}

# int_gp_pricing

{% docs int_gp_pricing__creator_id %}
Person who applied the pricing to the organization or team
{% enddocs %}

{% docs int_gp_pricing__legal_entity_id %}
Entity ID
{% enddocs %}

{% docs int_gp_pricing__pricing_id %}
""
{% enddocs %}

{% docs int_gp_pricing__advance_repayment_fee_per_employee %}
Advance repayment fee per employee
{% enddocs %}

{% docs int_gp_pricing__assistance_creating_branch_fee_per_branch %}
Assistance creating a branch fee
{% enddocs %}

{% docs int_gp_pricing__assistance_legal_control_fee_per_hour %}
assistance legal control fee per hour
{% enddocs %}

{% docs int_gp_pricing__assistance_opening_bank_account_fee_per_account %}
Assistance opening bank account fee
{% enddocs %}

{% docs int_gp_pricing__breakpoint_sequence %}
A incremental number to maintain the order of the breakpoints
{% enddocs %}

{% docs int_gp_pricing__china_iit_declaration_fee_per_declaration %}
China IIT declaration fee per declaration
{% enddocs %}

{% docs int_gp_pricing__contracts_count %}
Number of contracts to apply the price once it hits this breakpoint
{% enddocs %}

{% docs int_gp_pricing__currency %}
Currency of the pricing configuration
{% enddocs %}

{% docs int_gp_pricing__electronic_safe_payslips_fee_per_employee %}
Electronic safe payslips fee
{% enddocs %}

{% docs int_gp_pricing__employee_agreement_fee_per_contract %}
Employee agreement fee per contract
{% enddocs %}

{% docs int_gp_pricing__eoy_report_fee_per_employee %}
End of the year report fee per employee
{% enddocs %}

{% docs int_gp_pricing__exceptional_matters_fee_per_hour %}
Exceptional matters fee flat
{% enddocs %}

{% docs int_gp_pricing__fee %}
Fee of the breakpoint
{% enddocs %}

{% docs int_gp_pricing__fee_leaver %}
Fee for handling termination per employee for an entity
{% enddocs %}

{% docs int_gp_pricing__fee_starter %}
Fee for handling onboarding pew new employee for an entity
{% enddocs %}

{% docs int_gp_pricing__fee_type %}
Type of the fee, FLAT, PER_CONTRACT, et
{% enddocs %}

{% docs int_gp_pricing__funding_fee %}
Fee for handling entity cycle funding with Deel (percentage)
{% enddocs %}

{% docs int_gp_pricing__global_rerun_fee_flat %}
Global rerun fee flat
{% enddocs %}

{% docs int_gp_pricing__is_standard %}
""
{% enddocs %}

{% docs int_gp_pricing__meal_voucher_fee_per_employee %}
Meal voucher fee per employee
{% enddocs %}

{% docs int_gp_pricing__medical_visit_fee_per_employee %}
Medical visit fee per employee
{% enddocs %}

{% docs int_gp_pricing__minimum_monthly_fee %}
Minimal monthly fee for a global payroll entity
{% enddocs %}

{% docs int_gp_pricing__non_automated_lodgement_fee_per_employee %}
Non automated lodgement fee
{% enddocs %}

{% docs int_gp_pricing__off_cycle_fee_flat %}
Off cycle fee flat
{% enddocs %}

{% docs int_gp_pricing__off_cycle_fee_per_employee %}
Off cycle fee per employee
{% enddocs %}

{% docs int_gp_pricing__payroll_connect_fee_min_flat %}
Minimum total fee for payroll connect
{% enddocs %}

{% docs int_gp_pricing__payroll_connect_fee_per_employee %}
Fee per employee for payroll connect
{% enddocs %}

{% docs int_gp_pricing__payroll_connect_setup_entity_fee_flat %}
Flat fee for payroll connect
{% enddocs %}

{% docs int_gp_pricing__platform_fee_discount %}
Percentage of discount for entity global payroll fees
{% enddocs %}

{% docs int_gp_pricing__pricing_plan_fee %}
Fee in usd of the pricing plan
{% enddocs %}

{% docs int_gp_pricing__pricing_plan_name %}
Name of the pricing plan'
{% enddocs %}

{% docs int_gp_pricing__reports_fee_per_hour %}
Reports fee per hour
{% enddocs %}

{% docs int_gp_pricing__salary_fee %}
""
{% enddocs %}

{% docs int_gp_pricing__setup_entity_fee_flat %}
Flat fee charged for setting up legal entities
{% enddocs %}

{% docs int_gp_pricing__treasury_fee_breakpoints %}
Breakpoints of the treasury fee
{% enddocs %}

{% docs int_gp_pricing__treasury_fee_key %}
Identifier of the treasury fee
{% enddocs %}

{% docs int_gp_pricing__treasury_fee_price %}
Price of the treasury fee
{% enddocs %}

{% docs int_gp_pricing__treasury_fee_type %}
Type of the treasury fee
{% enddocs %}

{% docs int_gp_pricing__type %}
Type of the pricing plan, can be either PRESET or CUSTOM
{% enddocs %}

{% docs int_gp_pricing__unique_key %}
Table PK
{% enddocs %}

{% docs int_gp_pricing__warranty_amount %}
Warranty amount for the pricing plan
{% enddocs %}

{% docs int_gp_pricing__work_visa_fee_per_visa %}
Work visa fee per visa
{% enddocs %}

{% docs int_gp_pricing__created_at %}
Time when the pricing breakpoint record was created
{% enddocs %}

# int_gp_report_template_rows

{% docs int_gp_report_template_rows__payroll_legal_entity_id %}
Reference for entity model
{% enddocs %}

{% docs int_gp_report_template_rows__payroll_report_column_id %}
Reference to payroll report column model
{% enddocs %}

{% docs int_gp_report_template_rows__payroll_report_item_template_id %}
Table PK. Identify the payroll report template
{% enddocs %}

{% docs int_gp_report_template_rows__payroll_report_item_template_row_id %}
Table PK
{% enddocs %}

{% docs int_gp_report_template_rows__column_name %}
Column name in the template payroll report template file
{% enddocs %}

{% docs int_gp_report_template_rows__header_position %}
Identify the position of the template header
{% enddocs %}

{% docs int_gp_report_template_rows__header_rows %}
""
{% enddocs %}

{% docs int_gp_report_template_rows__is_template_row_deleted %}
TRUE if the record was deleted in data source
{% enddocs %}

{% docs int_gp_report_template_rows__is_templated_deleted %}
TRUE if the record was deleted in data source
{% enddocs %}

{% docs int_gp_report_template_rows__number_separator %}
Template separator in the csv file
{% enddocs %}

{% docs int_gp_report_template_rows__should_not_map %}
TRUE if the record should not be mapped to the G2N report
{% enddocs %}

{% docs int_gp_report_template_rows__template_name %}
Name of the template to be downloaded
{% enddocs %}

{% docs int_gp_report_template_rows__template_created_at %}
Template creation date
{% enddocs %}

{% docs int_gp_report_template_rows__template_row_created_at %}
Template last update date
{% enddocs %}

{% docs int_gp_report_template_rows__template_deleted_at %}
Template deletion date
{% enddocs %}

{% docs int_gp_report_template_rows__organization_id %}
Reference to organization model
{% enddocs %}

{% docs int_gp_report_template_rows__legal_entity_name %}
Legal entity name
{% enddocs %}

{% docs int_gp_report_template_rows__organization_name %}
Organization name
{% enddocs %}