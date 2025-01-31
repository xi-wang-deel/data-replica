{% docs deel_public_hris_termination_details__id %}
hris termination details primary key
{% enddocs %}


{% docs deel_public_hris_termination_details__hris_profile_id %}
the user that is going to be terminated
{% enddocs %}


{% docs deel_public_hris_termination_details__hris_termination_reason_id %}
the reason of the termination
{% enddocs %}


{% docs deel_public_hris_termination_details__responsibility_assignee %}
the report will be assigned to this person
{% enddocs %}


{% docs deel_public_hris_termination_details__is_voluntary %}
is the decision voluntary/involuntary
{% enddocs %}


{% docs deel_public_hris_termination_details__additional_details %}
additional Textual information the admin can add regarding the termination
{% enddocs %}


{% docs deel_public_hris_termination_details__effective_from %}
termination date
{% enddocs %}


{% docs deel_public_hris_termination_details__creation_date %}
termination definition date
{% enddocs %}


{% docs deel_public_hris_termination_details__executed_by %}
who filed the request
{% enddocs %}


{% docs deel_public_hris_termination_details__status %}
Status coming from hris termination details table
{% enddocs %}


{% docs deel_public_hris_termination_details__type %}
a way to differentiate between termination types
{% enddocs %}


{% docs deel_public_hris_termination_details__contract_id %}
contract id
{% enddocs %}

{% docs deel_public_hris_termination_details__confirmed_vacation_days_used %}
number of vacation days used out of defined yearly policy
{% enddocs %}

{% docs deel_public_hris_termination_details__confirmed_vacation_days_to_be_paid_out %}
number of confirmed vacation days that should be paid out
{% enddocs %}


{% docs deel_public_hris_termination_details__agent_profile_id %}
ref to a GP agent responsible for the termination point
{% enddocs %}


{% docs deel_public_hris_termination_details__state %}
GP state of termination
{% enddocs %}


{% docs deel_public_hris_termination_details__payroll_type %}
payroll type of the termination
{% enddocs %}


{% docs deel_public_hris_termination_details__last_date_of_work %}
date of the last work day
{% enddocs %}


{% docs deel_public_hris_termination_details__desired_end_date %}
desired end date
{% enddocs %}


{% docs deel_public_hris_termination_details__confirmed_client_notification %}
OPS confirmation that client has been notified of a change in the contract end date
{% enddocs %}

{% docs deel_public_hris_termination_details__client_confirmed_at %}
Datetime when client confirmed contract termination. Action = 'CLIENT_CONFIRMED'
{% enddocs %}

{% docs deel_public_hris_termination_details__eligible_for_rehire_raw %}
Raw value of the eligible_for_rehire flag. Contains YES, NO, and DONT_KNOW instead of being a boolean.
{% enddocs %}

{% docs deel_public_hris_termination_details__is_auto_approved %}
Represents the termination auto approved indicator
{% enddocs %}
