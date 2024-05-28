# int_organization_csat_daily


{% docs int_organization_csat_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit.
{% enddocs %}

{% docs int_organization_csat_daily__organization_id %}
TBD
{% enddocs %}

{% docs int_organization_csat_daily__date %}
TBD
{% enddocs %}

{% docs int_organization_csat_daily__reviews_submitted %}
Total number of CSAT reviews recorded for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__good_reviews_submitted %}
Number of CSAT reviews recorded with a `good` rating for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__bad_reviews_submitted %}
Number of CSAT reviews recorded with a `bad` rating for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__neutral_reviews_submitted %}
Number of CSAT reviews recorded with a `nuetral` rating for an organization in a given time period. This metric is tracked by the day of submission.
{% enddocs %}

{% docs int_organization_csat_daily__daily_rating_details %}
JSON object containing information about the submission. Including `review_id`, `profile_id`, `created_at`, `rating`, and `category`.
{% enddocs %}
