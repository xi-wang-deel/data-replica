# int_invoice_summary_reports

{% docs int_invoice_summary_reports__num_db_invoices %}
Number of invoices from invoices data associated with summary report using summary report input parameters
{% enddocs %}

{% docs int_invoice_summary_reports__num_report_invoices %}
Number of invoices from report output data
{% enddocs %}

{% docs int_invoice_summary_reports__db_invoice_amount_total %}
The sum of amounts of invoices from invoices data associated with summary report using summary report input parameters
{% enddocs %}

{% docs int_invoice_summary_reports__report_invoice_amount_total %}
The sum of amounts of invoices from report output data
{% enddocs %}

{% docs int_invoice_summary_reports__is_total_amount_equal %}
True if db_invoice_amount_total = report_invoice_amount_total
{% enddocs %}

{% docs int_invoice_summary_reports__is_amount_of_matched_equal %}
True if db_invoice_amount_total = report_invoice_amount_total of invoices that exist both in db an report 
{% enddocs %}

{% docs int_invoice_summary_reports__num_report_parts %}
The number of files that report includes
{% enddocs %}

{% docs int_invoice_summary_reports__file_names %}
The names of files that report includes
{% enddocs %}

{% docs int_invoice_summary_reports__invoices_exist_only_in_db %}
List of mismatched invoice oid that exist only in db
{% enddocs %}

{% docs int_invoice_summary_reports__invoices_exist_only_in_report %}
List of mismatched invoice oid that exist only in report
{% enddocs %}

{% docs int_invoice_summary_reports__is_counts_equal %}
Whether or not the count of invoices returned are equal when comparing summary reports and invoice data
{% enddocs %}

{% docs int_invoice_summary_reports__platform_invoice_ids %}
Array of invoice ids from invoices data that are associated with summary report using summary report input parameters
{% enddocs %}
