# stg_data_science_deel__credit_control_analytics_prediction

{% docs stg_data_science_deel__credit_control_analytics_prediction__legal_entity_id %} 
ID for legal_entity that ties back to admin organization table.
{% enddocs %}

{% docs stg_data_science_deel__credit_control_analytics_prediction__default_prediction %}
Prediction whether an organization is going to default in an upcoming month, either True or False
(True if probability is >=0.5).
{% enddocs %}

{% docs stg_data_science_deel__credit_control_analytics_prediction__default_predicted_probability %}
Probability of an organization going default in an upcoming month.
{% enddocs %}

{% docs stg_data_science_deel__credit_control_analytics_prediction__analysed_month %}
Month the prediction was made (features observed for this month).
{% enddocs %}

{% docs stg_data_science_deel__credit_control_analytics_prediction__credit_predicted_at %}
Timestamp that the predicted default status and probability were recorded in database.
{% enddocs %}
