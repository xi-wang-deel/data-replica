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
