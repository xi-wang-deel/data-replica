# stg_deel_public__work_statement_payment_policies

{% docs stg_deel_public__work_statement_payment_policies__work_statement_payment_policy_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__organization_id %}
Reference to Organizations table
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__name %}
Work statement policy name
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__description %}
Work statement policy description
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__scale %}
Scale for payment (how often contractor has to be paid)
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__end_type %}
Cycle end can be either 1-7 or 1-31
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__due_type %}
Type of payment due to calculate end value
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__active_status %}
Payment policy active status. Policy can be deleted only if it is not used in any work statement
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__end_day %}
Cycle end can be either 1-31 or 1-7
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__due_days %}
Amount of days(0-90) after cycleEndDay to release money for contractor
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__semimonthly_first_day %}
Day of week(1-7)|month(1-31) for payment depends on cycle scale, used in payment cycles dates calculation
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__semimonthly_second_day %}
Day of month(1-31) for second payment in "semimonthly" cycle scale used in cycles dates calculation
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__is_pay_before_weekends %}
Explains should we release money before weekends or not
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__created_at %}
Timestamp when the record is created
{% enddocs %}

{% docs stg_deel_public__work_statement_payment_policies__updated_at %}
Timestamp when the record is updated
{% enddocs %}