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
