# amplitude_organization_properties

{% docs amplitude_organization_properties__organization_uuid %}
Front-end id used in the app for organizations, that uniquely corresponds to a organization_id 
which is used in the back-end, in models like the dim_organization.
{% enddocs %}


{% docs amplitude_organization_properties__group_properties %}
A dictionary to map status to value, based on dim_organization:
{
    organization_id: organization_id,
    is_organization_churned: is_churn,
    cs_customer_tier: cs_customer_tier,
    account_csm_segment: account_csm_segment,
    is_onboarding_completed: is_onboarding_completed,
    is_deel_hr_enabled: is_deel_hr_enabled,
    is_global_payroll_enabled: is_global_payroll_enabled,,
    deel_organization_id, organizations.organization_id,
    org_age_in_months, organizations.org_age_in_months,
    count_total_contracts_active, organizations.count_total_contracts_active,
    count_eor_contracts_active, organizations.count_eor_contracts_active,
    count_ic_contracts_active, organizations.count_ic_contracts_active,
    count_shielded_contracts_active, organizations.count_shielded_contracts_active,
    count_gp_contracts_active, organizations.count_gp_contracts_active,
    count_hris_contracts_active, organizations.count_hris_contracts_active,
    count_peo_contracts_active, organizations.count_peo_contracts_active

}
{% enddocs %}

{% docs amplitude_organization_properties__updated_at %}
This is the timestamp of when the organization entry was last updated to reflect changes in the properties.
{% enddocs %}