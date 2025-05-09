# amplitude_user_properties

{% docs amplitude_user_properties__user_uuid %}
Front-end id used in the app for user accounts, that uniquely corresponds to a user_id 
which is used in the back-end,in models like the dim_user.
The change from user_id to user_uuid happened on December 6, 2023.
{% enddocs %}

{% docs amplitude_user_properties__user_properties %}
A dictionary to map status to value, based on dim_user:
{
    hashed_email: hashed_email,
    hashed_phone_number: hashed_phone_number,
    deel_user_id: deel_user_id,
    has_active_direct_reports: has_active_direct_reports
}
{% enddocs %}