# fact_ashby_candidates

{% docs fact_ashby_candidates__last_hired_job_title %}
The job title of the last hired application of the candidate
{% enddocs %}

{% docs fact_ashby_candidates__last_hired_job_team_name %}
The team name of the last hired application of the candidate
{% enddocs %}

{% docs fact_ashby_candidates__total_applications_count %}
The total number of applications the candidate has
{% enddocs %}

{% docs fact_ashby_candidates__total_applied_jobs_count %}
The total number of jobs the candidate has applied for
{% enddocs %}

{% docs fact_ashby_candidates__total_jobs_count %}
The total number of jobs the candidate has applied for
{% enddocs %}

{% docs fact_ashby_candidates__overall_application_span_days %}
The span of days between the first and last applications a candidate made
{% enddocs %}

{% docs fact_ashby_candidates__max_stage_reached %}
The max (numeric) stage that a candidate reached in any of their applications. 
{% enddocs %}


{% docs fact_ashby_candidates__total_transfer_application %}
The sum of times when the candidate had a transfer application 
{% enddocs %}

{% docs fact_ashby_candidates__min_avg_recommendation %}
The minimum average recommendation a candidate had across all their applications. The recommendation goes from 1 to 4, being 1: Strong No, 2: No, 3: Yes, 4: Strong yes
{% enddocs %}

{% docs fact_ashby_candidates__max_avg_recommendation %}
The maximum average recommendation a candidate had across all their applications.
The recommendation goes from 1 to 4, being 1: Strong No, 2: No, 3: Yes, 4: Strong yes
{% enddocs %}

{% docs fact_ashby_candidates__last_avg_recommendation %}
The last (timewise) average recommendation a candidate had across all their applications.
The recommendation goes from 1 to 4, being 1: Strong No, 2: No, 3: Yes, 4: Strong yes
{% enddocs %}

{% docs fact_ashby_candidates__last_applied_job_title %}
The last (timewise) job title a candidate applied for 
{% enddocs %}

{% docs fact_ashby_candidates__last_applied_job_team_name %}
The last (timewise) job team name a candidate applied for 
{% enddocs %}

{% docs fact_ashby_candidates__last_applied_hc_planning_group %}
The HC planning group for the last applied job team
{% enddocs %}

{% docs fact_ashby_candidates__last_hired_hc_planning_group %}
The HC planning group for the last hired job team
{% enddocs %}

{% docs fact_ashby_candidates__last_days_to_hire %}
The last (timewise) days duration until the candidate was hired, from the application opening until its closing.
{% enddocs %}

{% docs fact_ashby_candidates__times_deel_rejected %}
How many times the candidate was rejected by Deel, across all their applications. This number can be bigger than 1 per application, as some candidates can be reassigned to new jobs interviews within the same application
{% enddocs %}

{% docs fact_ashby_candidates__times_candidate_withdrew %}
How many times the candidate withdrew from the application, across all their applications.
{% enddocs %}

{% docs fact_ashby_candidates__times_archived_other_reason %}
How many times the candidate's application was archived, by reasons other than Rejected by Deel of candidate's withdraw from the application, across all their applications.
{% enddocs %}

{% docs fact_ashby_candidates__times_offer_made %}
How many times an offer was made to the candidate, across all their applications.
{% enddocs %}

{% docs fact_ashby_candidates__total_source_channels_count %}
The sum of all different sources a candidate used to apply for a job in Deel
{% enddocs %}

{% docs fact_ashby_candidates__total_teams_applied_count %}
The sum of all different teams a candidate applied for in Deel
{% enddocs %}

{% docs fact_ashby_candidates__times_hired %}
How many times candidate was hired, across all their applications. This number can be bigger than 1, as it is possible to the candidate to apply for internal jobs
{% enddocs %}

{% docs fact_ashby_candidates__has_candidate_applied %}
Boolean showing if the candidate has applied for any job
{% enddocs %}

{% docs fact_ashby_candidates__is_deeler %}
Boolean showing if the candidate is a Deeler. In this case, we are considering the candidates that were hired at any point of time
{% enddocs %}

{% docs fact_ashby_candidates__is_deel_record_found %}
Boolean indicating if the internal Deel record for the candidate was found. When the candidate is not a Deeler, then this flag will be null
{% enddocs %}

{% docs fact_ashby_candidates__first_overall_applied_date %}
The first time ever a candidate has applied for a job in Deel
{% enddocs %}

{% docs fact_ashby_candidates__last_overall_applied_date %}
The last time ever a candidate has applied for a job in Deel
{% enddocs %}

{% docs fact_ashby_candidates__is_last_applied_job_matching_hired %}
Boolean indicating if the last applied job and the last hired job are the same
{% enddocs %}
