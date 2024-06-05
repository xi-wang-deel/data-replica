# stg_external_tables__invoice_summary_reports

{% docs stg_external_tables__invoice_summary_reports__invoice_summary_report_id %}
One invoice summary report might have > 1 part (record)
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__organization_id %}
Foreign key to organization id for which the summary report is generated
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__team_ids %}
Array of foreign keys to team ids for which summary report is generated
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__file_name %}
File name of the json file that is uploaded to S3 with the summary report data
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__report_timezone %}
Timezone for summary report generation
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__row_limit %}
Limit of number of rows that are displayed in the summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__num_results %}
Number of results returned to summary report from the backend query.
Note, this number can be larger than `limit`.
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__num_rows %}
Number of rows displayed in summary report.
Note, this number cannot be larger than `limit`.
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__query_offset %}
Offset used in backend query to populate summary report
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

{% docs stg_external_tables__invoice_summary_reports__is_all_results_lt_eq_limit %}
Whether or not all results returned from the backend are within the summary report limit.

Basically, if `num_results <= row_limit`
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_invoice_status_filter_used %}
Whether or not an invoice status filter is used to generate summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_due_date_range_filter_used %}
Whether or not a due date range filter is used to generate summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_processed_date_range_filter_used %}
Whether or not a processed date range filter is used to generate summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_paid_date_range_filter_used %}
Whether or not a paid date range filter is used to generate summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_issued_date_range_filter_used %}
Whether or not a issued date range filter is used to generate summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_contract_oids_filter_used %}
Whether or not a contract oids filter is used to generate summary report
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_contract_ids_filter_used %}
Whether or not a contract ids filter is used to generate summary report
{% enddocs %}


{% docs stg_external_tables__invoice_summary_reports__primary_key %}
Unique key for each record
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__is_generated_using_custom_field_input %}
Whether or not the invoice summary report was generated using custom field filters.

These custom field filters are dynamic and unique to a given organization. 
Thus, it is complex to model out every potentially possible custom field filter.

In light of this, we can just flag reports generated using custom fields and filter out downstream if desired.
{% enddocs %}

{% docs stg_external_tables__invoice_summary_reports__output_rows %}
Json with output of summary report.
{% enddocs %}

