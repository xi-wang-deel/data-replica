
{% docs fact_churn_and_retention__contract_oid %}
Contract OID from Deel platform.
{% enddocs %}

{% docs fact_churn_and_retention__has_onboarding_assignment %}
Returns TRUE if assigned sf_csm_id value belongs to a salesforce user with sub_department_c equal to 'Onboarding'. The process dependency is that an organization assigned to an OBM is still in Onboarding, or no longer managed.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_wework %}
Boolean to mark whether the organization had at least 1 active wework pass at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_jira_client_escalated %} 
Returns TRUE if an Organization has a Client Escalation ticket created in JIRA during the given month. Utilzing only Issue Types in ('Scale Client Escalations', 'Client Escalation').
{% enddocs %}

{% docs fact_churn_and_retention__is_org_hofy %}
Boolean to mark whether the organization had at least 1 active hofy equipment at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_provided %}
Boolean to mark whether the organization had at least 1 active provided equipment at a given point in time. Non-hofy equipment given by the client externally.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_nda %}
Boolean to mark whether the organization had at least 1 active nda at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_travel_insurance %}
Boolean to mark whether the organization had at least 1 active travel insurance at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_dpa %}
Boolean to mark whether the organization had at least 1 active dpa at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_shield %}
Boolean to mark whether the organization had at least 1 active shield contract at a given point in time.
{% enddocs %}
