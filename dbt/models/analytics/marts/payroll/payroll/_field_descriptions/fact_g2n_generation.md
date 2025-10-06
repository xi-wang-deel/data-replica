
# fact_g2n_generation

{% docs fact_g2n_generation__async_task_id %}
Table PK. Identify the task to generate a Deel G2N
{% enddocs %}

{% docs fact_g2n_generation__payroll_event_id %}
Reference to payroll events
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_description %}
User friendly description of an individual attempt to generate a Deel G2N
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_status %}
The status of the attempt to generate the Deel G2N
{% enddocs %}

{% docs fact_g2n_generation__is_last_g2n_generation_in_cycle %}
TRUE if the attempt is the most recent for each payroll cycle
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_ended_at %}
The time the Deel G2N generation task started executing, can be used to track the time it took to complete the task
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_started_at %}
The time the Deel G2N generation task finished executing, can be used to track the time it took to complete the task
{% enddocs %}
