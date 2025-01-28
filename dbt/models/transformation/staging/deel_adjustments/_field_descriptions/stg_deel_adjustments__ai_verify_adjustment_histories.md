# stg_deel_adjustments__ai_verify_adjustment_histories

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__attachment_id %}
Sequential primary key for the table.
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__adjustment_id %}
FK to adjustments.
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__result %}
Status of adjustment after validation
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__ai_server_response %}
Response received from ai server
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__category_regulation %}
Category regulation containing the rules for reviewing an adjustment
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__reviewed_at %}
Date when the verification happened.
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__review_method %}
Method applied in the adjustment review
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__review_failure_reason %}
Reason why the adjustment cannot be reviewed automatically
{% enddocs %}

{% docs stg_deel_adjustments__ai_verify_adjustment_histories__organization_id %}
Organization that the adjustment is related to
{% enddocs %}