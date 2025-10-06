# int_organization_csat_daily


{% docs int_organization_csat_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_csat_daily__organization_id %}
Deel organization identifier sourced from the product reviews object
{% enddocs %}

{% docs int_organization_csat_daily__reporting_date %}
Day that the organization's CSAT reviews were submitted
{% enddocs %}

{% docs int_organization_csat_daily__csat_reviews_submitted %}
Total number of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__csat_reviews_submitted_good %}
Number of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__csat_reviews_submitted_bad %}
Number of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__csat_reviews_submitted_neutral %}
Number of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__daily_rating_details %}
JSON object containing information about the submission. Including `review_id`, `profile_id`, `created_at`, `rating`, and `category`.
{% enddocs %}
