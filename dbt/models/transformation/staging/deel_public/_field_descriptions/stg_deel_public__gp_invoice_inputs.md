# stg_deel_public__gp_invoice_inputs

{% docs stg_deel_public__gp_invoice_inputs__gp_invoice_inputs_id %}
Table PK. Identify the invoice input
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__legal_entity_id %}
FK to legal entity models. It is the entity of the payroll cycle of the invoice to be created
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__global_payroll_monthly_fees_id %}
Foreign key to global payroll monthly fees table
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__payroll_event_id %}
FK to payroll events table. It is the identification of global payroll cycle
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__invoice_id %}
FK to invoice table
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__updated_by %}
ID of the user who updated the invoice input
{% enddocs %}

{% docs stg_deel_public__funding_amount_currency %}
GP Funding amount currency
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__status %}
Whether the client has approved the inputs of this invoice
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__reason_for_changes %}
Reasons for editing the invoice items
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__payroll_event_type %}
Materialized value for payroll event type, can be REGULAR for normal cycle runs or OFFCYCLE for off-cycle runs
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__medical_visits %}
Number of medical visits per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__total_employees %}
Number of active employees in the legal entity in this cycle. STARTES and LEAVERS are count as active employee
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__work_visas %}
Number of advance payments per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__employee_agreements %}
Number of employee agreements per contract
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__new_reports_and_modifications %}
Hours invested for new reports and modifications
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__meal_vouchers %}
Number of meal vouchers per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__starters %}
Number of starting employees in the legal entity in this cycle, is null for off-cycle
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__leavers %}
Number of leaving employees in the legal entity in this cycle, is null for off-cycle{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__new_branch_creation_assistances %}
Number of new branch creation assistances
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__china_declarations %}
Number of china declarations per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__funding_amount %}
Funding amount needed for this cycle
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__custom_items %}
""
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__global_re_runs %}
How many global reruns were applied
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__non_automated_lodgements %}
Number of meal vouchers per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__electronic_safe_payslips %}
Number of electronic safe payslips per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__bank_accounts_opened %}
Number of bank accounts opened per employee, per month
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__legal_control_assistance_hours %}
Hours invested for legal control assistance
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__exceptional_matters_hours %}
Hours invested for exceptional matters
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__has_setup_entity_fee %}
When this cycle is the first one for the legal entity, we will need to include the setup fee
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__invoice_issue_date %}
The date when the invoice for this invoice input will be issued
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__cycle_start_date %}
GP cycle start date
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__cycle_end_date %}
GP cycle end date
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__created_at %}
Timestamp of the record creation
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__updated_at %}
Timestamp of the record update
{% enddocs %}

{% docs stg_deel_public__gp_invoice_inputs__payroll_change_reasons %}
Semi-structured field that stores the history of the reason for the payroll changes and whether to charge the client for the change.
It is the used to calculate the number of global payroll reruns
{% enddocs %}
