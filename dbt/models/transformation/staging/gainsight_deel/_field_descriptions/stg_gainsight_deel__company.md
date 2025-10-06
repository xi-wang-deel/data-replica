# stg_gainsight_deel__company

{% docs stg_gainsight_deel__company__gs_company_id %}
Unique GSID of the Company, this Relationship is associated with
{% enddocs %}

{% docs stg_gainsight_deel__company__organization_id %}
The Deel organization ID extracted from the GS company
{% enddocs %}

{% docs stg_gainsight_deel__company__sf_account_id %}
Salesforce Account ID associated with the GS company
{% enddocs %}

{% docs stg_gainsight_deel__company__total_workforce %}
Total number of employees associated with the GS company
{% enddocs %}

{% docs stg_gainsight_deel__company__gs_onboarding_stage %}
Stage field from gainsight to denote whether an organization is in onboarding, or onboarding is complete. Note: differs 
from stage_c in Salesforce
{% enddocs %}

{% docs stg_gainsight_deel__company__organization_name %}
Name of the organization in GS
{% enddocs %}

{% docs stg_gainsight_deel__company__created_at %}
Timestamp in which the organization was created
{% enddocs %}

{% docs stg_gainsight_deel__company__created_date %}
Creation date for the organization
{% enddocs %}

{% docs stg_gainsight_deel__company__updated_at %}
Timestamp that the company record was last updated
{% enddocs %}

{% docs stg_gainsight_deel__company___fivetran_synced %}
Timestamp that the organization record was last updated in fivetran
{% enddocs %}

{% docs stg_gainsight_deel__company__stakeholder_seniority_level_finance %}
Seniority level (1-5) of client's finance stakeholder.
{% enddocs %}

{% docs stg_gainsight_deel__company__stakeholder_seniority_level_hr %}
Seniority level (1-5) of client's HR stakeholder.
{% enddocs %}

{% docs stg_gainsight_deel__company__csm_journey %}
Gainsight calculates CSM journey as CSM Owned if: CSM Client Segment is not SMB - Pooled Scale, status is active and stage is not onboarding.
OR if: Status is active and First Payment Date > Last 30 days (aka 30+ days ago).
If neither of these groups of arguments are true, the company's CSM journey is set to Escalations Only.
{% enddocs %}

{% docs stg_gainsight_deel__company__collections_handover_reason %}
Reason of debt handover from CS team to Credit Control team
{% enddocs %}

{% docs stg_gainsight_deel__company__key_client_tier_exception %}
Manual checkbox added in gainsight. If marked to true, the company's segment will be bumped out one level. For example, go from L2 defined by business rules to L1. Not used currently.
{% enddocs %}

{% docs stg_gainsight_deel__company__key_client_tier_exception_dropdown %}
Manual dropdown added in gainsight. If it contains a value, it will override calculation and the company's segment will be the one in the dropdown selection.
{% enddocs %}

{% docs stg_gainsight_deel__company__hris %}
Human Resources Information System (HRIS) used by the client.
{% enddocs %}

{% docs stg_gainsight_deel__company__status %}
Company operational status.
{% enddocs %}

{% docs stg_gainsight_deel__company__region_rev_ops %}
Geographic region assigned by the Revenue Operations team.
{% enddocs %}

{% docs stg_gainsight_deel__company__csm_manager %}
Manager responsible for the assigned Customer Success Manager (CSM).
{% enddocs %}

{% docs stg_gainsight_deel__company__contractor_eor_provider %}
Vendor or platform used by the client to manage EOR contractors.
{% enddocs %}

{% docs stg_gainsight_deel__company__global_payroll %}
Global payroll used by the client.
{% enddocs %}

{% docs stg_gainsight_deel__company___domestic_payroll %}
Domestic payroll used by the client.
{% enddocs %}

{% docs stg_gainsight_deel__company___csm_pulse %}
CSM pulse.
{% enddocs %}