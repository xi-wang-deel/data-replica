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

{% docs stg_salesforce_deel_users_daily__crediting_role %}
When the role is GWC then 'Expansion' and when role is AE then 'New Business'. If the role is head of/hybrid/leader etc then 'Both'
{% enddocs %}

{% docs int_salesforce_users_daily__solution_consultant_role %}
Grouping of roles that are solution consultants under AE and GWC. Used for SC Referral Source field.
{% enddocs %}

{% docs int_salesforce_users_daily__role_group %}
Grouping of roles under SDR, AE, CS and Partner. Used for QSC field.
{% enddocs %}

{% docs int_salesforce_users_daily__partition_date %}
Date that the snapshot is for, taken at midnight before the next day
{% enddocs %}

{% docs int_salesforce_users_daily__max_partition_date %}
Maximum snapshot date in the table, can be compared to partition date to find the most recent row for an entity in the table
{% enddocs %}
