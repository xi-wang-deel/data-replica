# stg_deel_adjustments__on_demand_payroll

{% docs stg_deel_adjustments__on_demand_payroll__contract_oid %}
Contract related to ODP. External reference to public.contract.oid
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__invoice_id %}
Id of the invoice generated for the OFF-CYCLE payment. 
External reference to public.invoice.id
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__legacy_id %}
Reference to migrated EOR ODP id
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__on_demand_payroll_id %}
Sequential primary key for the table
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__public_id %}
Unique public uuid identifier
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__submitted_by_profile_id %}
Id of user profile that submitted the ODP. 
External reference to public.profile.id
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__initiated_by %}
Let us know whose kind of user started the ODP.
Values could be: TERMINATION, CLIENT and DEEL
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__is_active %}
Define if the ODP is active or already finished
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__status %}
Status that represent which step the on demand payroll is at the moment
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__deel_reviewed_at %}
Date when ODP has been reviewed by Deel
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__estimated_payday_at %}
Estimated date when employee will be paid. submitted_at + ODP buffer
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__submitted_at %}
Date when ODP has been submitted
{% enddocs %}

{% docs stg_deel_adjustments__on_demand_payroll__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}
