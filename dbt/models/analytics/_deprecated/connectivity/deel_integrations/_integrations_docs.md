# fact_integrations_org_activity

{% docs fact_integrations_org_activity__organization_id %}
The id of organization. Can be joined on dim_organizations.
{% enddocs %}

{% docs fact_integrations_org_activity__ats_integrations %}
The list of created ats integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__bookkeeping_integrations %}
The list of created bookkeeping integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__communications_integrations %}
The list of created communications integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__expense_integrations %}
The list of created expense integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__hris_integrations %}
The list of created HRIS integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__sso_integrations %}
The list of created SSO integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__calendar_integrations %}
The list of created calendar integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__equity_integration %}
The name of the equity integration.
{% enddocs %}

{% docs fact_integrations_org_activity__equity_integrations %}
The list of created equity integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__has_active_equity_integration %}
Flag whether the organization has any active equity integration in a given month.
{% enddocs %}

{% docs fact_integrations_org_activity__category_first_integration %}
Category of the organization's first integration in that month.
{% enddocs %}

{% docs fact_integrations_org_activity__category_first_active_integration %}
Category of the organization's first active integration in that month.
{% enddocs %}

{% docs fact_integrations_org_activity__type_first_integration %}
First integration type of the organization in that month.
{% enddocs %}

{% docs fact_integrations_org_activity__type_first_active_integration %}
First active integration type of the organization in that month.
{% enddocs %}

{% docs fact_integrations_org_activity__has_integration %}
True if organization in the activity month has 1+ integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__has_active_integration %}
True if organization in the activity month has 1+ activated integrations.
{% enddocs %}

{% docs fact_integrations_org_activity__has_new_1st_integration %}
True if organization in the activity month has 1+ integrations and didn't have any integrations in the previous month.
{% enddocs %}

{% docs fact_integrations_org_activity__has_new_1st_active_integration %}
True if organization in the activity month has 1+ activated integrations and didn't have any active integrations in the previous month.
{% enddocs %}

{% docs fact_integrations_org_activity__activity_month %}
Calendar month during which organization has 1+ integrations.
{% enddocs %}