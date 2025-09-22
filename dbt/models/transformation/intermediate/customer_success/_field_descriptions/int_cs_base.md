# int_cs_base

{% docs int_cs_base__account_csm_id %}
Identifier for the organization's CSM.
{% enddocs %}

{% docs int_cs_base__date_org_id %}
Surrogate key created from partition date and organization id.
{% enddocs %}

{% docs int_cs_base__account_owner_id %}
Identifier for the organization's Account Owner.
{% enddocs %}

{% docs int_cs_base__csm_start_date %}
Date when the CSM's employment started.
{% enddocs %}

{% docs int_cs_base__csm_actual_end_date %}
Date when the CSM's employment ended.
{% enddocs %}

{% docs int_cs_base__account_csm_email %}
Email of the organization's CSM at the reporting date.
{% enddocs %}

{% docs int_cs_base__account_csm_name %}
Name of the organization's CSM at the reporting date.
{% enddocs %}

{% docs int_cs_base__account_csm_job_title %}
Job title of the account csm.
{% enddocs %}

{% docs int_cs_base__normalized_csm_name %}
Coalesce of account_csm_name and 'other'. Used for downstream analysis.
{% enddocs %}

{% docs int_cs_base__csm_target_group %}
Categorizes the type of CSM assigned to an organization based on their name or role, used to determine how engagement targets and job title logic should be applied.
The possible values are:
- `scaled_pooled`: The account is handled by a pooled or scaled CSM team (e.g., "CSM Urgent Assist", "Pooled Scale")
- `no_target`: The account is handled by a general support or shared services team (e.g., "CSM Team", "Support Team", "Other") — no engagement targets apply
- `assigned`: CSM is assigned to the account (not part of a pooled group)
{% enddocs %}

{% docs int_cs_base__account_csm_manager_name %}
Name of the manager of the organization's CSM at the reporting date.
{% enddocs %}

{% docs int_cs_base__account_csm_region %}
Region of the organization's CSM.
{% enddocs %}

{% docs int_cs_base__account_csm_sub_region %}
Sub-Region of the organization's CSM.
{% enddocs %}

{% docs int_cs_base__account_owner_region %}
Region of the organization's Account Owner.
{% enddocs %}

{% docs int_cs_base__account_owner_sub_region %}
Sub-Region of the organization's Account Owner.
{% enddocs %}

{% docs int_cs_base__days_since_csm_start_date %}
Number of days between CSM Start Date and Reporting Date.
{% enddocs %}

{% docs int_cs_base__open_opportunities %}
Number of open opportunities for the organization as of the Reporting Date.
{% enddocs %}

{% docs int_cs_base__hris_opportunities %}
Number of total HRIS opportunities for the organization as of the Reporting Date.
{% enddocs %}

{% docs int_cs_base__contractor_eor_opportunities %}
Number of total Contractor / EOR opportunities for the organization as of the Reporting Date.
{% enddocs %}

{% docs int_cs_base__global_payroll_opportunities %}
Number of total GP opportunities for the organization as of the Reporting Date.
{% enddocs %}

{% docs int_cs_base__domestic_payroll_opportunities %}
Number of total DP opportunities for the organization as of the Reporting Date.
{% enddocs %}

{% docs int_cs_base__is_escalations_only %}
Defines if organization's CSM Journey is 'Escalations Only'.
{% enddocs %}

{% docs int_cs_base__is_csm_scaled_pooled %}
Boolean flag that defines if a CSM assigned to the organization at reporting date is 'Scaled Pooled' or 'CSM team'.
{% enddocs %}

{% docs int_cs_base__is_csm_currently_active %}
Boolean flag that defines if a CSM assigned to the organization at reporting date is currently employed at Deel.
{% enddocs %}

{% docs int_cs_base__is_csm_ramping_up %}
Boolean flag that defines if a CSM is considered 'ramping' in the Reporting Date (CSM Start Date within the previous 60 days).
{% enddocs %}