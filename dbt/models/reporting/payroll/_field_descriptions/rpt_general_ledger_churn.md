
# rpt_general_ledger_churn

{% docs rpt_general_ledger_churn__last_deel_gl_cycle_id %}
Payroll cycle ID with last Deel GL upload
{% enddocs %}

{% docs rpt_general_ledger_churn__organization_id %}
The id of each organization in the Deel platform
{% enddocs %}

{% docs rpt_general_ledger_churn__payroll_event_id %}
Table PK. Identify the payroll event (cycle)
{% enddocs %}

{% docs rpt_general_ledger_churn__payroll_legal_entity_id %}
The id of each legal entity in the Deel platform
{% enddocs %}

{% docs rpt_general_ledger_churn__csm %}
User name of the CSM agent/team
{% enddocs %}

{% docs rpt_general_ledger_churn__csm_email %}
Email of the CSM agent/team
{% enddocs %}

{% docs rpt_general_ledger_churn__current_active_contracts %}
Current number of active gp contracts for each entity
{% enddocs %}

{% docs rpt_general_ledger_churn__deel_gl_cycle_status %}
Identifies whether the entity has used the ICP GL again after having had cycles with Deel GL
{% enddocs %}

{% docs rpt_general_ledger_churn__is_entity_with_churn %}
TRUE if the entity has had at least one gp payroll cycle with which it has returned to using ICP GL after uploaded Deel GL. It has the same value for the same entity
{% enddocs %}

{% docs rpt_general_ledger_churn__is_first_cycle_with_deel_gl %}
TRUE if the gp payroll cycle is the cycle that had the first Deel GL upload by the entity
{% enddocs %}

{% docs rpt_general_ledger_churn__is_last_cycle_with_payroll_package %}
TRUE if it is the last cycle of the entity with any payroll package
{% enddocs %}

{% docs rpt_general_ledger_churn__legal_entity_name %}
The name of each legal entity in the Deel platform
{% enddocs %}

{% docs rpt_general_ledger_churn__months_since_first_gl_template_creation %}
Number of months since the first GL model was created
{% enddocs %}

{% docs rpt_general_ledger_churn__months_since_last_deel_gl %}
Number of months since the last Deel GL was uploaded
{% enddocs %}

{% docs rpt_general_ledger_churn__organization_name %}
The name of each organization in the Deel platform
{% enddocs %}

{% docs rpt_general_ledger_churn__payroll_event_type %}
Type of gp payroll cycle. It could be REGULAR, OFFCYCLE or PARALLEL
{% enddocs %}

{% docs rpt_general_ledger_churn__cycle_end_date %}
GP cycle end date
{% enddocs %}

{% docs rpt_general_ledger_churn__cycle_start_date %}
GP cycle start date
{% enddocs %}

{% docs rpt_general_ledger_churn__deel_gl_uploaded_at %}
Timestamp of the Deel GL upload in the cycle, if the cycle has this document
{% enddocs %}

{% docs rpt_general_ledger_churn__first_deel_gl_cycle_start_date %}
GP cycle start date of the cycle with the first Deel GL uploaded by the entity. It has the same value for the same entity
{% enddocs %}

{% docs rpt_general_ledger_churn__first_gl_template_created_at %}
Timestamp of the first Deel GL template created by the entity. It has the same value for the same entity
{% enddocs %}

{% docs rpt_general_ledger_churn__last_deel_gl_cycle_start_date %}
Start date of the last cycle with Deel GL loaded by the entity 
{% enddocs %}
