
# dim_signup_and_onboarding_profile_steps

{% docs dim_signup_and_onboarding_profile_steps__profile_step_id %}
"unique key"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__profile_id %}
"profile id of the user signing up"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__current_step %}
"current step onboarding step"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__current_step_completed_datetime %}
""
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__previous_step %}
""
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__profile_type %}
"profile type of the profile"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__groups_minutes_spent_on_each_step %}
"Categorizes the time spent at each step into time range groups, such as '<10m' for less than 10 minutes, '10m-20m' for 10 to 20 minutes, up to '7d<' for more than 7 days"
{% enddocs %}

{% docs dim_signup_and_onboarding_profile_steps__groups_minutes_spent_on_each_step_number %}
"Assigns a numerical value to each time range group defined in groups_minutes_spent_on_each_step, where '<10m' is 1, '10m-20m' is 2, and so on, up to '7d<' which is assigned 14"
{% enddocs %}
