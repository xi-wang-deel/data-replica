# rpt_cs_ic_risk_smb_pooled

{% docs rpt_cs_ic_risk_smb_pooled__account_owner %}
Name of the account's owner at Deel
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__csm %}
User name of the CSM agent/team
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__poc_email %}
Email address of the primary point of contact (POC) for the organization
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__max_active_contracts_ty %}
Maximum number of active IC contracts observed for the organization since 2025-01-01
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__deactivated_contract_oids %}
Array of unique identifiers (OIDs) for IC contracts deactivated in the last 7 days
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__deactivated_contract_ids %}
Array of unique identifiers (IDs) for IC contracts deactivated in the last 7 days
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__deactivated_contracts_this_week %}
Number of IC contracts deactivated in the last 7 days for the organization
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__active_contracts %}
Number of currently active IC contracts for the organization as of today
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__date_max_active_contracts_ty %}
Date on which the organization had the maximum number of active IC contracts
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__termination_created_week %}
Date of the termination created week
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__deactivation_window_start %}
Since the report looks at last 7 days, this marks the date of the start of the window.
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__deactivation_window_end %}
Since the report looks at last 7 days, this marks the date of the end of the window.
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__termination_ids %}
Array that aggregates all the termination ids.
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__termination_created_at_dates %}
Array that aggregates all the termination created at dates.
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__expected_end_dates %}
Array that aggregates all the expected end dates.
{% enddocs %}

{% docs rpt_cs_ic_risk_smb_pooled__is_high_risk %}
Boolean flag as true if the number of deactivated contracts is less than 50% the maximum number of activated contracts for this year.
{% enddocs %}