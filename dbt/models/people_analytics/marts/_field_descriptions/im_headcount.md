# im_headcount

{% docs im_headcount__resolved_department_route %}
Department route resolved by cascading logic from ATS, HRIS, and manager/department head matching.
{% enddocs %}

{% docs im_headcount__resolution_method %}
Method used to resolve the department route (e.g., ATS Request Number, Hired Worker Email, etc).
{% enddocs %}

{% docs im_headcount__backfilled_person_found %}
Name of the person being backfilled, if found in HRIS.
{% enddocs %}

{% docs im_headcount__backfilled_person_status %}
Status of the person being backfilled.
{% enddocs %}

{% docs im_headcount__backfilled_termination_date %}
Termination date of the person being backfilled.
{% enddocs %}

{% docs im_headcount__backfilled_last_work_date %}
Last date of work for the person being backfilled.
{% enddocs %}

{% docs im_headcount__backfill_validation %}
Validation status for the backfill (e.g., N/A, Pending Fill, Not Found, Still Active, Backfill Terminated).
{% enddocs %}

{% docs im_headcount__date_overlap_check %}
Indicates if there is a timing overlap between the new hire and the backfilled person's last date of work.
{% enddocs %}

{% docs im_headcount__resolved_department %}
Department resolved by cascading logic.
{% enddocs %}

{% docs im_headcount__resolved_dept_top_level %}
Top-level department resolved by cascading logic.
{% enddocs %}

{% docs im_headcount__resolved_finance_dept %}
Finance department resolved by cascading logic.
{% enddocs %}

{% docs im_headcount__request_to_close_days %}
Number of days between the Jira request creation and the opening being closed.
{% enddocs %}

{% docs im_headcount__close_to_start_days %}
Number of days between the opening being closed and the worker's start date.
{% enddocs %}

{% docs im_headcount__total_time_to_start %}
Total number of days from Jira request creation to worker start date.
{% enddocs %}

{% docs im_headcount__target_vs_actual_start %}
Difference in days between the target start date and the actual worker start date.
{% enddocs %}

{% docs im_headcount__pipeline_status %}
Status of the opening in the hiring pipeline (e.g., Complete, Filled - No HRIS, Open - Approved, etc).
{% enddocs %}