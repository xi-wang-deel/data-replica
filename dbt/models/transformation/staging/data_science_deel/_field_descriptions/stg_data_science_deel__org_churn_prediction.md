# stg_data_science_deel__org_churn_prediction

{% docs stg_data_science_deel__org_churn_prediction__id %}
Unique id, concatenation of organization_id and analysed_month
{% enddocs %}

{% docs stg_data_science_deel__org_churn_prediction__organization_id %} 
ID for organisation id that ties back to admin organization table.
{% enddocs %}

{% docs stg_data_science_deel__org_churn_prediction__churn_prediction %}
Prediction whether an organization is going to churn in two months, either True or False
(True if probability is >=0.5).
{% enddocs %}

{% docs stg_data_science_deel__org_churn_prediction__churn_predicted_probability %}
Probability of an organization churning in two months.
{% enddocs %}

{% docs stg_data_science_deel__org_churn_prediction__analysed_month %}
Month the prediction was made (features observed for this month).
{% enddocs %}

{% docs stg_data_science_deel__org_churn_prediction__predicted_at %}
Timestamp that the churn status and probability were recorded in database.
{% enddocs %}
