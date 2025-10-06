# stg_deel_time_off__employments

{% docs deel_time_off_employments__time_off_employment_id %}
Primary key for the employment record.
{% enddocs %}

{% docs deel_time_off_employments__uid %}
Unique identifier for the time-off employment record.
{% enddocs %}

{% docs deel_time_off_employments__profile_id %}
Unique identifier for the profile associated with this employment record.
{% enddocs %}

{% docs deel_time_off_employments__contract_id %}
Unique identifier for the contract related to this employment.
{% enddocs %}

{% docs deel_time_off_employments__eor_legal_entity_id %}
Identifier for the EOR (Employer of Record) legal entity associated with this employment.
{% enddocs %}

{% docs deel_time_off_employments__client_legal_entity_id %}
Identifier for the client’s legal entity associated with this employment.
{% enddocs %}

{% docs deel_time_off_employments__status %}
Current status of the employment (e.g., active, ended).
{% enddocs %}

{% docs deel_time_off_employments__country %}
Country in which the employment is based.
{% enddocs %}

{% docs deel_time_off_employments__state %}
State or region where the employment is based.
{% enddocs %}

{% docs deel_time_off_employments__worker_type %}
Type of worker (e.g., full-time, part-time, contractor).
{% enddocs %}

{% docs deel_time_off_employments__part_time_percentage %}
Percentage of time the employee is working if they are part-time.
{% enddocs %}

{% docs deel_time_off_employments__fivetran_deleted %}
Indicates if the record has been deleted by Fivetran.
{% enddocs %}

{% docs deel_time_off_employments__is_ended %}
Flag indicating whether the employment has ended.
{% enddocs %}

{% docs deel_time_off_employments__start_date %}
Start date of the employment.
{% enddocs %}

{% docs deel_time_off_employments__accrual_start_date %}
Start date for accruals, if applicable to the employment.
{% enddocs %}

{% docs deel_time_off_employments__request_start_date %}
Start date for time-off requests to be eligible.
{% enddocs %}

{% docs deel_time_off_employments__end_date %}
End date of the employment, if applicable.
{% enddocs %}

{% docs deel_time_off_employments__organization_start_date %}
Start date with the organization, which may differ from the contract or employment start date.
{% enddocs %}

{% docs deel_time_off_employments__created_at %}
Timestamp when the employment record was created.
{% enddocs %}

{% docs deel_time_off_employments__updated_at %}
Timestamp when the employment record was last updated.
{% enddocs %}