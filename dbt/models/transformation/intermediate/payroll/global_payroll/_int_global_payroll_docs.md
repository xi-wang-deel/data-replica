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