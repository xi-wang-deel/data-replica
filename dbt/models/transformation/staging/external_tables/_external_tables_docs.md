# stg_external_tables__invoice_summary_reports

{% docs stg_external_tables__invoice_summary_reports__invoice_summary_report_id %}
Primary key
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__file_name %}
File name of the json file that is uploaded to S3 with the summary report data
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__row_limit %}
Limit of number of rows that are displayed in the summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__num_results_returned %}
Number of results returned to summary report from the backend query.
Note, this number can be larger than `limit`.
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__num_rows_in_report %}
Number of rows displayed in summary report.
Note, this number cannot be larger than `limit`.
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_all_results_in_report %}
Whether or not all results returned from the backend are in the summary report.

Basically, if `num_results_returned <= row_limit`
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__created_at %}
Timestamp when the summary report was created.
This is derived from the `parameters` found in the source summary report json blob.
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_due_date_range_from_at %}
Timestamp for the summary report input filter invoice due date range start
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_due_date_range_to_at %}
Timestamp for the summary report input filter invoice due date range end
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_processed_date_range_from_at %}
Timestamp for the summary report input filter invoice processed date range start
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_processed_date_range_to_at %}
Timestamp for the summary report input filter invoice processed date range end
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_paid_date_range_from_at %}
Timestamp for the summary report input filter invoice paid date range start
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_paid_date_range_to_at %}
Timestamp for the summary report input filter invoice paid date range end
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_issued_date_range_from_at %}
Timestamp for the summary report input filter invoice issued date range start
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_issued_date_range_to_at %}
Timestamp for the summary report input filter invoice issued date range end
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_invoice_statuses %}
Array of string invoice statuses used for the summary report input filter
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_contract_oids %}
Array of string contract oids used for the summary report input filter
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__input_contract_ids %}
Array of string numeric contract ids used for the summary report input filter
{% enddocs %}
