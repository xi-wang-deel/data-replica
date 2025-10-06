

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
