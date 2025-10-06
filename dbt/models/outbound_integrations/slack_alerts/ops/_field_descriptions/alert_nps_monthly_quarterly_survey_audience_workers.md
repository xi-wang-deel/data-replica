## alert_nps_monthly_quarterly_survey_audience_workers

{% docs alert_nps_monthly_quarterly_survey_audience_workers__worker_first_name %}
The worker's first name. Used for personalizing NPS surveys and communications.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__worker_last_name %}
The worker's last name. Used for identification and formal correspondence.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__worker_email %}
The worker’s email address. This is the primary contact method for NPS survey distribution.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__organization_organization_id %}
The unique ID of the organization the worker is affiliated with. Useful for grouping survey responses by client.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__organization_company_name %}
The display name of the client organization the worker is employed under. Appears in reporting and client-level aggregations.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__employment_country %}
The country where the worker is employed or has tax residency. Used for regional breakdowns and localization of surveys.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__contract_worker_profile_id %}
The unique identifier for the worker’s profile within the system. This helps link responses to worker records.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__contract_contract_id %}
The unique identifier for the worker’s contract. Useful for referencing specific employment relationships.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__contract_contract_oid %}
The internal object ID for the worker’s contract. Typically used for backend data integrity.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__contract_worker_start_date %}
The official start date of the worker’s contract. Used to determine NPS eligibility based on tenure.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__worker_type %}
Categorization of the worker as either EOR (Employer of Record), GP (Global Payroll), or IC (Independent Contractor).
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__months_since_active_for_nps %}
The number of full months that have passed since the worker’s start date, rounded to the start of the current month. Used to trigger quarterly NPS survey eligibility.
{% enddocs %}

{% docs alert_nps_monthly_quarterly_survey_audience_workers__current_month_of_survey_sendout %}
The current month when the NPS survey is scheduled to be sent to the worker. This provides a timestamp reference for tracking survey cycles.
{% enddocs %}
