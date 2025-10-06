# stg_bigdot_deel__courses

{% docs stg_bigdot_deel__courses__user_id %}
The internal user identifier from the HRIS system, used to join with other organizational datasets.
{% enddocs %}

{% docs stg_bigdot_deel__courses__course_id %}
A unique identifier for the course in the Big DOT system.
{% enddocs %}

{% docs stg_bigdot_deel__courses__username %}
The user’s login or email identifier in the Big DOT system, typically aligned with corporate email.
{% enddocs %}

{% docs stg_bigdot_deel__courses__course_type %}
Categorization of the course (e.g., mandatory, optional). Helps distinguish required compliance content.
{% enddocs %}

{% docs stg_bigdot_deel__courses__full_name %}
The full name of the user as recorded in the Big DOT platform.
{% enddocs %}

{% docs stg_bigdot_deel__courses__course_code %}
A code associated with the course in the Big DOT system, often used for internal tracking.
{% enddocs %}

{% docs stg_bigdot_deel__courses__course_name %}
The name of the training course as provided by Big DOT.
{% enddocs %}

{% docs stg_bigdot_deel__courses__user_status %}
The current status of the user in the learning system (e.g., active, inactive).
{% enddocs %}

{% docs stg_bigdot_deel__courses___row %}
Internal row identifier or index from the source ingestion. Typically used for debugging or lineage tracing.
{% enddocs %}

{% docs stg_bigdot_deel__courses__is_overdue %}
Indicates whether the user is overdue for course completion or renewal, based on `end_of_validity`.
{% enddocs %}

{% docs stg_bigdot_deel__courses__end_of_validity %}
The final date on which the course certification remains valid for the user. Used to determine if the user is due for renewal.
{% enddocs %}

{% docs stg_bigdot_deel__courses__completion_date %}
The date the user completed the course. Used to assess course compliance and certification timelines.
{% enddocs %}

{% docs stg_bigdot_deel__courses__first_access_date %}
The date the user first accessed the course. May be used to calculate engagement metrics.
{% enddocs %}

{% docs stg_bigdot_deel__courses__inserted_at %}
Timestamp indicating when the record was inserted into the staging table. Useful for auditing freshness of data.
{% enddocs %}

{% docs stg_bigdot_deel__courses__enrollment_at %}
Timestamp the user was enrolled in the course. May precede `first_access_date` and `completion_date`.
{% enddocs %}