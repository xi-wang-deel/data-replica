# int_zendesk_support_deel__users

{% docs int_zendesk_support_deel__users__profile_organization_id %}
Unique ID of the organization on the profile linked to the ZD user email
{% enddocs %}

{% docs int_zendesk_support_deel__users__group_categories %}
List of group categories that the user is in
{% enddocs %}

{% docs int_zendesk_support_deel__users__group_ids %}
List of IDs of the groups that the user is in
{% enddocs %}

{% docs int_zendesk_support_deel__users__group_names %}
List of names of groups that the user is in
{% enddocs %}

{% docs int_zendesk_support_deel__users__is_profile_tagged_in_admin_as_vip_eor %}
Indicates whether the Deel profile or contract linked to the ZD user email is tagged as VIP
{% enddocs %}

{% docs int_zendesk_support_deel__users__is_profile_tagged_in_admin_as_expedite %}
Indicates whether the Deel profile or contract linked to the ZD user email is tagged as Expedite
{% enddocs %}

{% docs int_zendesk_support_deel__users__organization_name %}
Name of the organization on the profile linked to the ZD user email
{% enddocs %}

{% docs int_zendesk_support_deel__users__profile_type %}
Profile type of the user
{% enddocs %}

{% docs int_zendesk_support_deel__users__employee_start_date %}
Employment start date sourced from HRIS profiles (work_email match). Represents the worker’s first day according to HR data.
{% enddocs %}

{% docs int_zendesk_support_deel__users__agent_cohort %}
Cohort week for the agent, computed as week-truncated `employee_start_date` (HRIS-based) and only for roles agent/admin.
{% enddocs %}

{% docs int_zendesk_support_deel__users__agent_cohort_starting_flag %}
Four-week training completion flag for agents/admin, computed as week-truncated `employee_start_date + 4 weeks`.
{% enddocs %}

{% docs int_zendesk_support_deel__users__agent_department %}
Department of the ZD user (Deel employee)
{% enddocs %}

{% docs int_zendesk_support_deel__users__agent_direct_manager_email %}
Manager's email of the ZD user (Deel employee)
{% enddocs %}

{% docs int_zendesk_support_deel__users__agent_direct_manager_name %}
Manager's name of the ZD user (Deel employee)
{% enddocs %}
