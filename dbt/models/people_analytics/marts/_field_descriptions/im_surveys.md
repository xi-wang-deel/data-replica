# im_surveys


{% docs im_surveys__survey_status %}
Indicates the current status of the survey. Can be:
- "Active": published but not closed,
- "Closed": published and closed,
- "Template": survey is marked as a template,
- "Draft": survey is neither published nor a template.
{% enddocs %}

{% docs im_surveys__total_submissions %}
The total number of unique survey submissions associated with the survey.
{% enddocs %}

{% docs im_surveys__unique_respondents %}
The number of distinct users (by HRIS organization user ID) who submitted the survey.
{% enddocs %}

{% docs im_surveys__completed_submissions %}
The count of survey submissions where a submitted date is present, indicating that the survey was completed.
{% enddocs %}

{% docs im_surveys__completion_rate_pct %}
The percentage of submissions that were completed out of total submissions. Calculated as:
(completed_submissions / total_submissions) * 100
{% enddocs %}

{% docs im_surveys__first_response_date %}
The date of the earliest submitted response for the survey.
{% enddocs %}

{% docs im_surveys__last_response_date %}
The date of the latest submitted response for the survey.
{% enddocs %}
