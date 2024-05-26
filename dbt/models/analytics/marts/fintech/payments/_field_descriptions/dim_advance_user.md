# dim_advance_user

{% docs dim_advance_user__contractor_id %}
Primary key. References public.profile.id where profile_type = 'contractor' and is_employee = false.
{% enddocs %}

{% docs dim_advance_user__first_approved_at %}
The created_at timestamp of the first approved advance.
{% enddocs %}

{% docs dim_advance_user__first_paid_at %}
The created_at timestamp of the first paid advance.
{% enddocs %}
