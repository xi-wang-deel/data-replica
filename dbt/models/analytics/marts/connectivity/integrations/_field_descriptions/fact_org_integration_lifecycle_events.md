# fact_org_integration_lifecycle_events

{% docs fact_org_integration_lifecycle_events %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns organization lifecycle events on Deel-built integrations, with one row per organization per month.  
It classifies each month as one of `new`, `reactivation`, `retention`, `churn`, or `inactive`.
{% enddocs %}

{% docs fact_org_integration_lifecycle_events__lifecycle_status %}

| Lifecycle Status | Definition                                                                                              |
|------------------|---------------------------------------------------------------------------------------------------------|
| new              | Organizations newly onboarded or adopting an integration for the first time.                            |
| retention        | Organizations active in the previous month and still active in the current month.                       |
| churn            | Organizations active in the previous month but inactive in the current month. They can churn multiple times. |
| reactivation     | Organizations previously churned but have started using again.                                          |
| inactive         | Organizations that have churned and are no longer active, including cases where integrations such as accounting or hris have been inactive for several months without being deleted. |

{% enddocs %}

{% docs fact_org_integration_lifecycle_events__is_active %}
Flag whether the organization was active.
{% enddocs %}

{% docs fact_org_integration_lifecycle_events__activity_details %}
Activity details on integrations, such as integration id, name, category, and activity status, in array.
{% enddocs %}
