# int_ashby_jobs

{% docs int_ashby_jobs__unique_key %}
A combination of the job ID, the internal hiring role and the responsible Deeler
{% enddocs %}

{% docs int_ashby_jobs__job_user_id %}
The ID of the Deeler responsible for the related hiring role
{% enddocs %}

{% docs int_ashby_jobs__deeler_hiring_role %}
The hiring role of the Deeler, e.g. Hiring Manager, Recruiter
{% enddocs %}

{% docs int_ashby_jobs__deeler_name %}
The name of the Deeler related to the deeler hiring role field
{% enddocs %}

{% docs int_ashby_jobs__deeler_email %}
The email of the Deeler related to the deeler hiring role field
{% enddocs %}

{% docs int_ashby_jobs__days_until_closed %}
How many days have passed between the open and close date of a job when the job status is 'closed'
{% enddocs %}

{% docs int_ashby_jobs__days_until_archived %}
How many days have passed between the open/creation and close/last update date of a job when the job status is 'archived'
{% enddocs %}

{% docs int_ashby_jobs__days_job_is_open %}
How many days have passed between the open date of a job and the current date, when the job status is 'open'
{% enddocs %}

{% docs int_ashby_jobs__was_job_opened %}
Boolean indicating if the job was open, that is, if it has an open date
{% enddocs %}

{% docs int_ashby_jobs__was_job_filled %}
Boolean indicating if the job was filled, that is, if someone was hired for it
{% enddocs %}

{% docs int_ashby_jobs__last_application_created_at %}
The timestamp of the last application of the job
{% enddocs %}

{% docs int_ashby_jobs__total_number_of_candidates %}
How many candidates this job had
{% enddocs %}

{% docs int_ashby_jobs__number_of_active_candidates %}
How many still active candidates this job has
{% enddocs %}

{% docs int_ashby_jobs__author_name %}
The full name of the job's creator
{% enddocs %}

{% docs int_ashby_jobs__parent_team_name %}
The name of the parent team
{% enddocs %}
