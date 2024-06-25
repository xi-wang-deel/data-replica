# stg_deel_public__pro_rata_payments

{% docs stg_deel_public__pro_rata_payments__payment_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__calculation_type %}
calculation type: 
work_days - working days
calendar_days - all days 
custom_amount - custom amount of pro rata
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__type %}
pro rata payment type: 
first_payment - first payment
final_payment - last payment
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__filename %}
filename of attachment
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__custom_amount %}
pro rata custom amount
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__cycle_work_days %}
days worked in cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__remaining_days %}
remaining working days in cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__daily_rate %}
contract work daily rate
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__total %}
total amount by working days
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__work_week_start %}
start day of work week
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__work_week_end %}
end day of work week
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__original_cycle_start %}
start of original working cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__cycle_start %}
start of working cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__cycle_end %}
end of working cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__updated_at %}
Timestamp when the record was last updated
{% enddocs %}