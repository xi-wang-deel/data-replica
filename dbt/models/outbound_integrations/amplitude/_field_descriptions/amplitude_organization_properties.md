# amplitude_organization_properties

{% docs amplitude_organization_properties__organization_uuid %}
Front-end id used in the app for organizations, that uniquely corresponds to a organization_id 
which is used in the back-end, in models like the dim_organization.
{% enddocs %}


{% docs amplitude_organization_properties__group_properties %}
A dictionary to map status to value, based on dim_organization:
{
    is_organization_churned: is_churn,
    cs_customer_tier: cs_customer_tier,
    is_onboarding_completed: is_onboarding_completed,
    is_deel_hr_onboarding_completed: is_deel_hr_onboarding_completed

}
{% enddocs %}