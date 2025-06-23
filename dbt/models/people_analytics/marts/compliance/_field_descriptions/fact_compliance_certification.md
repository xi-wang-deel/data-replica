# fact_compliance_certification

{% docs fact_compliance_certification__course_name %}
Cleaned course name mapped from raw course titles. Used to standardize naming across multiple sources such as Deel Engage and Big DOT for reporting purposes.
{% enddocs %}

{% docs fact_compliance_certification__course_category %}
Cleaned course category mapped from raw course titles. Used to standardize naming across multiple sources such as Deel Engage and Big DOT for reporting purposes.
{% enddocs %}

{% docs fact_compliance_certification__source %}
Identifies the origin of the training assignment. Possible values include 'Big DOT', 'Deel Journeys', 'Deel Learning - Single Courses', 'Atlantic Money', 'EAG'.
{% enddocs %}

{% docs fact_compliance_certification__enrollment_date %}
The date when the user was enrolled in the course.
{% enddocs %}

{% docs fact_compliance_certification__completion_date %}
The date on which the course was marked as completed by the user.
{% enddocs %}

{% docs fact_compliance_certification__to_renew_in %}
The date by which the course must be retaken. Calculated as 365 days after `completion_date`.
{% enddocs %}

{% docs fact_compliance_certification__status %}
Represents the course completion status for a user:
- `Completed`: 100% progress
- `In Progress`: More than 0% but less than 100%
- `Not Started`: 0% progress
- `Overdue`: Exceeded the one year renewal limit
{% enddocs %}