{% docs amplitude_users__groups %}
A dictionary to map profile type to Deel user ID on the format:
{
    profile_type: user_id
}
{% enddocs %}

{% docs amplitude_users__group_properties %}
A dictionary to map status to value, based on dim_profile:
{
    team_status: team_status,
    org_status: org_status,
    country: country,
    deel_hr_enabled: deel_hr_enabled,
    created_at: created_at
{% enddocs %}
