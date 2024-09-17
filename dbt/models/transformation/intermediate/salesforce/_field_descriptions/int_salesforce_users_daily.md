# int_salesforce_users_daily 

{% docs int_salesforce_users_daily__user_date_id %}
Unique key of user and date
{% enddocs %}

{% docs int_salesforce_users_daily__segment %}
Mapping from user_sales_segment_c since its introduction in August 2024; from the preceding field segment_c before_that
{% enddocs %}

{% docs int_salesforce_users_daily__sales_role %}
Mapping from role_c to determine if AE, GWC or SDR
{% enddocs %}

{% docs int_salesforce_users_daily__user_timezone %}
User timezine based on time_zone_sid_key
{% enddocs %}

{% docs int_salesforce_users_daily__hours_to_utc %}
Calcualtion to find the difference in horus from utc and the user's timezone
{% enddocs %}

