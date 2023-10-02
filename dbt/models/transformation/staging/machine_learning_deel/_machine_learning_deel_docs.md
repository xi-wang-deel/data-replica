# stg_machine_learning_deel__org_churn_prediction

{% docs machine_learning_deel__org_churn_prediction_id %} 
Unique ID for the prediction, made of a concatenation of analysed month and organization ID.
{% enddocs %}

{% docs machine_learning_deel__org_churn_prediction_organization_id %} 
ID for organization that ties back to admin organization table.
{% enddocs %}

{% docs machine_learning_deel__org_churn_prediction_churn_predicted_probability %}
Prediction whether an organization is going to churn in an upcoming month, either 1 or 0 (not a probability anymore).
{% enddocs %}

{% docs machine_learning_deel__org_churn_prediction_analysed_month %}
Month the prediction was made (features observed for this month).
{% enddocs %}

{% docs machine_learning_deel__org_churn_prediction_predicted_at %}
Timestamp that the predicted churn status was recorded in our database.
{% enddocs %}


# stg_machine_learning_deel__client_scoring_predictions

{% docs machine_learning_deel__client_scoring_predictions_id %} 
Unique ID for the prediction, made of a concatenation of organization ID and month.
{% enddocs %}

{% docs machine_learning_deel__client_scoring_predictions_organization_id %} 
ID for organization.
{% enddocs %}

{% docs machine_learning_deel__client_scoring_predictions_month %}
Month when the prediction was made.
{% enddocs %}

{% docs machine_learning_deel__client_scoring_predictions_prediction %}
Prediction whether an organization won't pay the invoice in the next 3 months.
{% enddocs %}

{% docs machine_learning_deel__client_scoring_predictions_probability %}
Probability whether an organization won't pay the invoice in the next 3 months.
{% enddocs %}

{% docs machine_learning_deel__client_scoring_predictions_saved_at %}
Timestamp when the prediction was recorded in our database.
{% enddocs %}
