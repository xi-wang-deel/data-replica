
# stg_deel_payments_admin__assignment_rules

{% docs stg_deel_payments_admin__assignment_rules__assignment_rule_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments_admin__assignment_rules__assignee_user_id %}
id of the user to whom the payment request part is assigned on rule match, reference to public.Users.id
{% enddocs %}

{% docs stg_deel_payments_admin__assignment_rules__country %}
auto-assign payment request part if this matches PaymentRequests.employment_country
{% enddocs %}

{% docs stg_deel_payments_admin__assignment_rules__created_at %}
Timestamp when the assignment rule record was created
{% enddocs %}
