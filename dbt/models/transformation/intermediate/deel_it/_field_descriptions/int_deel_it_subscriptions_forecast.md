# int_deel_it_subscriptions_forecast

{% docs int_deel_it_subscriptions_forecast__revenue_month %}
Month the revenue is supposed to be recognised on. 
{% enddocs %}

{% docs int_deel_it_subscriptions_forecast__revenue_date %}
Date the revenue is supposed to be recognised on. Since we can only forecast monthly amounts, we divide the monthly amount by the number of days in that month and ascribe a proportionate amount each day. 
{% enddocs %}

{% docs int_deel_it_subscriptions_forecast__revenue_stream %}
Deel IT revenue stream produced by mapping the subscription billing_type:
mdm -> IT Software Resale
saas, it_seat -> Deel IT Platform Subscription
it_service_desk -> IT Service Desk
{% enddocs %}

{% docs int_deel_it_subscriptions_forecast__revenue_in_usd %}
Daily revenue allocated to revenue_date, denominated in USD. 
Calculation summary:
Evenly distribute the month's USD total across the number of days in the month and sum across subscriptions for the day.
{% enddocs %}