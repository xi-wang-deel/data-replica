# dim_organization_product_adoption

{% docs dim_organization_product_adoption__unique_key %}
Unique key for each row. Unique at intersection of Organization ID and Feature Name.
{% enddocs %}

{% docs dim_organization_product_adoption__onboarding_completed_date %}
Date field indicating when that Organization first completed onboarding. It is the smallest non-null value between
Onboarding completed at and Signup completed at
{% enddocs %}

{% docs dim_organization_product_adoption__first_adopted_date %}
Date field indicating the first date an Organization's usage of a feature entered the Adopted status
{% enddocs %}

{% docs dim_organization_product_adoption__days_to_value %}
This is the delta, in days, between the First Adopted Date and Onboarding Completed Date fields.
{% enddocs %}
