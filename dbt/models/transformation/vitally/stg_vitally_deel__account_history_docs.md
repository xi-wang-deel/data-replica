{% docs stg_vitally_deel_account_history__organization_key %}
Surrogate key created using organization_id and partition date. A unique key for each day and organization has a record.
{% enddocs %}

{% docs stg_vitally_deel_account_history__partition_date %}
Date in which the account data was recorded
{% enddocs %}

{% docs stg_vitally_deel_account_history__churned_reason %}
Churned reason recorded manually through Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_account_history__churned_sub_reason %}
Churned subreason recorded manually through Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_account_history__churned_addressable %}
Label to distinguish an addressable churn reason from an unaddressable churn reason
{% enddocs %}

{% docs stg_vitally_deel_account_history__last_churn_month %}
Most recent month that an organization had a churn event.
{% enddocs %}
